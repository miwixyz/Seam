import XCTest
@testable import Seam

/// macOS 27.3: eingeschränkte Freigabe. Seam meldet eine nicht erlaubte App mit Namen und Weg.
final class BlockedNoticeTests: XCTestCase {

    func testHinweisNenntAppUndWeg() {
        let text = WindowActions.blockedText(app: "Finder", permission: "Umgehen von Schutzfunktionen für System und Apps")
        XCTAssertTrue(text.hasPrefix("Seam darf „Finder“ nicht steuern."))
        XCTAssertTrue(text.contains("→ ZU TUN:"))
        XCTAssertTrue(text.contains("„Umgehen von Schutzfunktionen für System und Apps“"))
        XCTAssertTrue(text.contains("auch „Finder“ erlauben"))
    }

    func testFreigabeNameFolgtDerSystemversion() {
        let v273 = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
        let erwartet = ProcessInfo.processInfo.isOperatingSystemAtLeast(v273)
            ? "Umgehen von Schutzfunktionen für System und Apps" : "Gerätesteuerung und Datenzugriff"
        XCTAssertEqual(AXAccess.permissionName, erwartet)
    }
}
