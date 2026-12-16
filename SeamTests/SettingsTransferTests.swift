import XCTest
@testable import Seam

/// E26: Einstellungsdatei — nur Positivliste, strenge Typen, gerätegebundenes bleibt draußen.
@MainActor
final class SettingsTransferTests: XCTestCase {

    private func file(_ settings: [String: Any], format: String = SettingsTransfer.format, version: Any = 1) -> Data {
        let root: [String: Any] = ["format": format, "version": version, "settings": settings]
        return (try? PropertyListSerialization.data(fromPropertyList: root, format: .xml, options: 0)) ?? Data()
    }

    func testRoundTripCarriesPortableAndDropsDeviceBound() throws {
        let src = freshDefaults()
        src.set(10, forKey: "gap")
        src.set(false, forKey: "dragSnap")
        src.set(["com.apple.Safari"], forKey: "dimNeverApps")
        src.set(["UUID-A": "Mail"], forKey: "spaceNames")            // gerätegebunden
        src.set("/Users/x/Bild.jpg", forKey: "wallpaperPath")       // Pfad
        src.set(true, forKey: "systemSwitcherOff")                  // Zustand
        let data = try XCTUnwrap(SettingsTransfer.export(from: src))
        let plan = try SettingsTransfer.plan(data).get()
        XCTAssertEqual(plan.values["gap"] as? Int, 10)
        XCTAssertEqual(plan.values["dragSnap"] as? Bool, false)
        XCTAssertEqual(plan.values["dimNeverApps"] as? [String], ["com.apple.Safari"])
        XCTAssertNil(plan.values["spaceNames"])
        XCTAssertNil(plan.values["wallpaperPath"])
        XCTAssertNil(plan.values["systemSwitcherOff"])
        let text = try XCTUnwrap(String(bytes: data, encoding: .utf8))
        XCTAssertFalse(text.contains("Bild.jpg"))
        XCTAssertFalse(text.contains("UUID-A"))
    }

    func testAppliedValuesPassThroughPreferencesLoadCheck() throws {
        let plan = try SettingsTransfer.plan(file(["gap": 7, "linkEdges": false])).get()
        let target = freshDefaults()
        SettingsTransfer.apply(plan, to: target)
        let prefs = Preferences(defaults: target)
        XCTAssertEqual(prefs.gap, 5, "ungültiger Abstand fällt bei der Ladeprüfung auf den Standard")
        XCTAssertFalse(prefs.linkEdges)
    }

    func testKeysMissingInFileReturnToFactoryDefault() throws {
        let target = freshDefaults()
        target.set(false, forKey: "linkEdges")        // hier abweichend, in der Datei nicht genannt
        target.set(true, forKey: "snapSound")         // in der Datei mit falschem Typ: bleibt
        target.set(["k": "Mail"], forKey: "spaceNames")  // gerätegebunden: bleibt
        let plan = try SettingsTransfer.plan(file(["gap": 10, "snapSound": "ja"])).get()
        SettingsTransfer.apply(plan, to: target)
        XCTAssertNil(target.object(forKey: "linkEdges"))
        XCTAssertTrue(Preferences(defaults: target).linkEdges, "Werkseinstellung")
        XCTAssertEqual(target.object(forKey: "snapSound") as? Bool, true)
        XCTAssertNotNil(target.dictionary(forKey: "spaceNames"))
        XCTAssertEqual(target.integer(forKey: "gap"), 10)
    }

    func testUnknownKeysAndWrongTypesAreSkipped() throws {
        let plan = try SettingsTransfer.plan(file([
            "gap": 10,
            "dragSnap": 1,                 // Zahl statt Ja/Nein
            "dimStrength": true,           // Ja/Nein statt Zahl
            "commandSheetDelay": 1.5,      // Kommazahl
            "spaceNames": ["a": "b"],      // nicht übertragbar
            "evil": "x",
        ])).get()
        XCTAssertEqual(Set(plan.values.keys), ["gap"])
        XCTAssertEqual(plan.skipped, 5)
    }

    func testRejectsForeignNewerAndEmptyFiles() {
        XCTAssertEqual(failure(file(["gap": 5], format: "other")), .notSeam)
        XCTAssertEqual(failure(file(["gap": 5], version: 2)), .newerVersion)
        XCTAssertEqual(failure(file(["gap": 5], version: "1")), .notSeam)
        XCTAssertEqual(failure(file(["evil": 1])), .empty)
        XCTAssertEqual(failure(Data("kein plist".utf8)), .unreadable)
        if let arr = try? PropertyListSerialization.data(fromPropertyList: [1, 2], format: .xml, options: 0) {
            XCTAssertEqual(failure(arr), .unreadable)
        } else { XCTFail("Testdatei nicht erzeugbar") }
    }

    func testSizeLimits() {
        XCTAssertEqual(failure(Data(count: SettingsTransfer.maxFileBytes + 1)), .tooLarge)
        let longText = String(repeating: "x", count: SettingsTransfer.maxText + 1)
        let longList = Array(repeating: "a", count: SettingsTransfer.maxList + 1)
        let plan = try? SettingsTransfer.plan(file(["hyperKeyTap": longText, "dimNeverApps": longList, "gap": 5])).get()
        XCTAssertEqual(plan.map { Set($0.values.keys) }, ["gap"])
        XCTAssertNil(SettingsTransfer.accept(.list, ["a", 3]), "gemischte Liste abgelehnt")
        XCTAssertNil(SettingsTransfer.accept(.int, 5_000_000))
        XCTAssertNil(SettingsTransfer.accept(.int, NSNumber(value: Int.min)), "kein Absturz bei Int.min")
        XCTAssertEqual(SettingsTransfer.accept(.int, -1_000_000) as? Int, -1_000_000)
    }

    func testPortableListHasNoDeviceBoundKeys() {
        let deviceBound = ["spaceNames", "spaceSlotNames", "deskLayouts", "dimScreenModes", "dimScreenStrengths",
                           "dimOffSpaces", "wallpaperPath", "wallpaperPathDark", "wallpaperOffsets",
                           "wallpaperOffScreens", "wallpaperSpacePaths", "deckImageFolder",
                           "systemSwitcherOff", "spaceOrderPrevious", "linkHTMLPrevious"]
        for key in deviceBound { XCTAssertNil(SettingsTransfer.portable[key], key) }
        XCTAssertFalse(SettingsTransfer.portable.keys.contains { $0.hasPrefix("SU") }, "Sparkle bleibt draußen")
    }

    private func failure(_ data: Data) -> SettingsTransfer.Failure? {
        if case .failure(let f) = SettingsTransfer.plan(data) { return f }
        return nil
    }
}
