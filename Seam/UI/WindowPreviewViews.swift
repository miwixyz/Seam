import AppKit
import SwiftUI

/// Gemeinsamer Zustand für Umschalter und Dock-Vorschau (E21).
@MainActor
@Observable
final class PreviewModel {
    var windows: [CatalogWindow] = []
    var images: [CGWindowID: NSImage] = [:]
    var selection = 0
    var size: PreviewSize = .normal
    var columns = 1
    /// Dock-Vorschau: eine Zeile, keine Markierung beim Öffnen.
    var showsSelection = true
    /// Umschalter-Suche (1.8): nil = keine Suche, sonst der getippte Text. Die Dock-Vorschau setzt es nie.
    var query: String?
    @ObservationIgnored var onHover: ((Int) -> Void)?
    @ObservationIgnored var onClick: ((Int) -> Void)?
    /// Zeigerlage beim Öffnen. Öffnet sich die Vorschau unter dem ruhenden Zeiger, meldet macOS ein
    /// Hover, ohne dass jemand die Maus bewegt hat — die Kachel darunter würde die Auswahl übernehmen.
    @ObservationIgnored private var pointerAtOpen: CGPoint?
    @ObservationIgnored private var lastHovered: Int?

    func reset(_ list: [CatalogWindow], size: PreviewSize, columns: Int, selection: Int) {
        windows = list
        self.size = size
        self.columns = max(1, columns)
        self.selection = selection
        images = list.reduce(into: [:]) { r, w in r[w.id] = WindowCatalog.cachedImage(w.id) }
        pointerAtOpen = NSEvent.mouseLocation
        lastHovered = nil
        query = nil
    }

    /// Zeiger über Kachel `i`. Zählt erst, wenn sich der Zeiger seit dem Öffnen bewegt hat.
    func hover(_ i: Int, pointer: CGPoint) {
        guard Self.pointerMoved(from: pointerAtOpen, to: pointer) else { return }
        pointerAtOpen = nil
        guard lastHovered != i else { return }
        lastHovered = i
        onHover?(i)
    }

    /// Getestet: mehr als 3 pt seit dem Öffnen (nil = schon bewegt).
    nonisolated static func pointerMoved(from start: CGPoint?, to now: CGPoint) -> Bool {
        guard let start else { return true }
        return hypot(now.x - start.x, now.y - start.y) > 3
    }
}

/// Randloses Schwebefenster. Nimmt Tastatur nur an, wenn es selbst Fokus hat (E21d) —
/// es gibt keine Beobachtung außerhalb dieses Fensters.
final class PreviewPanel: NSPanel {
    var onKey: ((NSEvent) -> Void)?
    var acceptsKey = false

    override var canBecomeKey: Bool { acceptsKey }
    override var canBecomeMain: Bool { false }
    override func keyDown(with event: NSEvent) { onKey?(event) }

    /// Im Umschalter ist ⌘ gehalten: Q kommt als ⌘Q an und ging bis 0.12.0 an Seams Menü „Beenden“
    /// (Sichttest 18.11.). Solange das Panel Tasten annimmt, gehören ⌘-Tasten ihm.
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard acceptsKey else { return super.performKeyEquivalent(with: event) }
        onKey?(event)
        return true
    }

    /// E21h: randlos, Seam wird nicht aktiv, auf jedem Space, nicht im eigenen Umschalter.
    static func make(model: PreviewModel) -> PreviewPanel {
        let p = PreviewPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                             backing: .buffered, defer: false)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        p.level = .popUpMenu
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        p.hidesOnDeactivate = false
        p.isReleasedWhenClosed = false

        let glass = NSVisualEffectView()
        glass.material = .hudWindow
        glass.blendingMode = .behindWindow
        glass.state = .active
        glass.wantsLayer = true
        glass.layer?.cornerRadius = 18
        glass.layer?.masksToBounds = true
        let host = FirstClickHostingView(rootView: WindowGridView(model: model))
        host.translatesAutoresizingMaskIntoConstraints = false
        glass.addSubview(host)
        NSLayoutConstraint.activate([
            host.leadingAnchor.constraint(equalTo: glass.leadingAnchor),
            host.trailingAnchor.constraint(equalTo: glass.trailingAnchor),
            host.topAnchor.constraint(equalTo: glass.topAnchor),
            host.bottomAnchor.constraint(equalTo: glass.bottomAnchor),
        ])
        p.contentView = glass
        return p
    }

    /// Größe, die der Inhalt braucht.
    var fittingSize: NSSize {
        (contentView?.subviews.first as? NSHostingView<WindowGridView>)?.fittingSize ?? .zero
    }
}

/// Suchzeile im Umschalter: das Getippte, bei null Treffern ein Hinweis.
private struct SearchLine: View {
    let query: String
    let empty: Bool

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            Text(verbatim: query).font(.system(size: 13, weight: .medium))
            if empty { Text("Keine Treffer").font(.system(size: 12)).foregroundStyle(.secondary) }
            Spacer(minLength: 0)
        }
        .frame(minWidth: 240, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("Suche: \(query)"))
    }
}

/// Erster Klick zählt, auch wenn das Fenster nicht vorn ist (Dock-Vorschau).
private final class FirstClickHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

struct WindowGridView: View {
    let model: PreviewModel
    nonisolated static let spacing: CGFloat = 6
    nonisolated static let padding: CGFloat = 12

    /// Eine Kachel mit ihrer Position. Fenster und Index reisen zusammen, damit SwiftUI beim
    /// Schrumpfen der Liste nie mit einem alten Index in `model.windows` greift (Absturz 18.11.).
    struct Tile: Identifiable {
        let index: Int
        let window: CatalogWindow
        var id: CGWindowID { window.id }
    }

    nonisolated static func rows(_ windows: [CatalogWindow], columns: Int) -> [[Tile]] {
        let tiles = windows.enumerated().map { Tile(index: $0.offset, window: $0.element) }
        let step = max(1, columns)
        return stride(from: 0, to: tiles.count, by: step).map { Array(tiles[$0..<min($0 + step, tiles.count)]) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Self.spacing) {
            if let query = model.query { SearchLine(query: query, empty: model.windows.isEmpty) }
            ForEach(Self.rows(model.windows, columns: model.columns), id: \.first?.id) { row in
                HStack(alignment: .top, spacing: Self.spacing) {
                    ForEach(row) { tile in
                        let w = tile.window
                        WindowTile(window: w, image: model.images[w.id], width: model.size.tileWidth,
                                   selected: model.showsSelection && tile.index == model.selection)
                            .contentShape(Rectangle())
                            .onContinuousHover { phase in
                                if case .active = phase { model.hover(tile.index, pointer: NSEvent.mouseLocation) }
                            }
                            .onTapGesture { model.onClick?(tile.index) }
                    }
                }
            }
        }
        .padding(Self.padding)
        .fixedSize()
    }
}

/// Eine Kachel: Vorschaubild (oder großes App-Symbol), darunter Symbol + Titel.
/// Titel ist fremder Text: nur `Text(verbatim:)` (E21c).
struct WindowTile: View {
    let window: CatalogWindow
    let image: NSImage?
    let width: CGFloat
    let selected: Bool

    var body: some View {
        let app = window.app
        let icon = app?.icon ?? NSWorkspace.shared.icon(for: .application)
        let name = WindowCatalog.sanitize(app?.localizedName)
        VStack(alignment: .leading, spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.black.opacity(0.22))
                if let image {
                    Image(nsImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .padding(4)
                } else {
                    Image(nsImage: icon)
                        .resizable()
                        .frame(width: width * 0.3, height: width * 0.3)
                }
                if !window.onScreen {
                    Image(systemName: "rectangle.stack")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(5)
                        .background(.black.opacity(0.45), in: Circle())
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .padding(6)
                        .help("Minimiert oder auf einem anderen Schreibtisch")
                }
            }
            .frame(width: width, height: (width * 0.62).rounded())
            HStack(spacing: 6) {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: 16, height: 16)
                Text(verbatim: window.title.isEmpty ? name : window.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(width: width, alignment: .leading)
        }
        .padding(7)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(selected ? Color.accentColor.opacity(0.32) : Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(selected ? Color.accentColor : Color.clear, lineWidth: 2)
        )
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
