import Foundation

/// Schneidet den stdout-Strom des Adapters in Zeilen (E17c). Eine Zeile über
/// `maxLineBytes` wird komplett verworfen und gezählt – auch wenn sie über mehrere
/// Pakete verteilt ankommt –, damit ein entgleister Strom Seam nicht volllaufen lässt.
struct LineSplitter {
    let maxLineBytes: Int
    private(set) var dropped = 0
    private var buffer = Data()
    private var skipping = false

    init(maxLineBytes: Int) { self.maxLineBytes = maxLineBytes }

    mutating func feed(_ chunk: Data) -> [Data] {
        var lines: [Data] = []
        for byte in chunk {
            if byte == 0x0A {
                if skipping {
                    skipping = false
                } else if !buffer.isEmpty {
                    lines.append(buffer)
                }
                buffer.removeAll(keepingCapacity: true)
                continue
            }
            guard !skipping else { continue }
            buffer.append(byte)
            if buffer.count > maxLineBytes {
                dropped += 1
                skipping = true
                buffer.removeAll(keepingCapacity: true)
            }
        }
        return lines
    }
}
