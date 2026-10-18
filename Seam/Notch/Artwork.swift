import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Cover aus dem Adapter-Strom (E17e). Bilddaten kommen von beliebigen Websites;
/// ImageIO ist der Systemparser, wir begrenzen nur, was er zu sehen bekommt.
enum Artwork {
    /// Gleiche Grenze wie beim Parsen der Zeile – eine Quelle der Wahrheit.
    static let maxBase64Bytes = NowPlayingInfo.maxArtworkBase64Bytes
    static let maxPixel = 256
    private static let allowed: Set<String> = [UTType.jpeg.identifier, UTType.png.identifier, UTType.heic.identifier]

    static func decode(base64: String) -> CGImage? {
        // Größe zuerst prüfen: nichts Übergroßes dekodieren oder an ImageIO geben.
        guard base64.utf8.count <= maxBase64Bytes,
              let data = Data(base64Encoded: base64),
              let src = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary),
              let type = CGImageSourceGetType(src) as String?, allowed.contains(type) else { return nil }
        let opts: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
            kCGImageSourceCreateThumbnailWithTransform: true,
        ]
        return CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary)
    }
}
