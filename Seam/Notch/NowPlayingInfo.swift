import Foundation

/// Bereinigter Wiedergabe-Zustand aus einer Adapter-Zeile (E17c). Alles, was hier
/// ankommt, kann eine beliebige Website gesetzt haben – deshalb gekürzt und ohne
/// Steuer- und Richtungszeichen.
struct NowPlayingInfo: Equatable, Sendable {
    let title: String
    let artist: String?
    let album: String?
    /// App für Symbol/Name. Safari meldet den WebKit-Hilfsprozess → Eltern-App (Mitschnitt 18.10.).
    let appBundleID: String?
    let isPlaying: Bool
    let duration: TimeInterval?
    let elapsedAtStamp: TimeInterval
    let stamp: Date
    let rate: Double
    let contentID: String?
    /// Base64, noch nicht dekodiert (Artwork.decode begrenzt Größe und Typ).
    let artworkBase64: String?

    static let maxTextLength = 300

    /// Browser liefern zuerst Titel ohne Interpret/Dauer (Mitschnitt 18.10.).
    var isIncomplete: Bool { artist == nil || duration == nil }

    func elapsed(at now: Date) -> TimeInterval {
        let run = isPlaying ? now.timeIntervalSince(stamp) * rate : 0
        let value = max(0, elapsedAtStamp + run)
        return duration.map { min(value, $0) } ?? value
    }

    private struct Envelope: Decodable { let payload: Payload? }
    private struct Payload: Decodable {
        let title: String?
        let artist: String?
        let album: String?
        let bundleIdentifier: String?
        let parentApplicationBundleIdentifier: String?
        let playing: Bool?
        let playbackRate: Double?
        let durationMicros: Double?
        let elapsedTimeMicros: Double?
        let timestampEpochMicros: Double?
        let contentItemIdentifier: String?
        let artworkData: String?
    }

    static func parse(line: Data) -> NowPlayingInfo? {
        guard let env = try? JSONDecoder().decode(Envelope.self, from: line),
              let p = env.payload, let title = sanitize(p.title) else { return nil }
        let playing = p.playing ?? false
        return NowPlayingInfo(
            title: title,
            artist: sanitize(p.artist),
            album: sanitize(p.album),
            appBundleID: bundleID(p.parentApplicationBundleIdentifier) ?? bundleID(p.bundleIdentifier),
            isPlaying: playing,
            duration: p.durationMicros.flatMap { $0 > 0 ? $0 / 1_000_000 : nil },
            elapsedAtStamp: (p.elapsedTimeMicros ?? 0) / 1_000_000,
            stamp: p.timestampEpochMicros.map { Date(timeIntervalSince1970: $0 / 1_000_000) } ?? Date(),
            rate: p.playbackRate ?? (playing ? 1 : 0),
            contentID: sanitize(p.contentItemIdentifier),
            artworkBase64: p.artworkData)
    }

    /// Kürzen, Steuerzeichen und Richtungs-Überschreibungen (U+202A–202E, U+2066–2069) weg.
    static func sanitize(_ s: String?) -> String? {
        guard let s else { return nil }
        let bidi: ClosedRange<UInt32> = 0x202A...0x202E
        let isolate: ClosedRange<UInt32> = 0x2066...0x2069
        let kept = s.unicodeScalars.filter {
            !CharacterSet.controlCharacters.contains($0) && !bidi.contains($0.value) && !isolate.contains($0.value)
        }
        let cleaned = String(String.UnicodeScalarView(kept)).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        return String(cleaned.prefix(maxTextLength))
    }

    /// Nur plausible Bundle-IDs weiterreichen (gleiche Prüfung wie bei den Link-Regeln).
    private static func bundleID(_ s: String?) -> String? {
        guard let s, LinkRules.isBundleID(s) else { return nil }
        return s
    }
}
