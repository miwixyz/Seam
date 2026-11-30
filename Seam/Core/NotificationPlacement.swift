import CoreGraphics

/// Platz der Mitteilungsbanner (E25). Neun Plätze; „oben rechts“ ist macOS' eigener Platz und heißt
/// für Seam: nichts anfassen.
enum NotificationPlacement: String, CaseIterable, Sendable {
    case topLeft, topCenter, topRight
    case middleLeft, center, middleRight
    case bottomLeft, bottomCenter, bottomRight

    /// macOS-Standard: Seam verschiebt nichts.
    static let systemDefault: NotificationPlacement = .topRight

    var isSystemDefault: Bool { self == Self.systemDefault }

    var label: String {
        switch self {
        case .topLeft: "Oben links"
        case .topCenter: "Oben Mitte"
        case .topRight: "Oben rechts (macOS)"
        case .middleLeft: "Mitte links"
        case .center: "Bildschirmmitte"
        case .middleRight: "Mitte rechts"
        case .bottomLeft: "Unten links"
        case .bottomCenter: "Unten Mitte"
        case .bottomRight: "Unten rechts"
        }
    }

    /// 0 = links, 1 = Mitte, 2 = rechts.
    var column: Int { Self.allCases.firstIndex(of: self)! % 3 }   // swiftlint:disable:this force_unwrapping
    /// 0 = oben, 1 = Mitte, 2 = unten.
    var row: Int { Self.allCases.firstIndex(of: self)! / 3 }      // swiftlint:disable:this force_unwrapping

    /// Abstand zum Rand, wie macOS ihn rechts lässt (gemessen: 3424 bei 3440 Breite).
    static let margin: CGFloat = 16

    /// Versatz für das Mitteilungsfenster, damit der Bannerstapel am gewünschten Platz liegt.
    /// `stack`: Stapel an macOS' eigenem Platz (Fenster unverschoben), `visible`: sichtbarer Bereich
    /// des Bildschirms, beides in Bedienungshilfen-Koordinaten. E25a.4: Der Stapel bleibt vollständig
    /// im sichtbaren Bereich.
    func offset(stack: CGRect, visible: CGRect) -> CGVector {
        guard !isSystemDefault, !stack.isEmpty, !visible.isEmpty else { return .zero }
        let m = Self.margin
        var x: CGFloat
        switch column {
        case 0: x = visible.minX + m
        case 1: x = visible.midX - stack.width / 2
        default: x = stack.minX
        }
        var y: CGFloat
        switch row {
        case 0: y = stack.minY
        case 1: y = visible.midY - stack.height / 2
        default: y = visible.maxY - m - stack.height
        }
        x = Self.clamp(x, visible.minX, visible.maxX - stack.width)
        y = Self.clamp(y, visible.minY, visible.maxY - stack.height)
        return CGVector(dx: (x - stack.minX).rounded(), dy: (y - stack.minY).rounded())
    }

    /// Wie `min(max(v, lo), hi)`, aber bei zu großem Stapel (hi < lo) gewinnt der obere/linke Rand.
    private static func clamp(_ v: CGFloat, _ lo: CGFloat, _ hi: CGFloat) -> CGFloat {
        hi < lo ? lo : min(max(v, lo), hi)
    }
}
