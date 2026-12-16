import AppKit
import OSLog

/// Einstellungen als Datei sichern und laden (docs/SECURE-DESIGN.md E26), damit zwei Macs dieselbe
/// Einrichtung bekommen. Nur auf Knopfdruck, nur geräteunabhängige Schlüssel aus der Positivliste.
/// Bereiche prüft danach die Ladeprüfung von `Preferences` und `LinkRouter` beim Neustart.
enum SettingsTransfer {

    private static let log = Logger(subsystem: "dev.mwlr.seam", category: "einstellungsdatei")

    static let format = "dev.mwlr.seam.settings"
    static let version = 1
    static let fileName = "Seam-Einstellungen.plist"
    static let maxFileBytes = 512 * 1024
    static let maxText = 1024
    static let maxList = 200
    static let maxData = 256 * 1024

    enum Kind { case bool, int, text, list, data }

    /// Positivliste (E26). Nicht dabei: Space-Namen/-Plätze, Bildschirm-Kennungen, Layouts, Pfade,
    /// Zustandsmerker (`systemSwitcherOff`, Space-Reihenfolge), Sparkle.
    static let portable: [String: Kind] = [
        "linkEdges": .bool, "dragSnap": .bool, "shortcuts": .bool, "restoreOnDragOut": .bool,
        "keepPairs": .bool, "snapSound": .bool, "gap": .int,
        "dimEnabled": .bool, "dimStrength": .int, "dimActiveAppAll": .bool, "dimNeverApps": .list,
        "showSpaceName": .bool, "hideIconWithSpaceName": .bool, "deskAutoTidy": .bool,
        "switcherEnabled": .bool, "switcherCurrentSpaceOnly": .bool,
        "dockPreviewEnabled": .bool, "dockPreviewCurrentSpaceOnly": .bool, "dockPreviewDelay": .int,
        "previewSize": .text,
        "hyperKeyEnabled": .bool, "hyperKeyModifiers": .int, "hyperKeyTap": .text,
        "commandSheetEnabled": .bool, "commandSheetDelay": .int,
        "notificationPlacement": .text,
        "linkRules": .data, "linkFallback": .text, "linkStripTracking": .bool, "linkPickerKeys": .list,
    ]

    enum Failure: Error, Equatable {
        case tooLarge, unreadable, notSeam, newerVersion, empty

        var message: String {
            switch self {
            case .tooLarge: "Die Datei ist zu groß für Seam-Einstellungen."
            case .unreadable: "Die Datei lässt sich nicht lesen."
            case .notSeam: "Das ist keine Seam-Einstellungsdatei."
            case .newerVersion: "Die Datei stammt aus einer neueren Seam-Version. Bitte Seam aktualisieren."
            case .empty: "Die Datei enthält keine Einstellungen, die Seam übernehmen kann."
            }
        }
    }

    /// Geprüfter Inhalt einer Datei: was übernommen wird, wie viel übersprungen wurde, und welche
    /// übertragbaren Schlüssel die Datei gar nicht nennt. Die gehen beim Laden auf die Werkseinstellung:
    /// Beim Sichern fehlen sie, weil sie dort auf Werk standen, also sollen sie es hier auch.
    struct Plan {
        let values: [String: Any]
        let skipped: Int
        let absent: [String]
    }

    // MARK: Sichern

    /// Datei-Inhalt aus den aktuellen Einstellungen. Nur Schlüssel der Positivliste, die gesetzt sind.
    static func export(from d: UserDefaults) -> Data? {
        var settings: [String: Any] = [:]
        for (key, kind) in portable {
            if let v = d.object(forKey: key), let ok = accept(kind, v) { settings[key] = ok }
        }
        let root: [String: Any] = ["format": format, "version": version, "settings": settings]
        return try? PropertyListSerialization.data(fromPropertyList: root, format: .xml, options: 0)
    }

    // MARK: Laden

    /// Datei prüfen, ohne etwas zu schreiben.
    static func plan(_ data: Data) -> Result<Plan, Failure> {
        guard data.count <= maxFileBytes else { return .failure(.tooLarge) }
        guard let root = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                as? [String: Any] else { return .failure(.unreadable) }
        guard root["format"] as? String == format, let v = integer(root["version"]),
              let settings = root["settings"] as? [String: Any] else { return .failure(.notSeam) }
        guard v <= version else { return .failure(.newerVersion) }
        guard v >= 1 else { return .failure(.notSeam) }
        var values: [String: Any] = [:]
        var skipped = 0
        for (key, raw) in settings {
            if let kind = portable[key], let ok = accept(kind, raw) { values[key] = ok } else { skipped += 1 }
        }
        guard !values.isEmpty else { return .failure(.empty) }
        // Ungültig genannte Schlüssel bleiben, wie sie sind: nur wirklich fehlende gehen auf Werk.
        let absent = portable.keys.filter { settings[$0] == nil }.sorted()
        return .success(Plan(values: values, skipped: skipped, absent: absent))
    }

    static func apply(_ plan: Plan, to d: UserDefaults) {
        for key in plan.absent { d.removeObject(forKey: key) }
        for (key, value) in plan.values { d.set(value, forKey: key) }
        log.notice("Einstellungsdatei geladen: \(plan.values.count, privacy: .public) übernommen, \(plan.skipped, privacy: .public) übersprungen")
    }

    /// Wert nur in genau der erwarteten Form. Plist-Zahlen kommen als NSNumber: Ja/Nein und Zahl
    /// werden über den CF-Typ getrennt, sonst würde aus `1` still ein Ja und aus `true` eine 1.
    static func accept(_ kind: Kind, _ v: Any) -> Any? {
        switch kind {
        case .bool:
            guard isBoolean(v), let b = v as? Bool else { return nil }
            return b
        case .int:
            // Bereich statt abs(): abs(Int.min) bricht ab (gemessen 16.12.).
            return integer(v).flatMap { (-1_000_000...1_000_000).contains($0) ? $0 : nil }
        case .text:
            guard let s = v as? String, s.utf8.count <= maxText else { return nil }
            return s
        case .list:
            guard let a = v as? [Any], a.count <= maxList else { return nil }
            let strings = a.compactMap { $0 as? String }
            guard strings.count == a.count, strings.allSatisfy({ $0.utf8.count <= maxText }) else { return nil }
            return strings
        case .data:
            guard let d = v as? Data, d.count <= maxData else { return nil }
            return d
        }
    }

    private static func isBoolean(_ v: Any) -> Bool {
        CFGetTypeID(v as CFTypeRef) == CFBooleanGetTypeID()
    }

    private static func integer(_ v: Any?) -> Int? {
        guard let v, !isBoolean(v), let n = v as? NSNumber, !CFNumberIsFloatType(n) else { return nil }
        return n.intValue
    }

    // MARK: Datei und Neustart

    /// Lesen über den Dateikoordinator: eine in iCloud ausgelagerte Datei wird so erst geladen.
    /// Größe begrenzt, bevor gelesen wird (E26).
    static func read(_ url: URL) -> Result<Data, Failure> {
        var result: Result<Data, Failure> = .failure(.unreadable)
        var coordError: NSError?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &coordError) { u in
            guard let h = try? FileHandle(forReadingFrom: u) else { return }
            defer { try? h.close() }
            guard let data = try? h.read(upToCount: maxFileBytes + 1) else { result = .failure(.unreadable); return }
            result = data.count > maxFileBytes ? .failure(.tooLarge) : .success(data)
        }
        return result
    }

    /// Seam beenden und neu starten. Der Bundle-Pfad und die eigene PID gehen als Argumente an die
    /// Shell, nie in den Befehlstext (E26). Die Shell wartet höchstens 10 s auf das Ende dieser Seam.
    /// Gibt false zurück, wenn der Neustart nicht vorbereitet werden konnte: dann läuft Seam weiter.
    @discardableResult
    static func relaunch() -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", "i=0; while kill -0 \"$1\" 2>/dev/null && [ $i -lt 50 ]; do sleep 0.2; i=$((i+1)); done; /usr/bin/open \"$0\"",
                       Bundle.main.bundlePath, String(ProcessInfo.processInfo.processIdentifier)]
        do { try p.run() } catch {
            log.error("Neustart nicht möglich")
            return false
        }
        NSApp.terminate(nil)
        return true
    }
}
