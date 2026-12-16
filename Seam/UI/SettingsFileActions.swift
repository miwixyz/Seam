import AppKit
import UniformTypeIdentifiers

/// Knöpfe „Einstellungen sichern …“ / „Einstellungen laden …“ (docs/SECURE-DESIGN.md E26).
/// Dateiauswahl, Rückfrage und Meldungen; Prüfen und Schreiben macht `SettingsTransfer`.
@MainActor
enum SettingsFileActions {

    /// Vorschlag zum Sichern: iCloud Drive, falls vorhanden (für den zweiten Mac).
    private static var suggestedFolder: URL? {
        let icloud = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs", isDirectory: true)
        return FileManager.default.fileExists(atPath: icloud.path) ? icloud : nil
    }

    static func save() {
        NSApp.activate()
        let panel = NSSavePanel()
        panel.title = "Seam-Einstellungen sichern"
        panel.message = "Auf dem anderen Mac lädst du diese Datei mit „Einstellungen laden …“."
        panel.nameFieldStringValue = SettingsTransfer.fileName
        panel.allowedContentTypes = [.propertyList]
        panel.directoryURL = suggestedFolder
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let data = SettingsTransfer.export(from: .standard) else {
            show("Sichern hat nicht geklappt", "Seam konnte die Einstellungen nicht zusammenstellen.", style: .warning)
            return
        }
        do {
            try data.write(to: url, options: .atomic)
            show("Einstellungen gesichert", "Gespeichert als „\(url.lastPathComponent)“. Space-Namen, Layouts und Hintergründe gehören zu diesem Mac und sind nicht dabei.", style: .informational)
        } catch {
            show("Sichern hat nicht geklappt", "Die Datei ließ sich dort nicht speichern. Wähl einen anderen Ordner.", style: .warning)
        }
    }

    static func load() {
        NSApp.activate()
        let panel = NSOpenPanel()
        panel.title = "Seam-Einstellungen laden"
        panel.allowedContentTypes = [.propertyList]
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = suggestedFolder
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let checked = SettingsTransfer.read(url).flatMap(SettingsTransfer.plan)
        switch checked {
        case .failure(let f):
            show("Laden nicht möglich", f.message, style: .warning)
        case .success(let plan):
            guard confirm(plan) else { return }
            SettingsTransfer.apply(plan, to: .standard)
            if !SettingsTransfer.relaunch() {
                show("Bitte Seam neu starten",
                     "Die Einstellungen sind übernommen. Seam konnte sich nicht selbst neu starten: "
                        + "Seam-Symbol → Beenden und Seam wieder öffnen.", style: .warning)
            }
        }
    }

    private static func confirm(_ plan: SettingsTransfer.Plan) -> Bool {
        let a = NSAlert()
        a.messageText = "\(plan.values.count) Einstellungen übernehmen?"
        var info = "Seam startet danach neu. Space-Namen, Layouts und Hintergründe dieses Macs bleiben, wie sie sind."
        if plan.skipped > 0 { info += " \(plan.skipped) Einträge in der Datei kennt Seam nicht, sie werden übersprungen." }
        a.informativeText = info
        a.addButton(withTitle: "Übernehmen und neu starten")
        a.addButton(withTitle: "Abbrechen")
        return a.runModal() == .alertFirstButtonReturn
    }

    private static func show(_ title: String, _ text: String, style: NSAlert.Style) {
        let a = NSAlert()
        a.alertStyle = style
        a.messageText = title
        a.informativeText = text
        a.runModal()
    }
}
