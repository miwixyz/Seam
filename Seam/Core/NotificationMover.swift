import AppKit
import OSLog

/// Mitteilungsbanner an einen anderen Platz (E25). Seam beobachtet die Mitteilungszentrale auf neue
/// Fenster (`AXWindowCreated`) und setzt beim Banner-Fenster nur dessen Lage. Solange das Fenster nicht
/// ruht, prüft ein kurzer Takt nach (wachsender Stapel, aufgeklappte Zentrale), danach ist Ruhe (E25c).
@MainActor
final class NotificationMover {

    private static let log = Logger(subsystem: "dev.mwlr.seam", category: "mitteilungen")
    /// Ruhelage des Fensters laut Messung: (−10000, −10000).
    nonisolated static let restingX: CGFloat = -5000
    /// Banner sind 344 pt breit (beim Darüberfahren 350). Breiter = Zwischenzustand, nicht nachführen.
    nonisolated static let maxBannerWidth: CGFloat = 420
    /// Normale Bannerbreite (gemessen 30.11.), Ersatz für eine unglaubwürdige Breite.
    nonisolated static let bannerWidth: CGFloat = 344

    private let prefs: Preferences
    private var observer: AXObserver?
    private var pid: pid_t?
    private var watchTask: Task<Void, Never>?
    /// Aufeinanderfolgende Prüfschritte mit unbekanntem Inhalt (E25a.3, Übergänge abwarten).
    private var otherStreak = 0
    private var retryTask: Task<Void, Never>?
    private var tickTask: Task<Void, Never>?
    /// Lage des Fensters, wie macOS sie gesetzt hat (Ursprung seines Bildschirms).
    private var home: CGPoint?

    init(prefs: Preferences) { self.prefs = prefs }

    // MARK: An- und Abschalten

    func apply() {
        if prefs.notificationPlacement.isSystemDefault {
            stop()
        } else {
            start()
            beginTicking()          // gerade sichtbare Banner gleich an den neuen Platz
        }
    }

    /// Beim Beenden von Seam (E25a.5): verschobenes Fenster zurück.
    func restoreOnQuit() { stop() }

    private func start() {
        guard observer == nil else { return }
        attachWithRetry()
        watchProcess()
    }

    /// Startet die Mitteilungszentrale neu, stirbt der Beobachter mit. macOS meldet diesen Neustart
    /// NICHT als `didLaunchApplication` (gemessen 30.11.), deshalb alle 5 s die Prozessnummer
    /// vergleichen — ohne Bedienungshilfen-Aufruf.
    private func watchProcess() {
        guard watchTask == nil else { return }
        watchTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(5))
                guard let self, !Task.isCancelled else { return }
                let current = AXAccess.notificationCenterProcess()
                if let current, current != self.pid {
                    Self.log.notice("Mitteilungszentrale neu gestartet, melde neu an")
                    self.detach()
                    self.attachWithRetry()
                }
            }
        }
    }

    private func stop() {
        retryTask?.cancel()
        retryTask = nil
        tickTask?.cancel()
        tickTask = nil
        watchTask?.cancel()
        watchTask = nil
        restoreHome()
        detach()
    }

    private func attachWithRetry() {
        retryTask?.cancel()
        guard !attach() else { return }
        retryTask = Task { @MainActor [weak self] in
            var attempt = 0
            while let delay = DockPreview.retryDelay(after: attempt) {
                try? await Task.sleep(for: delay)
                guard let self, !Task.isCancelled, self.observer == nil,
                      !self.prefs.notificationPlacement.isSystemDefault else { return }
                if self.attach() { return }
                attempt += 1
            }
            Self.log.error("Mitteilungszentrale auch nach mehreren Versuchen nicht beobachtbar")
        }
    }

    @discardableResult
    private func attach() -> Bool {
        guard let pid = AXAccess.notificationCenterProcess() else {
            Self.log.error("Mitteilungszentrale nicht gefunden")
            return false
        }
        let me = Unmanaged.passUnretained(self).toOpaque()
        let callback: AXObserverCallback = { _, _, note, refcon in
            guard let refcon else { return }
            let isNewWindow = (note as String) == kAXWindowCreatedNotification
            MainActor.assumeIsolated {
                let mover = Unmanaged<NotificationMover>.fromOpaque(refcon).takeUnretainedValue()
                if isNewWindow { mover.windowCreated() } else { mover.stackChanged() }
            }
        }
        var obs: AXObserver?
        guard AXObserverCreate(pid, callback, &obs) == .success, let obs else { return false }
        let app = AXUIElementCreateApplication(pid)
        let status = AXObserverAddNotification(obs, app, kAXWindowCreatedNotification as CFString, me)
        guard status == .success else {
            Self.log.error("Anmeldung an der Mitteilungszentrale fehlgeschlagen: \(status.rawValue, privacy: .public)")
            return false
        }
        // Weitere Banner kommen ins schon offene Fenster: macOS meldet dann kein `AXWindowCreated`, nur
        // `AXLayoutChanged`, beim Verschwinden `AXUIElementDestroyed` (gemessen 01.12.). Ohne diese
        // Signale blieb der Stapel auf der Lage für ein Banner, weitere ragten unten aus dem Bild.
        for extra in [kAXLayoutChangedNotification, kAXUIElementDestroyedNotification] {
            let s = AXObserverAddNotification(obs, app, extra as CFString, me)
            if s != .success {
                Self.log.error("Signal \(extra, privacy: .public) nicht verfügbar: \(s.rawValue, privacy: .public)")
            }
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(obs), .commonModes)
        observer = obs
        self.pid = pid
        Self.log.notice("Mitteilungszentrale beobachtet")
        return true
    }

    private func detach() {
        if let observer {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .commonModes)
        }
        observer = nil
        pid = nil
        home = nil
    }

    // MARK: Nachführen

    private func windowCreated() {
        home = nil            // neues Fenster: Ruhelage neu bestimmen
        lastSkip = nil
        Self.log.debug("Mitteilungszentrale meldet neues Fenster")
        beginTicking()
    }

    /// Stapel im offenen Fenster geändert (Banner dazu oder weg). Läuft der Takt schon, führt er ohnehin
    /// nach; sonst neu anstoßen. Kein Neustart je Signal: Beim Darüberfahren kommen viele davon.
    private func stackChanged() {
        guard !ticking, !prefs.notificationPlacement.isSystemDefault else { return }
        lastSkip = nil
        beginTicking()
    }

    /// Takt läuft (Prüfschritte bis Ruhe).
    private var ticking = false
    /// Laufnummer des Takts: Ein abgebrochener alter Takt darf `ticking` nicht zurücksetzen.
    private var tickGeneration = 0

    /// Erst 12 × alle 30 ms (das Banner baut sich auf, soll nicht rechts aufblitzen),
    /// dann alle 250 ms, bis das Fenster ruht (E25c).
    private func beginTicking() {
        tickTask?.cancel()
        tickGeneration += 1
        let generation = tickGeneration
        ticking = true
        tickTask = Task { @MainActor [weak self] in
            var n = 0
            defer { if let self, self.tickGeneration == generation { self.ticking = false } }
            while !Task.isCancelled {
                guard let self, await self.tick(), !Task.isCancelled else { return }
                n += 1
                try? await Task.sleep(for: n < 12 ? .milliseconds(30) : .milliseconds(250))
            }
        }
    }

    /// Letzter protokollierter Grund, warum nicht verschoben wurde (je Grund nur einmal, sonst alle 30 ms).
    private var lastSkip: String?

    /// Nicht verschoben: einmal je Grund ins Protokoll (eigene Apps scheitern nie stumm).
    private func skip(_ reason: String) {
        guard reason != lastSkip else { return }
        lastSkip = reason
        Self.log.notice("Mitteilungen nicht verschoben: \(reason, privacy: .public)")
    }

    /// `AXUIElement` über die Grenze zum Hintergrund-Task reichen (CF-Objekt, Aufrufe sind threadfest).
    private struct AXRef: @unchecked Sendable { let element: AXUIElement }

    /// Ein Prüfschritt. Rückgabe false = Fenster ruht oder fehlt, Takt beenden.
    private func tick() async -> Bool {
        let placement = prefs.notificationPlacement
        guard !placement.isSystemDefault, let pid else { return false }
        let screens = Screens.all()
        guard let w = AXAccess.notificationWindow(pid: pid, screenSizes: screens.map(\.frame.size)),
              let seen = AXAccess.point(w, .position),
              let size = AXAccess.size(w, .size) else {
            skip("kein Banner-Fenster in Bildschirmgröße gefunden")
            return false
        }
        if seen.x < Self.restingX {
            home = nil
            lastSkip = nil
            return false
        }
        if home == nil {
            // Erste Sicht auf das Fenster: Es steht dort, wo macOS es hingesetzt hat.
            home = screens.first { $0.frame.origin == seen && $0.frame.size == size }?.frame.origin
                ?? screens.first { $0.frame.size == size }?.frame.origin
        }
        guard let home, let screen = screens.first(where: { $0.frame.origin == home && $0.frame.size == size }) else {
            skip("Bildschirm unklar (Fenster \(Int(seen.x)),\(Int(seen.y)) \(Int(size.width))×\(Int(size.height)))")
            return false
        }
        // Abseits des Hauptthreads: Während macOS ein Banner aufbaut, kostet jeder Aufruf ~33 ms und ein
        // Durchgang 330–500 ms (gemessen 01.12.). Im Hauptthread war die Grenze 0,3 s, das Ergebnis
        // „unbekannt“, und Banner von Mail, Outlook, WhatsApp blieben oben rechts.
        let ref = AXRef(element: w)
        let (content, reason) = await Task.detached(priority: .userInitiated) {
            AXAccess.notificationContent(ref.element)
        }.value
        // Während des Wartens kann sich alles geändert haben: neues Fenster, anderer Platz, Fenster in Ruhe.
        guard !Task.isCancelled, prefs.notificationPlacement == placement, self.home == home,
              let pos = AXAccess.point(w, .position), pos.x >= Self.restingX else { return true }
        if case .other = content { otherStreak += 1 } else if content != .busy { otherStreak = 0 }
        switch content {
        case .busy:
            // Kein Urteil, Zähler unverändert: beim nächsten Schritt neu lesen.
            skip("Mitteilungszentrale antwortet langsam, neuer Versuch: \(reason ?? "?")")
        case .other:
            skip("unbekannter Aufbau: \(reason ?? "?")")
            // E25a.3: aufgeklappte Zentrale oder Unbekanntes → zurück an macOS' Platz. Erst beim dritten
            // Mal in Folge: Schließt ein Banner, meldet macOS kurz Zwischenzustände (gemessen 30.11.).
            if otherStreak >= 3, pos != home { move(w, to: home, reason: "zurück (kein reines Banner)") }
        case .empty:
            break
        case .banners(let union) where union.width > Self.maxBannerWidth:
            // Gleitet ein Banner herein, meldet macOS ~720 pt Breite: kurz bei einem Banner (30.11.),
            // bei zwei Hinweisen übereinander aber dauerhaft (01.12., 35 s lang). Breite dann nicht
            // glauben, Höhe schon: sonst bleibt der wachsende Stapel stehen und ragt unten aus dem Bild.
            Self.log.debug("Banner \(Int(union.width)) pt breit gemeldet, gerechnet mit \(Int(Self.bannerWidth))")
            let fixed = CGRect(x: union.minX, y: union.minY, width: Self.bannerWidth, height: union.height)
            place(w, union: fixed, pos: pos, home: home, screen: screen)
        case .banners(let union):
            place(w, union: union, pos: pos, home: home, screen: screen)
        }
        return true
    }

    private func place(_ w: AXUIElement, union: CGRect, pos: CGPoint, home: CGPoint,
                       screen: Screens.Info) {
        let placement = prefs.notificationPlacement
        // Waagerecht nie aus der gelesenen Lage: Banner gleiten von rechts herein, mitten in der
        // Bewegung gelesen stimmte x um ~380 pt nicht (gemessen 30.11.). macOS setzt sie immer
        // `margin` vom rechten Bildschirmrand; Höhe und Oberkante kommen aus der Lesung.
        let natural = CGRect(x: screen.frame.maxX - NotificationPlacement.margin - union.width,
                             y: union.minY + home.y - pos.y, width: union.width, height: union.height)
        let off = placement.offset(stack: natural, visible: screen.visible)
        let target = CGPoint(x: home.x + off.dx, y: home.y + off.dy)
        // Unter 8 pt nicht nachführen: Beim Darüberfahren wächst ein Banner um 3–6 pt (gemessen 30.11.),
        // sonst wackelt der Stapel mit. Echte Änderungen (neues Banner, Platzwechsel) sind ≥ 58 pt.
        if abs(target.x - pos.x) >= 8 || abs(target.y - pos.y) >= 8 {
            move(w, to: target, reason: placement.rawValue)
        }
    }

    private func move(_ w: AXUIElement, to p: CGPoint, reason: String) {
        let ok = AXAccess.setNotificationWindowPosition(w, p)
        // E25d: nur Platz, Versatz, Ergebnis.
        Self.log.notice("Mitteilungen \(reason, privacy: .public) → \(Int(p.x)),\(Int(p.y)): \(ok ? "ok" : "abgelehnt", privacy: .public)")
    }

    /// Verschobenes Fenster zurück an seinen Bildschirmursprung (E25a.5).
    private func restoreHome() {
        guard let pid = pid ?? AXAccess.notificationCenterProcess() else { return }
        let screens = Screens.all()
        guard let w = AXAccess.notificationWindow(pid: pid, screenSizes: screens.map(\.frame.size)),
              let pos = AXAccess.point(w, .position), let size = AXAccess.size(w, .size),
              pos.x >= Self.restingX else { return }
        let target = home ?? screens.first { $0.frame.size == size }?.frame.origin
        guard let target, target != pos else { return }
        move(w, to: target, reason: "zurück (aus)")
    }
}
