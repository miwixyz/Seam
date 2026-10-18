import XCTest
@testable import Seam

/// E17c/E17d + Mitschnitt 18.10.: Was aus dem Strom wird.
final class NowPlayingInfoTests: XCTestCase {

    // Echte Adapter-Zeilen am Stück lassen (nicht umbrechen) – Zeilenlänge hier bewusst erlaubt.
    // swiftlint:disable line_length
    private let spotify = #"{"type":"data","diff":false,"payload":{"playbackRate":1,"album":"Beispielalbum","bundleIdentifier":"com.spotify.client","title":"Beispieltitel Eins","artist":"Testband","durationMicros":206937000,"elapsedTimeMicros":30004000,"timestampEpochMicros":1792312654000000,"contentItemIdentifier":"8A34","playing":true}}"#
    private let safari = #"{"type":"data","diff":false,"payload":{"bundleIdentifier":"com.apple.WebKit.GPU","parentApplicationBundleIdentifier":"com.apple.Safari","title":"DEMO-MIX 2026","artist":"DEMO-KANAL official","durationMicros":3600000000,"elapsedTimeMicros":0,"timestampEpochMicros":1792312654000000,"playing":true,"playbackRate":1}}"#
    private let heliumFirst = #"{"type":"data","diff":false,"payload":{"bundleIdentifier":"net.imput.helium","title":"DEMO-MIX 2026","artist":"","playing":true}}"#
    // swiftlint:enable line_length
    private let empty = #"{"type":"data","diff":false,"payload":{}}"#

    private func parse(_ s: String) -> NowPlayingInfo? {
        NowPlayingInfo.parse(line: Data(s.utf8))
    }

    func testSpotify() throws {
        let i = try XCTUnwrap(parse(spotify))
        XCTAssertEqual(i.title, "Beispieltitel Eins")
        XCTAssertEqual(i.artist, "Testband")
        XCTAssertEqual(i.appBundleID, "com.spotify.client")
        XCTAssertTrue(i.isPlaying)
        XCTAssertEqual(try XCTUnwrap(i.duration), 206.937, accuracy: 0.001)
        XCTAssertFalse(i.isIncomplete)
    }

    func testSafariUsesParentApp() throws {
        XCTAssertEqual(try XCTUnwrap(parse(safari)).appBundleID, "com.apple.Safari")
    }

    func testBrowserFirstEventIsIncomplete() throws {
        let i = try XCTUnwrap(parse(heliumFirst))
        XCTAssertNil(i.artist)
        XCTAssertTrue(i.isIncomplete)
    }

    func testEmptyPayloadMeansNothingPlays() {
        XCTAssertNil(parse(empty))
    }

    func testGarbageIsNil() {
        XCTAssertNil(parse("kein json"))
        XCTAssertNil(parse(#"{"type":"data","payload":"x"}"#))
    }

    func testSanitizeRemovesControlAndBidiAndTruncates() {
        XCTAssertEqual(NowPlayingInfo.sanitize("A\u{202E}B\u{0007}C\u{2066}"), "ABC")
        XCTAssertEqual(NowPlayingInfo.sanitize(String(repeating: "x", count: 400))?.count, 300)
        XCTAssertNil(NowPlayingInfo.sanitize("  \u{202E} "))
    }

    func testElapsedRunsOnWhilePlaying() throws {
        let i = try XCTUnwrap(parse(spotify))
        let t0 = Date(timeIntervalSince1970: 1_792_312_654)
        XCTAssertEqual(i.elapsed(at: t0.addingTimeInterval(10)), 40.004, accuracy: 0.001)
        XCTAssertEqual(i.elapsed(at: t0.addingTimeInterval(10_000)), 206.937, accuracy: 0.001)  // nie über Dauer
    }

    func testElapsedStandsWhenPaused() throws {
        let paused = spotify.replacingOccurrences(of: #""playbackRate":1"#, with: #""playbackRate":0"#)
            .replacingOccurrences(of: #""playing":true"#, with: #""playing":false"#)
        let i = try XCTUnwrap(parse(paused))
        XCTAssertEqual(i.elapsed(at: Date(timeIntervalSince1970: 1_792_312_754)), 30.004, accuracy: 0.001)
    }
}
