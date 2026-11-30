import CoreGraphics
import XCTest
@testable import Seam

/// E25: Versatz des Mitteilungsfensters. Erwartungswerte von Hand gerechnet aus der Messung vom 30.11.
/// (Banner bei x 3080, y 42, 344 × 58 auf 3440 × 1440), nicht aus dem Code abgeleitet.
final class NotificationPlacementTests: XCTestCase {

    private let visible = CGRect(x: 0, y: 40, width: 3440, height: 1400)
    private let banner = CGRect(x: 3080, y: 42, width: 344, height: 58)

    func testTopRightIsSystemDefaultAndDoesNothing() {
        XCTAssertTrue(NotificationPlacement.topRight.isSystemDefault)
        XCTAssertEqual(NotificationPlacement.topRight.offset(stack: banner, visible: visible), .zero)
    }

    func testTopCenterMatchesMeasuredShift() {
        // Gemessen: Fenster um −1532 versetzt → Banner bei x 1548 = (3440 − 344) / 2.
        XCTAssertEqual(NotificationPlacement.topCenter.offset(stack: banner, visible: visible),
                       CGVector(dx: -1532, dy: 0))
    }

    func testTopLeftKeepsMargin() {
        // Ziel x = 16 → 16 − 3080.
        XCTAssertEqual(NotificationPlacement.topLeft.offset(stack: banner, visible: visible),
                       CGVector(dx: -3064, dy: 0))
    }

    func testBottomRightSitsAboveBottomMargin() {
        // Ziel y = 1440 − 16 − 58 = 1366 → 1366 − 42.
        XCTAssertEqual(NotificationPlacement.bottomRight.offset(stack: banner, visible: visible),
                       CGVector(dx: 0, dy: 1324))
    }

    func testCenterIsMiddleOfVisibleArea() {
        // Ziel y = 40 + 700 − 29 = 711 → 711 − 42.
        XCTAssertEqual(NotificationPlacement.center.offset(stack: banner, visible: visible),
                       CGVector(dx: -1532, dy: 669))
    }

    func testGrowingStackStaysInsideVisibleArea() {
        // Stapel aus vier Bannern unten: Unterkante bleibt 16 über dem Rand.
        let stack = CGRect(x: 3080, y: 42, width: 344, height: 4 * 58 + 3 * 8)
        let off = NotificationPlacement.bottomCenter.offset(stack: stack, visible: visible)
        XCTAssertEqual(stack.maxY + off.dy, visible.maxY - NotificationPlacement.margin)
    }

    func testStackTallerThanScreenStartsAtTop() {
        let stack = CGRect(x: 3080, y: 42, width: 344, height: 1500)
        XCTAssertEqual(NotificationPlacement.middleLeft.offset(stack: stack, visible: visible).dy, -2)
    }

    func testEveryPlacementHasUniqueGridCell() {
        let cells = NotificationPlacement.allCases.map { $0.row * 3 + $0.column }
        XCTAssertEqual(cells, Array(0..<9))
    }
}
