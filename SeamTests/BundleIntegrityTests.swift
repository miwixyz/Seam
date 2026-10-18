import XCTest
@testable import Seam

/// E17a: Seam startet den Adapter nur aus einem unveränderten, signierten Bundle.
final class BundleIntegrityTests: XCTestCase {

    private var tempRoots: [URL] = []

    override func tearDown() {
        // Temp-Verzeichnisse über FileManager aufräumen (kein rm -rf in der Shell).
        for root in tempRoots { try? FileManager.default.removeItem(at: root) }
        tempRoots = []
        super.tearDown()
    }

    /// Baut ein eigenes, ad hoc signiertes Mini-Bundle – unabhängig vom Test-Host.
    private func makeSignedBundle() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        tempRoots.append(root)
        let app = root.appendingPathComponent("Probe.app/Contents")
        try FileManager.default.createDirectory(at: app.appendingPathComponent("MacOS"), withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: app.appendingPathComponent("Resources"), withIntermediateDirectories: true)
        try FileManager.default.copyItem(atPath: "/usr/bin/true", toPath: app.appendingPathComponent("MacOS/Probe").path)
        try Data("print 1;\n".utf8).write(to: app.appendingPathComponent("Resources/skript.pl"))
        let plist: [String: Any] = ["CFBundleExecutable": "Probe", "CFBundleIdentifier": "dev.mwlr.seam.probe",
                                    "CFBundlePackageType": "APPL"]
        try (plist as NSDictionary).write(to: app.appendingPathComponent("Info.plist"))
        let sign = Process()
        sign.executableURL = URL(fileURLWithPath: "/usr/bin/codesign")
        sign.arguments = ["--force", "--sign", "-", root.appendingPathComponent("Probe.app").path]
        try sign.run()
        sign.waitUntilExit()
        XCTAssertEqual(sign.terminationStatus, 0)
        return root.appendingPathComponent("Probe.app")
    }

    func testIntactBundlePasses() throws {
        XCTAssertTrue(BundleIntegrity.isIntact(try makeSignedBundle()))
    }

    func testChangedScriptFails() throws {
        let app = try makeSignedBundle()
        try Data("system('evil');\n".utf8).write(to: app.appendingPathComponent("Contents/Resources/skript.pl"))
        XCTAssertFalse(BundleIntegrity.isIntact(app))
    }

    func testUnsignedFails() {
        XCTAssertFalse(BundleIntegrity.isIntact(URL(fileURLWithPath: "/tmp/gibt-es-nicht.app")))
    }
}
