import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import XCTest
@testable import Seam

/// E17e: nur JPEG/PNG/HEIC, Base64 ≤ 2 MB, verkleinert auf ≤ 256 px.
final class ArtworkTests: XCTestCase {

    private func image(_ type: UTType, size: Int) -> Data {
        let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))
        let out = NSMutableData()
        let dest = CGImageDestinationCreateWithData(out, type.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
        CGImageDestinationFinalize(dest)
        return out as Data
    }

    func testPNGDecodesAndShrinks() throws {
        let cg = try XCTUnwrap(Artwork.decode(base64: image(.png, size: 600).base64EncodedString()))
        XCTAssertLessThanOrEqual(max(cg.width, cg.height), 256)
    }

    func testGIFRejected() {
        XCTAssertNil(Artwork.decode(base64: image(.gif, size: 20).base64EncodedString()))
    }

    func testGarbageRejected() {
        XCTAssertNil(Artwork.decode(base64: Data("kein bild".utf8).base64EncodedString()))
        XCTAssertNil(Artwork.decode(base64: "%%%"))
    }

    func testOversizeRejectedBeforeDecoding() {
        XCTAssertNil(Artwork.decode(base64: String(repeating: "A", count: Artwork.maxBase64Bytes + 4)))
    }
}
