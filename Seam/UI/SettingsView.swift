import SwiftUI

/// Einstellungen als eigenes Fenster (0.4). Vorher Untermenü „Einstellungen“ im Systemmenü.
/// 0.4.2: gleiche Bausteine wie das Seam-Fenster (Verlauf, weiße Karten, Titel in der Karte,
/// Plus Jakarta Sans) statt Apples grauem Formular — Michael: „passt optisch nicht“ (09.10.).
struct SettingsView: View {
    /// Was das Fenster zeigt: alle Einstellungen oder nur Stream Deck (eigenes Fenster ab 1.5.2).
    enum Section { case main, deck }
    var section: Section = .main
    @Environment(Engine.self) private var engine
    @Environment(Preferences.self) private var prefs
    @Environment(\.openWindow) private var openWindow
    /// Autostart-Zustand: von macOS gelesen, nicht gespiegelt (siehe LoginItem). Code-Audit 09.10.
    /// (C3): vorher wurde ein Fehler verworfen und „Freigabe nötig“ als „aus“ gezeigt.
    @State private var login = LoginItem.state
    @State private var loginError: String?
    @State private var deckInstallNote: String?
    @State private var router = LinkRouter.shared
    @State private var linkError: String?
    @State private var hyperStatus = KeyHelper.status
    @State private var foreignKeyCopies: [URL] = []
    @State private var testNotificationError: String?

    var body: some View {
        @Bindable var prefs = prefs
        // 1.5.2: nach Themen geordnet (Fenster · Tastatur · Umschalten & Vorschau). Vorher stand
        // Tastenkürzel links, Supertaste und Kürzel-Blatt rechts, die dritte Spalte war am MacBook zu hoch.
        Group {
        if section == .deck {
            deckCard.frame(width: 428)
        } else {
        HStack(alignment: .top, spacing: FamilyTheme.Space.m) {
        VStack(alignment: .leading, spacing: FamilyTheme.Space.m) {
            card("Fenster") {
                toggleRow("Fenster an gemeinsamen Kanten mitziehen", isOn: $prefs.linkEdges)
                divider
                toggleRow("Andocken per Ziehen an den Bildschirmrand", isOn: $prefs.dragSnap)
                divider
                toggleRow("Beim Herausziehen ursprüngliche Größe", isOn: $prefs.restoreOnDragOut)
                divider
                toggleRow("Geteilte Fenster bleiben zusammen", isOn: $prefs.keepPairs)
                    .onChange(of: prefs.keepPairs) { engine.applyPairSetting() }
                divider
                toggleRow("Ton beim Einrasten", isOn: $prefs.snapSound)
                divider
                row("Abstand zwischen Fenstern") {
                    Picker("Abstand zwischen Fenstern", selection: $prefs.gap) {
                        ForEach(Preferences.gapChoices, id: \.self) { Text($0 == 0 ? "Kein Abstand" : "\($0) pt").tag($0) }
                    }
                    .labelsHidden()
                    .fixedSize()
                }
            }
            if engine.spaces.available {
                card("Layouts") {
                    toggleRow("Nach Anmeldung und Bildschirmwechsel aufräumen", isOn: $prefs.deskAutoTidy)
                    divider
                    Button("Layout bearbeiten …") { openWindow(id: "layout") }
                        .buttonStyle(CardButtonStyle())
                        .padding(.vertical, FamilyTheme.Space.s)
                }
            }
            card("Hintergrund abdunkeln") {
                toggleRow("Alle Fenster außer dem aktiven abdunkeln", isOn: $prefs.dimEnabled)
                    .onChange(of: prefs.dimEnabled) { engine.applyDimSetting() }
                divider
                toggleRow("Alle Fenster der aktiven App hell lassen", isOn: $prefs.dimActiveAppAll)
                    .onChange(of: prefs.dimActiveAppAll) { engine.applyDimDetails() }
                    .disabled(!prefs.dimEnabled)
                divider
                // 0.6: Stärke und Art je Bildschirm, Apps und Spaces im eigenen Fenster.
                Button("Bildschirme, Stärke, Apps, Spaces …") { openWindow(id: "abdunkeln") }
                    .buttonStyle(CardButtonStyle())
                    .padding(.vertical, FamilyTheme.Space.s)
            }
            if engine.spaces.available {
                card("Spaces") {
                    toggleRow("Space-Namen in der Menüleiste", isOn: $prefs.showSpaceName)
                    divider
                    toggleRow("Symbol ausblenden, wenn ein Space-Name steht", isOn: $prefs.hideIconWithSpaceName)
                        .disabled(!prefs.showSpaceName)
                    divider
                    // E21g: Schalter zeigt, was macOS gespeichert hat. Ändern startet das Dock neu.
                    toggleRow("Spaces in fester Reihenfolge halten", isOn: Binding(
                        get: { engine.spacesFixed },
                        set: { engine.setSpacesFixedOrder($0) }))
                    note("Das Dock startet dafür einmal neu", symbol: "info.circle", color: FamilyTheme.textSecondary)
                    divider
                    Button("Spaces benennen …") {
                        engine.spaces.refresh()
                        openWindow(id: "spaces")
                    }
                    .buttonStyle(CardButtonStyle())
                    .padding(.vertical, FamilyTheme.Space.s)
                }
            }
        }
        .frame(width: 428)
        VStack(alignment: .leading, spacing: FamilyTheme.Space.m) {
            card("Tastenkürzel") {
                toggleRow("Tastenkürzel", isOn: $prefs.shortcuts)
                    .onChange(of: prefs.shortcuts) { engine.applyShortcutSetting() }
                if !engine.failedShortcuts.isEmpty {
                    note("\(engine.failedShortcuts.count) Kürzel belegt, läuft Magnet noch?",
                         symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
                }
            }
            hyperKeyCard
            commandSheetCard
            card("Allgemein") {
                toggleRow("Bei Anmeldung starten", isOn: Binding(
                    get: { login == .on || login == .needsApproval },
                    set: { on in
                        loginError = LoginItem.set(on)?.localizedDescription
                        login = LoginItem.state
                    }
                ))
                .disabled(login == .unavailable)
                if login == .needsApproval {
                    row(nil) {
                        Label("macOS wartet auf deine Freigabe", systemImage: "exclamationmark.triangle")
                            .foregroundStyle(FamilyTheme.warning)
                        Spacer()
                        Button("Freigeben …") { LoginItem.openSystemSettings() }
                            .buttonStyle(CardButtonStyle())
                    }
                }
                if login == .unavailable {
                    note("macOS meldet einen unbekannten Autostart-Status",
                         symbol: "info.circle", color: FamilyTheme.textSecondary)
                }
                if let loginError {
                    note(loginError, symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
                }
                divider
                // 1.5.2: Stream Deck im eigenen Fenster, die Karte machte die dritte Spalte zu hoch.
                Button("Stream Deck …") { openWindow(id: "streamdeck") }
                    .buttonStyle(CardButtonStyle())
                    .padding(.vertical, FamilyTheme.Space.s)
                divider
                // 1.7 (E26): gleiche Einrichtung auf dem zweiten Mac, ohne Terminal.
                HStack(spacing: FamilyTheme.Space.s) {
                    Button("Einstellungen sichern …") { SettingsFileActions.save() }
                        .buttonStyle(CardButtonStyle())
                    Button("Einstellungen laden …") { SettingsFileActions.load() }
                        .buttonStyle(CardButtonStyle())
                }
                .padding(.vertical, FamilyTheme.Space.s)
                if let updater = engine.updater {
                    divider
                    Button("Nach Updates suchen …") { updater.checkForUpdates() }
                        .buttonStyle(CardButtonStyle())
                        .disabled(!updater.canCheck)
                        .padding(.vertical, FamilyTheme.Space.s)
                }
            }
            notificationCard
        }
        .frame(width: 428)
        previewColumn
            .frame(width: 428)
        }
        }
        }
        .padding(FamilyTheme.Space.l)
        .font(FamilyTheme.font(.body))
        .foregroundStyle(FamilyTheme.textPrimary)
        .tint(FamilyTheme.accent)
        .fixedSize(horizontal: false, vertical: true)
        .familyAmbientBackground()
        .onAppear {
            login = LoginItem.state
            router.refresh()
            engine.refreshCaptureState()
            engine.refreshSpacesFixed()
        }
    }

    // MARK: - Supertaste (E22)

    private var hyperKeyCard: some View {
        @Bindable var prefs = prefs
        let mods: [(bit: Int, label: String)] = [(1, "⇧"), (2, "⌃"), (4, "⌥"), (8, "⌘")]
        return card("Supertaste") {
            toggleRow("Feststelltaste als Supertaste", isOn: $prefs.hyperKeyEnabled)
                .onChange(of: prefs.hyperKeyEnabled) { applyHyperKey() }
            row("Gehalten wirkt wie") {
                HStack(spacing: FamilyTheme.Space.xs) {
                    ForEach(mods, id: \.bit) { m in
                        KeyChip(label: m.label, on: prefs.hyperKeyModifiers & m.bit != 0) {
                            prefs.toggleHyperModifier(m.bit)
                            applyHyperKey()
                        }
                    }
                }
            }
            .disabled(!prefs.hyperKeyEnabled)
            divider
            row("Kurz gedrückt") {
                Picker("Kurz gedrückt", selection: $prefs.hyperKeyTap) {
                    Text("Nichts").tag("none")
                    Text("Escape").tag("escape")
                }
                .labelsHidden()
                .fixedSize()
                .onChange(of: prefs.hyperKeyTap) { applyHyperKey() }
            }
            .disabled(!prefs.hyperKeyEnabled)
            if prefs.hyperKeyEnabled {
                divider
                switch hyperStatus {
                case .active:
                    note("SeamKeys läuft", symbol: "checkmark.circle", color: FamilyTheme.textSecondary)
                case .waitingForAccess:
                    note("SeamKeys wartet auf die Freigabe – die Feststelltaste arbeitet bis dahin normal",
                         symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
                    ForEach(foreignKeyCopies, id: \.self) { copy in
                        note("Weitere Kopie gefunden: \(copy.path). Die Freigabe gilt vermutlich für diese Kopie. In den Papierkorb legen, den Eintrag „SeamKeys“ in der Freigabeliste mit − entfernen und Seam neu starten.",
                             symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
                    }
                case .off:
                    note("SeamKeys läuft nicht", symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
                }
                note("Beim ersten Einschalten fragt macOS nach einer Freigabe für „SeamKeys“",
                     symbol: "info.circle", color: FamilyTheme.textSecondary)
                Button("Freigabe für SeamKeys …") { KeyHelper.openAccessibilitySettings() }
                    .buttonStyle(CardButtonStyle())
                    .padding(.vertical, FamilyTheme.Space.s)
            }
        }
        .task(id: prefs.hyperKeyEnabled) {
            // Läuft der Helfer, und ist sein Tap aktiv? Prozess von macOS gelesen, Tap vom Helfer gemeldet.
            while !Task.isCancelled {
                hyperStatus = KeyHelper.status
                // Launch-Services-Abfrage nur, solange die Freigabe fehlt.
                foreignKeyCopies = hyperStatus == .waitingForAccess ? KeyHelper.foreignCopies : []
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    private func applyHyperKey() { KeyHelper.apply(enabled: prefs.hyperKeyEnabled) }

    // MARK: - Umschalter und Dock-Vorschau (E21)

    // MARK: - Links (E16)

    private var linksCard: some View {
        @Bindable var router = router
        return card("Links") {
            toggleRow("Seam verteilt Links (Standardbrowser)", isOn: Binding(
                get: { router.isDefault },
                set: { on in
                    linkError = nil
                    Task {
                        do {
                            if on { try await router.becomeDefault() } else { try await router.resignDefault() }
                        } catch {
                            linkError = error.localizedDescription
                            router.refresh()
                        }
                    }
                }))
            divider
            row("Standard-Browser") {
                Picker("Standard-Browser", selection: Binding(
                    get: { router.fallback ?? "" },
                    set: { router.fallback = $0.isEmpty ? nil : $0 })) {
                    Text("Jedes Mal fragen").tag("")
                    ForEach(router.browsers) { Text(verbatim: $0.name).tag($0.id) }
                }
                .labelsHidden()
                .fixedSize()
            }
            divider
            toggleRow("Tracking-Parameter entfernen", isOn: $router.stripTracking)
            divider
            Button("Regeln bearbeiten … (\(router.rules.count))") {
                router.refresh()
                openWindow(id: "linkregeln")
            }
            .buttonStyle(CardButtonStyle())
            .padding(.vertical, FamilyTheme.Space.s)
            divider
            // 0.5.2: Externe Tastaturen haben kein Fn (Michael, 10.10.) → Tasten wählbar.
            row("Auswahl beim Klick mit") {
                HStack(spacing: FamilyTheme.Space.xs) {
                    ForEach(PickerKey.allCases, id: \.self) { key in
                        KeyChip(label: key.label, on: router.pickerKeys.contains(key)) {
                            if router.pickerKeys.contains(key) {
                                router.pickerKeys.remove(key)
                            } else {
                                router.pickerKeys.insert(key)
                            }
                        }
                    }
                }
            }
            note(router.pickerKeys.isEmpty
                 ? "Keine Taste gewählt: Die Auswahl kommt nur ohne Standard-Browser"
                 : "Taste halten und Link anklicken: Browser auswählen", symbol: "cursorarrow.click",
                 color: FamilyTheme.textSecondary)
            if let linkError {
                note(linkError, symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
            }
        }
    }

    // MARK: - Mitteilungen (E25)

    private var notificationCard: some View {
        @Bindable var prefs = prefs
        return card("Mitteilungen") {
            row("Platz der Banner") {
                Text(prefs.notificationPlacement.label).foregroundStyle(FamilyTheme.textSecondary)
            }
            HStack {
                Spacer()
                NotificationPlacementPicker(selection: $prefs.notificationPlacement)
                    .onChange(of: prefs.notificationPlacement) { engine.applyNotificationPlacement() }
                Spacer()
            }
            .padding(.vertical, FamilyTheme.Space.s)
            divider
            Button("Testmitteilung zeigen") {
                Task { testNotificationError = await TestNotification.send() }
            }
            .buttonStyle(CardButtonStyle())
            .padding(.vertical, FamilyTheme.Space.s)
            if let testNotificationError {
                note(testNotificationError, symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
            }
        }
    }

    // MARK: - Bausteine (wie Karten „Anordnen“ und „Spaces“ im Seam-Fenster)

    private func card<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(FamilyTheme.font(.headline))
                .foregroundStyle(FamilyTheme.textPrimary)
                .padding(.bottom, FamilyTheme.Space.xs)
            content()
        }
        .padding(FamilyTheme.Space.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .familyCard(radius: FamilyTheme.Radius.tile)
    }

    private func row<Control: View>(_ title: String?, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: FamilyTheme.Space.m) {
            if let title {
                Text(title).foregroundStyle(FamilyTheme.textPrimary)
                Spacer(minLength: FamilyTheme.Space.m)
            }
            control()
        }
        .frame(minHeight: 34)
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        row(title) {
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .toggleStyle(FamilySwitchStyle())
        }
    }

    private func note(_ text: String, symbol: String, color: Color) -> some View {
        Label(text, systemImage: symbol)
            .font(FamilyTheme.font(.callout))
            .foregroundStyle(color)
            .padding(.vertical, FamilyTheme.Space.xs)
    }

    private var divider: some View {
        Rectangle().fill(FamilyTheme.cardStroke).frame(height: 0.8)
    }
}

/// Umschaltbare Taste (Fn, ⌥, ⇧, ⌃⌥): an = Akzentfläche. Für VoiceOver ein Knopf mit Zustand.
private struct KeyChip: View {
    let label: String
    let on: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            Text(label)
                .font(FamilyTheme.font(.callout, weight: .semibold))
                .foregroundStyle(on ? FamilyTheme.onAccent : FamilyTheme.textPrimary)
                .frame(minWidth: 34, minHeight: 26)
                .padding(.horizontal, 4)
                .background {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(on ? FamilyTheme.accentFill : FamilyTheme.cardStroke.opacity(0.45))
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(on ? "an" : "aus")
    }
}

/// Knopf in einer Karte: gleiche Fläche wie die Kacheln im Seam-Fenster
/// (Kartenrand-Ton, Radius 9, beim Überfahren Akzent).
struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        CardButtonLabel(configuration: configuration)
    }
}

private struct CardButtonLabel: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled
    @State private var hovered = false

    var body: some View {
        let active = hovered && isEnabled
        configuration.label
            .font(FamilyTheme.font(.callout, weight: .medium))
            .foregroundStyle(active ? FamilyTheme.accent : FamilyTheme.textPrimary)
            .padding(.horizontal, FamilyTheme.Space.m)
            .frame(minHeight: 28)
            .background {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(active ? FamilyTheme.accent.opacity(0.14) : FamilyTheme.cardStroke.opacity(0.45))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(active ? FamilyTheme.accent.opacity(0.6) : .clear, lineWidth: 1)
            }
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
            .contentShape(Rectangle())
            .onHover { hovered = $0 }
    }
}

/// Eigener Schalter: Apples `.switch` wird grau, sobald das Fenster nicht aktiv ist
/// (gemessen 09.10. im Vorschau-Render und in Michaels Screenshot) — das Seam-Fenster
/// hat nur eigene Bedienelemente und sieht immer gleich aus. Für VoiceOver bleibt es ein Toggle.
struct FamilySwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        FamilySwitch(configuration: configuration)
    }
}

private struct FamilySwitch: View {
    let configuration: ToggleStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let on = configuration.isOn
        Capsule()
            .fill(on ? FamilyTheme.accent : FamilyTheme.textSecondary.opacity(0.28))
            .frame(width: 34, height: 20)
            .overlay(alignment: on ? .trailing : .leading) {
                Circle()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.2), radius: 1.5, y: 1)
                    .padding(2)
            }
            .animation(.snappy(duration: 0.18), value: on)
            .opacity(isEnabled ? 1 : 0.4)
            .contentShape(Capsule())
            .onTapGesture { if isEnabled { configuration.isOn.toggle() } }
            .accessibilityRepresentation {
                Toggle(isOn: configuration.$isOn) { configuration.label }
            }
    }
}

// MARK: - Kürzel-Blatt (E24)

extension SettingsView {
    private var previewColumn: some View {
        @Bindable var prefs = prefs
        return VStack(alignment: .leading, spacing: FamilyTheme.Space.m) {
            card("Fensterumschalter") {
                toggleRow("Seam-Umschalter verwenden", isOn: $prefs.switcherEnabled)
                    .onChange(of: prefs.switcherEnabled) { engine.applyPreviewSettings() }
                note("⌘Tab alle Fenster, ⌘< Fenster der vorderen App. ⇧ geht zurück, Esc bricht ab, Q beendet die App",
                     symbol: "command", color: FamilyTheme.textSecondary)
                if prefs.switcherEnabled, engine.failedShortcuts.contains(where: Switcher.keys.contains) {
                    note("⌘Tab oder ⌘< ist belegt, läuft Vorsaint noch?",
                         symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
                }
                divider
                toggleRow("Nur den aktuellen Schreibtisch", isOn: $prefs.switcherCurrentSpaceOnly)
                    .disabled(!prefs.switcherEnabled)
            }
            card("Dock-Vorschau") {
                toggleRow("Fenster im Dock vorab anzeigen", isOn: $prefs.dockPreviewEnabled)
                    .onChange(of: prefs.dockPreviewEnabled) { engine.applyPreviewSettings() }
                divider
                toggleRow("Nur den aktuellen Schreibtisch", isOn: $prefs.dockPreviewCurrentSpaceOnly)
                    .disabled(!prefs.dockPreviewEnabled)
                divider
                row("Öffnungsverzögerung") {
                    Picker("Öffnungsverzögerung", selection: $prefs.dockPreviewDelay) {
                        ForEach(Preferences.dockDelayChoices, id: \.self) { ms in
                            Text(ms < 1000 ? "\(ms) ms" : (Double(ms) / 1000).formatted(.number.locale(Locale(identifier: "de_DE"))) + " s").tag(ms)
                        }
                    }
                    .labelsHidden()
                    .fixedSize()
                }
                .disabled(!prefs.dockPreviewEnabled)
            }
            card("Vorschaubilder") {
                row("Vorschaugröße") {
                    Picker("Vorschaugröße", selection: $prefs.previewSize) {
                        ForEach(PreviewSize.allCases, id: \.self) { Text($0.label).tag($0) }
                    }
                    .labelsHidden()
                    .fixedSize()
                }
                if (prefs.switcherEnabled || prefs.dockPreviewEnabled) && !engine.canCapture {
                    divider
                    note("Ohne Freigabe „Bildschirmaufnahme“ zeigt Seam nur App-Symbole",
                         symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
                    Button("Freigeben …") { WindowCatalog.openCaptureSettings() }
                        .buttonStyle(CardButtonStyle())
                        .padding(.vertical, FamilyTheme.Space.s)
                }
            }
            linksCard
        }
    }

    private var commandSheetCard: some View {
        @Bindable var prefs = prefs
        return card("Kürzel-Blatt") {
            toggleRow("⌘ halten zeigt die Kürzel der App", isOn: $prefs.commandSheetEnabled)
                .onChange(of: prefs.commandSheetEnabled) { engine.applyCommandSheet() }
            divider
            row("Haltezeit") {
                Picker("Haltezeit", selection: $prefs.commandSheetDelay) {
                    ForEach(Preferences.commandSheetDelayChoices, id: \.self) { ms in
                        Text((Double(ms) / 1000).formatted(.number.locale(Locale(identifier: "de_DE"))) + " s").tag(ms)
                    }
                }
                .labelsHidden()
                .fixedSize()
            }
            .disabled(!prefs.commandSheetEnabled)
            note("Seam liest dafür die Menüleiste der vordersten App: nur Punkte mit Kürzel, nur im Speicher, "
                 + "nur solange das Blatt sichtbar ist. Es erscheint nur bei ⌘ allein",
                 symbol: "info.circle", color: FamilyTheme.textSecondary)
            if prefs.commandSheetEnabled, !engine.isTrusted {
                note("Ohne Freigabe „\(AXAccess.permissionName)“ zeigt Seam kein Blatt",
                     symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
            }
        }
    }

    // MARK: - Stream Deck (E20)

    private var deckCard: some View {
        @Bindable var prefs = prefs
        return card("Stream Deck") {
            toggleRow("Stream Deck erlauben", isOn: $prefs.deckEnabled)
                .onChange(of: prefs.deckEnabled) { engine.applyDeckSetting() }
            note("Öffnet einen geschützten Socket nur für das Seam-Plugin. Es kennt feste Befehle: Naht ±, Fenster platzieren, "
                 + "Teilen. Es liest nichts von dir und braucht kein Netz",
                 symbol: "info.circle", color: FamilyTheme.textSecondary)
            divider
            Button("Plugin installieren …") {
                switch DeckLink.installPlugin() {
                case .success: deckInstallNote = "Stream Deck fragt jetzt nach der Installation."
                case .failure: deckInstallNote = "Das Plugin konnte nicht übergeben werden."
                }
            }
            .buttonStyle(CardButtonStyle())
            .padding(.vertical, FamilyTheme.Space.s)
            .disabled(!prefs.deckEnabled)
            divider
            row("Bildordner") {
                HStack {
                    Text(prefs.deckImageFolder.map { ($0 as NSString).lastPathComponent } ?? "Online-Auswahl (Standard)")
                        .foregroundStyle(FamilyTheme.textSecondary)
                        .lineLimit(1)
                    Button("Wählen …") { chooseDeckImageFolder() }.buttonStyle(CardButtonStyle())
                    if prefs.deckImageFolder != nil {
                        Button("Zurücksetzen") { prefs.setDeckImageFolder(nil) }.buttonStyle(CardButtonStyle())
                    }
                }
            }
            .disabled(!prefs.deckEnabled)
            note("„Bild ←/→“ am Stream Deck wechselt nur zwischen den Dateien dieses Ordners (Bilder und Videos direkt darin, "
                 + "höchstens 200). Es lädt nie etwas aus dem Netz. Den Ordner wählst du nur hier",
                 symbol: "info.circle", color: FamilyTheme.textSecondary)
            divider
            toggleRow("Vorschau des Hintergrunds auf der Leiste", isOn: $prefs.deckPreview)
                .disabled(!prefs.deckEnabled)
            note("Schickt ein kleines Bild (200 × 100) des gerade geltenden Hintergrunds an die Stream-Deck-App von Elgato, "
                 + "auch wenn es ein privates Foto aus deinem Ordner ist. Ab Werk aus. Videos haben keine Vorschau",
                 symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
            if let deckInstallNote {
                note(deckInstallNote, symbol: "info.circle", color: FamilyTheme.textSecondary)
            }
            if prefs.deckEnabled, engine.deckFailed {
                note("Der Socket für das Plugin ließ sich nicht öffnen. Schalter aus und wieder an, sonst Neustart von Seam",
                     symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
            }
            if prefs.deckEnabled, !engine.isTrusted {
                note("Ohne Freigabe „\(AXAccess.permissionName)“ passiert am Gerät nichts",
                     symbol: "exclamationmark.triangle", color: FamilyTheme.warning)
            }
        }
    }

    /// E20l: Der Ordner kommt nur aus diesem Dialog, nie aus dem Stream Deck.
    private func chooseDeckImageFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Ordner mit Bildern und Videos für das Stream Deck wählen"
        NSApp.activate()
        guard panel.runModal() == .OK, let url = panel.url else { return }
        prefs.setDeckImageFolder(url.path)
    }
}

/// Hülle des Einstellungsfensters (1.5.2). Drei Spalten waren am MacBook höher als der Bildschirm
/// (Michael 28.11., 1470 × 956 pt: Stream-Deck-Karte unter dem Dock abgeschnitten). Das Fenster
/// wird jetzt höchstens so hoch wie die sichtbare Bildschirmfläche, der Rest scrollt. Auf großen
/// Bildschirmen bleibt es so hoch wie der Inhalt, ohne Scrollen.
struct SettingsWindow: View {
    @State private var contentSize: CGSize = .zero

    /// Sichtbare Höhe des Bildschirms mit dem aktiven Fenster, minus Titelleiste und etwas Luft.
    private var maxHeight: CGFloat {
        let visible = (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame.height ?? 900
        return max(300, visible - 60)
    }

    var body: some View {
        ScrollView(.vertical) {
            SettingsView()
                .onGeometryChange(for: CGSize.self) { $0.size } action: { contentSize = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(width: contentSize.width > 0 ? contentSize.width : nil,
               height: contentSize.height > 0 ? min(contentSize.height, maxHeight) : nil)
        .familyAmbientBackground()
    }
}
