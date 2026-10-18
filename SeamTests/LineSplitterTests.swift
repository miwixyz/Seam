import XCTest
@testable import Seam

/// E17c: Strom zeilenweise, überlange Zeilen verwerfen statt Speicher fluten.
final class LineSplitterTests: XCTestCase {

    func testSplitsAcrossChunks() {
        var s = LineSplitter(maxLineBytes: 100)
        XCTAssertEqual(s.feed(Data("{\"a\":1}\n{\"b\"".utf8)), [Data("{\"a\":1}".utf8)])
        XCTAssertEqual(s.feed(Data(":2}\n".utf8)), [Data("{\"b\":2}".utf8)])
    }

    func testDropsOverlongLineAndCounts() {
        var s = LineSplitter(maxLineBytes: 5)
        XCTAssertEqual(s.feed(Data("1234567890\nok\n".utf8)), [Data("ok".utf8)])
        XCTAssertEqual(s.dropped, 1)
    }

    func testOverlongAcrossChunksStaysDropped() {
        var s = LineSplitter(maxLineBytes: 5)
        XCTAssertEqual(s.feed(Data("123456".utf8)), [])
        XCTAssertEqual(s.feed(Data("789\nok\n".utf8)), [Data("ok".utf8)])
        XCTAssertEqual(s.dropped, 1)
    }

    func testIgnoresEmptyLines() {
        var s = LineSplitter(maxLineBytes: 10)
        XCTAssertEqual(s.feed(Data("\n\nx\n".utf8)), [Data("x".utf8)])
    }
}
