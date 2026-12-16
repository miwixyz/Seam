import AppKit
import OSLog

/// Führt Kommandos auf einem Fenster aus und merkt sich dessen ursprüngliche Größe.
@MainActor
final class WindowActions {

    nonisolated private static let log = Logger(subsystem: "dev.mwlr.seam", category: "aktion")
    private let prefs: Preferences
    /// Gemeinsame Schreib-Warteschlange der App (R4), auch von DragController genutzt.
    let writer = NeighborWriter()
    /// Hinweis, wenn ein Fenster an seiner Mindestgröße stehen blieb (MinimumNotice).
    private let hud = NoticeHUD()
    /// Ton beim Einrasten (Einstellung „Ton beim Einrasten“, ab Werk aus).
    private let snapSound = SnapSound()

    /// Rahmen vor dem ersten Andocken. Nur im Speicher, an die AX-Referenz
    /// gebunden, nach einem Neustart weg (docs/SECURE-DESIGN.md E10).
    private var original: [AXWindow: CGRect] = [:]
    /// Größe, in die Seam das Fenster gesetzt hat (Ist, sobald gelesen). Weicht die aktuelle Größe ab,
    /// hat der Nutzer es selbst verändert → beim Herausziehen nichts zurückgeben (Audit 18.11.).
    private var snappedSize: [AXWindow: CGSize] = [:]

    /// ⌃⌥S hat ein Paar gebildet (E12). Gesetzt von der Engine (`PairKeeper.pair`). Aufgerufen
    /// erst, NACHDEM beide Rahmen gesetzt sind (Code-Audit 09.10., C6: vorher sofort, ein
    /// Aktivierungs-Anlass dazwischen sah die alten Rahmen und löste das Paar gleich wieder auf).
    var onSplit: ((AXWindow, AXWindow) -> Void)?

    /// Zuletzt in Auftrag gegebene Soll-Rahmen, bis der Writer sie gesetzt hat (Code-Audit 09.10.,
    /// R5: zweimal schnell ⌃⌥⇧→ las beim zweiten Druck noch den alten Rahmen, eine Stufe ging verloren).
    private var planned: [AXWindow: CGRect] = [:]

    /// Ergebnis des letzten Naht-Befehls (Stream Deck, E20): Stufe in 24steln oder Grund, warum nichts geschah.
    enum SeamOutcome: Equatable, Sendable {
        case moved(stop: Int), atEnd(stop: Int), noPair
    }
    private(set) var seamOutcome: SeamOutcome?

    init(prefs: Preferences) { self.prefs = prefs }

    /// Rahmen fürs Rechnen: der noch nicht gesetzte Soll-Rahmen, sonst der gelesene.
    private func frame(of w: AXWindow) -> CGRect? { planned[w] ?? w.frame }

    /// Tastenkürzel: wirkt auf das fokussierte Fenster. Den Befehl bestimmt die Ausrichtung des
    /// Bildschirms, auf dem das Fenster liegt (Kürzel gibt es je Ausrichtung).
    func perform(_ key: KeyCombo) {
        let focus = AXAccess.focusedWindow()
        guard let w = focus.window, let f = frame(of: w), let screen = Screens.best(for: f) else {
            if let pid = focus.blocked { announceBlocked(pid); return }
            Self.log.notice("Kürzel \(key.label, privacy: .public): kein verwaltbares Fenster im Fokus")
            return
        }
        guard let cmd = Layout.command(for: key, screen.orientation) else {
            Self.log.notice("Kürzel \(key.label, privacy: .public): auf diesem Bildschirm nicht belegt")
            return
        }
        run(cmd, on: w, frame: f, screen: screen)
    }

    /// Befehl aus dem Popover (0.4): direkt der Befehl, nicht das Kürzel. Code-Audit 09.10., C1:
    /// vorher wurde das Kürzel nach der Bildschirmausrichtung aufgelöst, auf einem Hochkant-
    /// Bildschirm taten manche Kacheln nichts oder etwas anderes.
    func perform(_ cmd: Command, on w: AXWindow) {
        seamOutcome = nil   // sonst meldete ein Befehl ohne Wirkung das Ergebnis des vorigen (Code-Audit 23.11.)
        guard let f = frame(of: w), let screen = Screens.best(for: f) else {
            Self.log.notice("\(cmd.rawValue, privacy: .public): Rahmen von \(w.logName, privacy: .public) nicht lesbar")
            return
        }
        run(cmd, on: w, frame: f, screen: screen)
    }

    private func run(_ cmd: Command, on w: AXWindow, frame f: CGRect, screen: Screens.Info) {
        switch cmd {
        case .split: split(w, f, screen)
        case .seamLeft: moveSeam(w, f, screen, direction: -1)
        case .seamRight: moveSeam(w, f, screen, direction: 1)
        default: apply(cmd, to: w, current: f, screen: screen, before: f)
        }
    }

    // MARK: - Geteilter Bildschirm (Michael, 08.10.)

    /// Zuletzt geteiltes Paar. Hilft „Naht verschieben“, wenn die Fenster nicht mehr
    /// bündig stehen. Nur im Speicher (E10).
    private var lastPair: (AXWindow, AXWindow)?

    /// ⌃⌥S: aktives Fenster und das nächste dahinter teilen sich den Bildschirm, beide
    /// volle Höhe, Naht in der Mitte. **Jedes bleibt auf seiner Seite:** Wer weiter links
    /// (hochkant: oben) steht, kommt links hin. Michael, 08.10.: Zuerst kam immer das aktive
    /// Fenster nach links, „Outlook springt von links nach rechts“.
    private func split(_ w: AXWindow, _ f: CGRect, _ screen: Screens.Info) {
        guard let (partner, pf) = WindowFinder.nextWindow(after: w, on: screen.frame) else {
            Self.log.notice("Teilen: kein zweites Fenster auf diesem Bildschirm")
            return
        }
        if original[w] == nil { original[w] = f }
        if original[partner] == nil { original[partner] = pf }
        dropEndedApps()
        let wFirst = Geometry.comesFirst(f, before: pf, screen.orientation)
        let (first, second) = wFirst ? (w, partner) : (partner, w)
        lastPair = (first, second)
        let (a, b) = Geometry.splitFrames(at: 12, in: screen.visible, screen.orientation, gap: CGFloat(prefs.gap))
        snappedSize[first] = a.size
        snappedSize[second] = b.size
        setPair((first, a), (second, b), name: "Teilen") { [weak self] in
            self?.onSplit?(first, second)
            self?.didSnap()
        }
    }

    /// ⌃⌥⇧← / → : Naht zur nächsten festen Stufe (⅓ ⅜ ½ ⅝ ⅔). Beide Fenster in einem
    /// Schritt; jedes behält seine eigene Höhe (bzw. Breite hochkant).
    private func moveSeam(_ w: AXWindow, _ f: CGRect, _ screen: Screens.Info, direction: Int) {
        let gap = CGFloat(prefs.gap), o = screen.orientation, v = screen.visible
        guard let (other, of) = seamPartner(of: w, frame: f, gap: gap, orientation: o) else {
            Self.log.notice("Naht: kein Nachbar an einer gemeinsamen Kante, erst ⌃⌥S")
            seamOutcome = .noPair
            return
        }
        let wFirst = Geometry.comesFirst(f, before: of, o)
        let (first, ff) = wFirst ? (w, f) : (other, of)
        let (second, sf) = wFirst ? (other, of) : (w, f)
        let seamPx = o == .landscape ? ff.maxX + gap / 2 : ff.maxY + gap / 2
        let cell = o == .landscape ? v.width / 24 : v.height / 24
        let current = (seamPx - (o == .landscape ? v.minX : v.minY)) / cell
        guard let stop = Geometry.nextSeamStop(current: current, direction: direction) else {
            Self.log.notice("Naht: schon an der äußersten Stufe")
            seamOutcome = .atEnd(stop: (direction > 0 ? Geometry.seamStops.last : Geometry.seamStops.first) ?? 12)
            return
        }
        let (a, b) = Geometry.splitFrames(at: stop, in: v, o, gap: gap)
        let fa = o == .landscape ? CGRect(x: a.minX, y: ff.minY, width: a.width, height: ff.height)
                                 : CGRect(x: ff.minX, y: a.minY, width: ff.width, height: a.height)
        let fb = o == .landscape ? CGRect(x: b.minX, y: sf.minY, width: b.width, height: sf.height)
                                 : CGRect(x: sf.minX, y: b.minY, width: sf.width, height: b.height)
        lastPair = (first, second)
        seamOutcome = .moved(stop: stop)
        setPair((first, fa), (second, fb), name: "Naht \(stop)/24")
    }

    /// Partner für die Naht: ein bündiger Nachbar auf der passenden Achse, sonst das
    /// zuletzt geteilte Paar.
    private func seamPartner(of w: AXWindow, frame f: CGRect, gap: CGFloat, orientation o: Orientation) -> (AXWindow, CGRect)? {
        let side: [Geometry.Edge] = o == .landscape ? [.left, .right] : [.top, .bottom]
        for (n, nf) in WindowFinder.neighbors(of: w, frame: f, gap: gap)
        where side.contains(where: { Geometry.isFacing(nf, to: f, gap: gap, edge: $0) }) {
            return (n, planned[n] ?? nf)
        }
        if let (a, b) = lastPair, a == w || b == w {
            let other = a == w ? b : a
            if let of = frame(of: other) { return (other, of) }
        }
        return nil
    }

    /// Setzt zwei Fenster nacheinander mit Nachprüfung. Hat eines eine Mindestgröße,
    /// bleibt die Naht dort stehen und das andere passt sich an (wie beim Ziehen).
    private func setPair(_ first: (AXWindow, CGRect), _ second: (AXWindow, CGRect), name: String,
                         done: (@MainActor @Sendable () -> Void)? = nil) {
        let log = Self.log
        let jobs = [first, second]
        plan(jobs)
        writer.run { [weak self] in
            let a1 = NeighborWriter.setVerified(first.0, first.1)
            let a2 = NeighborWriter.setVerified(second.0, second.1)
            var final1 = a1, final2 = a2
            if let a2, let fix = Geometry.resolveMinimum(leading: first.1, wanted: second.1, actual: a2) {
                let nIst = NeighborWriter.setVerified(second.0, fix.neighbor)
                let lIst = NeighborWriter.setVerified(first.0, fix.leading)
                (final1, final2) = (lIst, nIst)
                log.notice("\(name, privacy: .public): Mindestgröße rechts/unten, Naht gehalten")
                self?.announce(MinimumHit(wanted: second.1, actual: a2, fix: fix, neighborIst: nIst, leadingIst: lIst),
                               neighbor: second.0, other: first.0)
            } else if let a1, let fix = Geometry.resolveMinimum(leading: second.1, wanted: first.1, actual: a1) {
                let nIst = NeighborWriter.setVerified(first.0, fix.neighbor)
                let lIst = NeighborWriter.setVerified(second.0, fix.leading)
                (final1, final2) = (nIst, lIst)
                log.notice("\(name, privacy: .public): Mindestgröße links/oben, Naht gehalten")
                self?.announce(MinimumHit(wanted: first.1, actual: a1, fix: fix, neighborIst: nIst, leadingIst: lIst),
                               neighbor: first.0, other: second.0)
            }
            log.notice("\(name, privacy: .public): \(first.0.logName, privacy: .public) + \(second.0.logName, privacy: .public) | Soll \(NSStringFromRect(first.1), privacy: .public) + \(NSStringFromRect(second.1), privacy: .public), Ist \(a1.map(NSStringFromRect) ?? "–", privacy: .public) + \(a2.map(NSStringFromRect) ?? "–", privacy: .public)")
            let sizes = [(first.0, final1?.size), (second.0, final2?.size)]
            Task { @MainActor in
                self?.unplan(jobs)
                self?.noteSnappedSizes(sizes)
                done?()
            }
        }
    }

    /// Mindestgröße getroffen: Hinweisschild an der Naht (MinimumNotice). Aufrufbar von der
    /// Schreib-Warteschlange, gezeigt auf dem Hauptthread. Auch von `DragController` genutzt.
    nonisolated func announce(_ hit: MinimumHit, neighbor: AXWindow, other: AXWindow) {
        guard let notice = hit.notice else { return }
        let anchor = MinimumNotice.anchor(leading: hit.leadingIst ?? hit.fix.leading, neighbor: hit.neighborIst ?? hit.fix.neighbor,
                                          horizontal: notice.horizontal)
        let nPid = neighbor.pid, oPid = other.pid, fallback = hit.fix.neighbor
        Task { @MainActor [weak self] in
            guard let self, let screen = Screens.containing(anchor) ?? Screens.best(for: fallback) else { return }
            let name = { (pid: pid_t) in NSRunningApplication(processIdentifier: pid)?.localizedName ?? "Das Fenster" }
            self.hud.show(notice.text(neighbor: name(nPid), other: name(oPid)), at: anchor, within: screen.visible)
        }
    }

    /// Fokusfenster einer App (Popover, Stream Deck). Ist die App in der eingeschränkten Freigabe
    /// (macOS 27.3) nicht erlaubt, zeigt Seam das an, statt still nichts zu tun.
    func focusedWindow(of pid: pid_t) -> AXWindow? {
        let focus = AXAccess.focus(of: pid)
        if let blocked = focus.blocked { announceBlocked(blocked) }
        return focus.window
    }

    /// macOS 27.3: Die Freigabe erlaubt Seam nur bestimmte Apps, diese nicht. Nicht stumm bleiben,
    /// sondern sagen, welche App fehlt und wo man sie erlaubt.
    func announceBlocked(_ pid: pid_t) {
        let name = NSRunningApplication(processIdentifier: pid)?.localizedName ?? "Diese App"
        Self.log.notice("\(name, privacy: .public) ist in der Freigabe nicht erlaubt (apiDisabled)")
        guard let screen = Screens.all().first else { return }
        hud.show(Self.blockedText(app: name, permission: AXAccess.permissionName),
                 at: CGPoint(x: screen.visible.midX, y: screen.visible.midY), within: screen.visible, for: .seconds(8))
    }

    nonisolated static func blockedText(app: String, permission: String) -> String {
        "Seam darf „\(app)“ nicht steuern.\n→ ZU TUN: Systemeinstellungen → Datenschutz & Sicherheit → "
            + "„\(permission)“ → bei Seam auch „\(app)“ erlauben."
    }

    /// Fenster ist eingerastet (Rahmen gesetzt): Ton der App-Familie, falls eingeschaltet.
    private func didSnap() {
        if prefs.snapSound { snapSound.play() }
    }

    private func plan(_ jobs: [(AXWindow, CGRect)]) {
        for (w, r) in jobs { planned[w] = r }
    }

    /// Nur entfernen, was noch von DIESEM Auftrag stammt (ein neuerer hat Vorrang).
    private func unplan(_ jobs: [(AXWindow, CGRect)]) {
        for (w, r) in jobs where planned[w] == r { planned[w] = nil }
    }

    /// `before` = Rahmen vor der Geste (beim Andocken per Ziehen der Rahmen vor dem Ziehen).
    func apply(_ cmd: Command, to w: AXWindow, current f: CGRect, screen: Screens.Info, before: CGRect) {
        let gap = CGFloat(prefs.gap)
        let target: CGRect?
        switch cmd {
        case .restore:
            target = original.removeValue(forKey: w).map { Geometry.clamp($0, to: screen.visible) }
            snappedSize[w] = nil
            if target == nil { Self.log.notice("restore: keine ursprüngliche Größe gemerkt für \(w.logName, privacy: .public)") }
        case .center:
            target = Geometry.centered(f, in: screen.visible)
        case .nextDisplay, .previousDisplay:
            let all = Screens.ordered()
            guard all.count > 1, let i = all.firstIndex(of: screen) else {
                Self.log.notice("\(cmd.rawValue, privacy: .public): nur ein Bildschirm")
                return
            }
            let j = (i + (cmd == .nextDisplay ? 1 : all.count - 1)) % all.count
            target = Geometry.transfer(f, from: screen.visible, to: all[j].visible)
        default:
            guard let cells = Layout.spec(cmd, screen.orientation)?.target else {
                Self.log.notice("\(cmd.rawValue, privacy: .public): keine Zielfläche für diese Ausrichtung")
                return
            }
            if original[w] == nil { original[w] = before }
            dropEndedApps()
            target = Geometry.rect(for: cells, in: screen.visible, screen.orientation, gap: gap)
        }
        // Nachbarn mitsetzen: nur bei festen Flächen (Hälften, Viertel, Drittel), nicht
        // beim Zentrieren, Wiederherstellen oder Bildschirmwechsel.
        let partners: [(AXWindow, CGRect)]
        // Einrasten = feste Fläche (Hälfte, Viertel, Drittel …), per Kürzel, Popover oder Ziehen.
        let isSnap = Layout.spec(cmd, screen.orientation)?.target != nil
        if let t = target, isSnap {
            partners = WindowFinder.complements(target: Geometry.clamp(t, to: screen.visible), visible: screen.visible,
                                                moving: w, movingFrame: f, gap: gap)
        } else {
            partners = []
        }
        guard let target else { return }
        let goal = Geometry.clamp(target, to: screen.visible)
        if original[w] != nil { snappedSize[w] = goal.size }
        let name = cmd.rawValue
        let jobs = [(w, goal)] + partners
        plan(jobs)
        // Mit Nachprüfung auf der Warteschlange: Edge landete beim ersten ⌃⌥→ auf
        // x 2449 / Breite 991 statt x 1723 / 1712 (gemessen 08.10.).
        let visible = screen.visible
        writer.run { [weak self] in
            let finalSize = self?.write(w, goal, partners: partners, visible: visible, name: name)
            Task { @MainActor in
                self?.unplan(jobs)
                self?.noteSnappedSizes([(w, finalSize ?? nil)])
                // Erst wenn der Rahmen gesetzt ist, nicht bei Zwischenschritten oder beim Mitziehen.
                if isSnap, (finalSize ?? nil) != nil { self?.didSnap() }
            }
        }
    }

    /// Auf der Warteschlange: setzen, nachprüfen, bei Mindestgröße nachsteuern. Rückgabe: Ist-Größe.
    nonisolated private func write(_ w: AXWindow, _ goal: CGRect, partners: [(AXWindow, CGRect)],
                                   visible: CGRect, name: String) -> CGSize? {
        let log = Self.log
        let result = NeighborWriter.setVerified(w, goal)
        // Messpunkt: Soll und Ist. Weicht die App ab (Mindestgröße), steht es hier.
        log.notice("\(name, privacy: .public): Soll \(NSStringFromRect(goal), privacy: .public) Ist \(result.map(NSStringFromRect) ?? "–", privacy: .public)")
        var partnerIst: [CGRect?] = []
        for (pw, pr) in partners {
            let ist = NeighborWriter.setVerified(pw, pr)
            partnerIst.append(ist)
            log.notice("\(name, privacy: .public): Nachbar \(pw.logName, privacy: .public) mitgesetzt, Soll \(NSStringFromRect(pr), privacy: .public) Ist \(ist.map(NSStringFromRect) ?? "–", privacy: .public)")
        }
        // Mindestgröße (Audit 18.11.): nachsteuern. Mit genau einem Nachbarn wie bei ⌃⌥S samt Hinweis,
        // sonst nur zurück in den Bildschirm (bei zwei Nachbarn wäre die Naht nicht eindeutig).
        let one = partners.count == 1 ? partnerIst[0].map { (partners[0].1, $0) } : nil
        guard let result, let c = Self.correction(goal: goal, ist: result, partner: one, visible: visible) else {
            return result?.size
        }
        let lIst = NeighborWriter.setVerified(w, c.lead)
        if let pr = c.partner, let (pw, pWanted) = partners.first {
            let nIst = NeighborWriter.setVerified(pw, pr)
            if c.leadHitMinimum {
                announce(MinimumHit(wanted: goal, actual: result, fix: (leading: pr, neighbor: c.lead), neighborIst: lIst, leadingIst: nIst),
                         neighbor: w, other: pw)
            } else {
                announce(MinimumHit(wanted: pWanted, actual: one?.1 ?? pr, fix: (leading: c.lead, neighbor: pr), neighborIst: nIst, leadingIst: lIst),
                         neighbor: pw, other: w)
            }
        }
        log.notice("\(name, privacy: .public): Mindestgröße, nachgesteuert auf \(NSStringFromRect(c.lead), privacy: .public)")
        return lIst?.size
    }

    struct Correction: Equatable {
        let lead: CGRect
        let partner: CGRect?
        /// true = das gesetzte Fenster hielt seine Mindestgröße, false = der Nachbar.
        let leadHitMinimum: Bool
    }

    /// Nachsteuern nach einem Kürzel (getestet). `lead` = gesetztes Fenster, `partner` = ein mitgesetzter
    /// Nachbar (Soll, Ist). Rückgabe nil = alles passt.
    nonisolated static func correction(goal: CGRect, ist: CGRect, partner: (wanted: CGRect, ist: CGRect)?,
                                       visible: CGRect) -> Correction? {
        if let p = partner {
            // Gesetztes Fenster größer geblieben: seine Außenkante bleibt, der Nachbar gibt nach (wie setPair).
            if let fix = Geometry.resolveMinimum(leading: p.wanted, wanted: goal, actual: ist) {
                return Correction(lead: fix.neighbor, partner: fix.leading, leadHitMinimum: true)
            }
            // Nachbar größer geblieben: die Naht bleibt an seiner Mindestgröße stehen.
            if let fix = Geometry.resolveMinimum(leading: goal, wanted: p.wanted, actual: p.ist) {
                return Correction(lead: fix.leading, partner: fix.neighbor, leadHitMinimum: false)
            }
        }
        // Sonst wenigstens zurück in den sichtbaren Bereich.
        guard !visible.insetBy(dx: -1, dy: -1).contains(ist) else { return nil }
        return Correction(lead: Geometry.clamp(ist, to: visible), partner: nil, leadHitMinimum: true)
    }

    /// Steht das Fenster noch in der Größe, in die Seam es gesetzt hat? (getestet)
    nonisolated static func stillSnapped(_ snapped: CGSize?, now: CGSize) -> Bool {
        guard let snapped else { return false }
        return abs(snapped.width - now.width) <= 2 && abs(snapped.height - now.height) <= 2
    }

    /// Ursprüngliche Größe, falls das Fenster noch so angedockt ist, wie Seam es gesetzt hat.
    /// Von Hand verändert → Eintrag vergessen.
    func wasSnapped(_ w: AXWindow, now: CGSize) -> CGRect? {
        guard let o = original[w] else { return nil }
        guard Self.stillSnapped(snappedSize[w], now: now) else { forget(w); return nil }
        return o
    }

    /// Seam hat ein angedocktes Fenster selbst neu gesetzt (Mitziehen): bleibt angedockt, neue Größe.
    func keepSnapped(_ w: AXWindow, size: CGSize) {
        if original[w] != nil { snappedSize[w] = size }
    }

    func forget(_ w: AXWindow) {
        original[w] = nil
        snappedSize[w] = nil
    }

    /// Nur für Fenster, die Seam noch als angedockt führt; Ist-Größe nach dem Setzen.
    private func noteSnappedSizes(_ sizes: [(AXWindow, CGSize?)]) {
        for (w, size) in sizes where original[w] != nil { if let size { snappedSize[w] = size } }
    }

    /// Einträge beendeter Apps (die AX-Referenzen gehören zu toten Prozessen).
    private func dropEndedApps() {
        for w in original.keys where NSRunningApplication(processIdentifier: w.pid) == nil { forget(w) }
    }
}
