import SwiftUI
import UserNotifications

/// Kleiner Bildschirm mit neun Punkten (E25): Klick auf einen Punkt wählt den Platz der Banner.
/// Für VoiceOver ist jeder Punkt ein Knopf mit Namen und Auswahlzustand.
struct NotificationPlacementPicker: View {
    @Binding var selection: NotificationPlacement

    private let screenSize = CGSize(width: 220, height: 124)

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 10)
                .fill(FamilyTheme.accent.opacity(0.12))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(FamilyTheme.cardStroke, lineWidth: 1))
            // Menüleiste als Andeutung
            Rectangle()
                .fill(FamilyTheme.textSecondary.opacity(0.18))
                .frame(height: 8)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 10, topTrailingRadius: 10))
            bannerPreview
            ForEach(NotificationPlacement.allCases, id: \.self) { p in
                dot(p)
            }
        }
        .frame(width: screenSize.width, height: screenSize.height)
        .animation(.snappy(duration: 0.2), value: selection)
    }

    private func center(of p: NotificationPlacement) -> CGPoint {
        let inset: CGFloat = 18
        let xs = [inset, screenSize.width / 2, screenSize.width - inset]
        let ys = [inset + 6, screenSize.height / 2 + 4, screenSize.height - inset]
        return CGPoint(x: xs[p.column], y: ys[p.row])
    }

    private var bannerPreview: some View {
        let c = center(of: selection)
        let w: CGFloat = 70, h: CGFloat = 18
        let x = min(max(c.x - w / 2, 4), screenSize.width - w - 4)
        let y = min(max(c.y - h / 2, 11), screenSize.height - h - 4)
        return RoundedRectangle(cornerRadius: 6)
            .fill(FamilyTheme.card)
            .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
            .frame(width: w, height: h)
            .offset(x: x, y: y)
            .accessibilityHidden(true)
    }

    private func dot(_ p: NotificationPlacement) -> some View {
        let on = p == selection
        let c = center(of: p)
        return Button { selection = p } label: {
            Circle()
                .fill(on ? FamilyTheme.accent : FamilyTheme.textSecondary.opacity(0.35))
                .frame(width: on ? 12 : 9, height: on ? 12 : 9)
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .offset(x: c.x - 12, y: c.y - 12)
        .help(p.label)
        .accessibilityLabel(p.label)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Testmitteilung (E25): fragt die Mitteilungs-Erlaubnis erst beim ersten Klick an.
@MainActor
enum TestNotification {

    /// Zeigt Banner auch, während Seam vorne ist (sonst unterdrückt macOS sie für die aktive App).
    private final class Presenter: NSObject, UNUserNotificationCenterDelegate {
        func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification)
            async -> UNNotificationPresentationOptions { [.banner] }
    }
    private static let presenter = Presenter()

    /// Rückgabe: Fehlertext für die Einstellungen, nil = verschickt.
    static func send() async -> String? {
        let center = UNUserNotificationCenter.current()
        center.delegate = presenter
        let granted = (try? await center.requestAuthorization(options: [.alert])) ?? false
        guard granted else { return "Mitteilungen für Seam sind in den Systemeinstellungen aus" }
        let content = UNMutableNotificationContent()
        content.title = "Seam"
        content.body = "So erscheinen Mitteilungen an diesem Platz."
        do {
            try await center.add(UNNotificationRequest(identifier: "seam-test-\(UUID().uuidString)",
                                                       content: content, trigger: nil))
            return nil
        } catch {
            return "Testmitteilung nicht verschickt"
        }
    }
}
