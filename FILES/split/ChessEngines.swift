import Foundation

@_silgen_name("sf_analyze")
private func sfAnalyze(
    _ fen: UnsafePointer<CChar>?,
    _ elo: Int32,
    _ depth: Int32,
    _ movetime: Int32
) -> UnsafePointer<CChar>?

@_silgen_name("sf_version")
private func sfVersion() -> UnsafePointer<CChar>?

@_silgen_name("sf_free")
private func sfFree(_ pointer: UnsafePointer<CChar>?)

struct LocalStockfishResult {
    let bestMove: String
    let score: Int
    let depth: Int
    let principalVariation: String
}

enum LocalStockfish {
    static var version: String {
        guard let pointer = sfVersion() else { return "Stockfish unavailable" }
        defer { sfFree(pointer) }
        return String(cString: pointer)
    }

    static func analyze(
        fen: String,
        elo: Int,
        depth: Int = 6,
        movetime: Int = 200
    ) -> LocalStockfishResult? {
        guard let raw = fen.withCString({ pointer in
            sfAnalyze(pointer, Int32(elo), Int32(depth), Int32(movetime))
        }) else { return nil }
        defer { sfFree(raw) }

        let text = String(cString: raw)
        let parts = text.split(separator: "|", omittingEmptySubsequences: false)
        guard parts.count >= 4, parts[0] != "error", !parts[0].isEmpty else { return nil }
        return LocalStockfishResult(
            bestMove: String(parts[0]),
            score: Int(parts[1]) ?? 0,
            depth: Int(parts[2]) ?? 0,
            principalVariation: String(parts[3])
        )
    }

    static func move(fromUCI uci: String, in position: ChessPosition) -> ChessMove? {
        let text = uci.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard text.count >= 4 else { return nil }
        let start = text.index(text.startIndex, offsetBy: 2)
        let promotionStart = text.index(text.startIndex, offsetBy: 4)
        guard let from = ChessSquare.parse(String(text[..<start])),
              let to = ChessSquare.parse(String(text[start..<promotionStart])) else { return nil }

        let promotionText = String(text[promotionStart...])
        let promotion: ChessKind?
        switch promotionText {
        case "q": promotion = .queen
        case "r": promotion = .rook
        case "b": promotion = .bishop
        case "n": promotion = .knight
        default: promotion = nil
        }

        return position.legalMoves(for: position.turn).first { move in
            move.from == from && move.to == to && move.promotion == promotion
        }
    }
}

enum LocalMaia {
    struct Prediction {
        let uci: String
        let probability: Double
        let source: String
    }

    private static let modelName = "Maia2Rapid"
    private static let lock = NSLock()
    private static var cachedModel: MLModel?
    private static var modelLoadFailed = false

    private static let moveList: [String] = {
        let text = """
a1h8 a1a8 a1g7 a1a7 a1f6 a1a6 a1e5 a1a5 a1d4 a1a4 a1c3 a1a3 a1b2 a1a2 a1h1 a1g1
a1f1 a1e1 a1d1 a1c1 a1b1 a1b3 a1c2 b1b8 b1h7 b1b7 b1g6 b1b6 b1f5 b1b5 b1e4 b1b4
b1d3 b1b3 b1c2 b1b2 b1a2 b1h1 b1g1 b1f1 b1e1 b1d1 b1c1 b1a1 b1c3 b1a3 b1d2 c1c8
c1c7 c1h6 c1c6 c1g5 c1c5 c1f4 c1c4 c1e3 c1c3 c1a3 c1d2 c1c2 c1b2 c1h1 c1g1 c1f1
c1e1 c1d1 c1b1 c1a1 c1d3 c1b3 c1e2 c1a2 d1d8 d1d7 d1d6 d1h5 d1d5 d1g4 d1d4 d1a4
d1f3 d1d3 d1b3 d1e2 d1d2 d1c2 d1h1 d1g1 d1f1 d1e1 d1c1 d1b1 d1a1 d1e3 d1c3 d1f2
d1b2 e1e8 e1e7 e1e6 e1e5 e1a5 e1h4 e1e4 e1b4 e1g3 e1e3 e1c3 e1f2 e1e2 e1d2 e1h1
e1g1 e1f1 e1d1 e1c1 e1b1 e1a1 e1f3 e1d3 e1g2 e1c2 f1f8 f1f7 f1f6 f1a6 f1f5 f1b5
f1f4 f1c4 f1h3 f1f3 f1d3 f1g2 f1f2 f1e2 f1h1 f1g1 f1e1 f1d1 f1c1 f1b1 f1a1 f1g3
f1e3 f1h2 f1d2 g1g8 g1g7 g1a7 g1g6 g1b6 g1g5 g1c5 g1g4 g1d4 g1g3 g1e3 g1h2 g1g2
g1f2 g1h1 g1f1 g1e1 g1d1 g1c1 g1b1 g1a1 g1h3 g1f3 g1e2 h1h8 h1a8 h1h7 h1b7 h1h6
h1c6 h1h5 h1d5 h1h4 h1e4 h1h3 h1f3 h1h2 h1g2 h1g1 h1f1 h1e1 h1d1 h1c1 h1b1 h1a1
h1g3 h1f2 a2g8 a2a8 a2f7 a2a7 a2e6 a2a6 a2d5 a2a5 a2c4 a2a4 a2b3 a2a3 a2h2 a2g2
a2f2 a2e2 a2d2 a2c2 a2b2 a2b1 a2a1 a2b4 a2c3 a2c1 b2h8 b2b8 b2g7 b2b7 b2f6 b2b6
b2e5 b2b5 b2d4 b2b4 b2c3 b2b3 b2a3 b2h2 b2g2 b2f2 b2e2 b2d2 b2c2 b2a2 b2c1 b2b1
b2a1 b2c4 b2a4 b2d3 b2d1 c2c8 c2h7 c2c7 c2g6 c2c6 c2f5 c2c5 c2e4 c2c4 c2a4 c2d3
c2c3 c2b3 c2h2 c2g2 c2f2 c2e2 c2d2 c2b2 c2a2 c2d1 c2c1 c2b1 c2d4 c2b4 c2e3 c2a3
c2e1 c2a1 d2d8 d2d7 d2h6 d2d6 d2g5 d2d5 d2a5 d2f4 d2d4 d2b4 d2e3 d2d3 d2c3 d2h2
d2g2 d2f2 d2e2 d2c2 d2b2 d2a2 d2e1 d2d1 d2c1 d2e4 d2c4 d2f3 d2b3 d2f1 d2b1 e2e8
e2e7 e2e6 e2a6 e2h5 e2e5 e2b5 e2g4 e2e4 e2c4 e2f3 e2e3 e2d3 e2h2 e2g2 e2f2 e2d2
e2c2 e2b2 e2a2 e2f1 e2e1 e2d1 e2f4 e2d4 e2g3 e2c3 e2g1 e2c1 f2f8 f2f7 f2a7 f2f6
f2b6 f2f5 f2c5 f2h4 f2f4 f2d4 f2g3 f2f3 f2e3 f2h2 f2g2 f2e2 f2d2 f2c2 f2b2 f2a2
f2g1 f2f1 f2e1 f2g4 f2e4 f2h3 f2d3 f2h1 f2d1 g2g8 g2a8 g2g7 g2b7 g2g6 g2c6 g2g5
g2d5 g2g4 g2e4 g2h3 g2g3 g2f3 g2h2 g2f2 g2e2 g2d2 g2c2 g2b2 g2a2 g2h1 g2g1 g2f1
g2h4 g2f4 g2e3 g2e1 h2h8 h2b8 h2h7 h2c7 h2h6 h2d6 h2h5 h2e5 h2h4 h2f4 h2h3 h2g3
h2g2 h2f2 h2e2 h2d2 h2c2 h2b2 h2a2 h2h1 h2g1 h2g4 h2f3 h2f1 a3f8 a3a8 a3e7 a3a7
a3d6 a3a6 a3c5 a3a5 a3b4 a3a4 a3h3 a3g3 a3f3 a3e3 a3d3 a3c3 a3b3 a3b2 a3a2 a3c1
a3a1 a3b5 a3c4 a3c2 a3b1 b3g8 b3b8 b3f7 b3b7 b3e6 b3b6 b3d5 b3b5 b3c4 b3b4 b3a4
b3h3 b3g3 b3f3 b3e3 b3d3 b3c3 b3a3 b3c2 b3b2 b3a2 b3d1 b3b1 b3c5 b3a5 b3d4 b3d2
b3c1 b3a1 c3h8 c3c8 c3g7 c3c7 c3f6 c3c6 c3e5 c3c5 c3a5 c3d4 c3c4 c3b4 c3h3 c3g3
c3f3 c3e3 c3d3 c3b3 c3a3 c3d2 c3c2 c3b2 c3e1 c3c1 c3a1 c3d5 c3b5 c3e4 c3a4 c3e2
c3a2 c3d1 c3b1 d3d8 d3h7 d3d7 d3g6 d3d6 d3a6 d3f5 d3d5 d3b5 d3e4 d3d4 d3c4 d3h3
d3g3 d3f3 d3e3 d3c3 d3b3 d3a3 d3e2 d3d2 d3c2 d3f1 d3d1 d3b1 d3e5 d3c5 d3f4 d3b4
d3f2 d3b2 d3e1 d3c1 e3e8 e3e7 e3a7 e3h6 e3e6 e3b6 e3g5 e3e5 e3c5 e3f4 e3e4 e3d4
e3h3 e3g3 e3f3 e3d3 e3c3 e3b3 e3a3 e3f2 e3e2 e3d2 e3g1 e3e1 e3c1 e3f5 e3d5 e3g4
e3c4 e3g2 e3c2 e3f1 e3d1 f3f8 f3a8 f3f7 f3b7 f3f6 f3c6 f3h5 f3f5 f3d5 f3g4 f3f4
f3e4 f3h3 f3g3 f3e3 f3d3 f3c3 f3b3 f3a3 f3g2 f3f2 f3e2 f3h1 f3f1 f3d1 f3g5 f3e5
f3h4 f3d4 f3h2 f3d2 f3g1 f3e1 g3g8 g3b8 g3g7 g3c7 g3g6 g3d6 g3g5 g3e5 g3h4 g3g4
g3f4 g3h3 g3f3 g3e3 g3d3 g3c3 g3b3 g3a3 g3h2 g3g2 g3f2 g3g1 g3e1 g3h5 g3f5 g3e4
g3e2 g3h1 g3f1 h3h8 h3c8 h3h7 h3d7 h3h6 h3e6 h3h5 h3f5 h3h4 h3g4 h3g3 h3f3 h3e3
h3d3 h3c3 h3b3 h3a3 h3h2 h3g2 h3h1 h3f1 h3g5 h3f4 h3f2 h3g1 a4e8 a4a8 a4d7 a4a7
a4c6 a4a6 a4b5 a4a5 a4h4 a4g4 a4f4 a4e4 a4d4 a4c4 a4b4 a4b3 a4a3 a4c2 a4a2 a4d1
a4a1 a4b6 a4c5 a4c3 a4b2 b4f8 b4b8 b4e7 b4b7 b4d6 b4b6 b4c5 b4b5 b4a5 b4h4 b4g4
b4f4 b4e4 b4d4 b4c4 b4a4 b4c3 b4b3 b4a3 b4d2 b4b2 b4e1 b4b1 b4c6 b4a6 b4d5 b4d3
b4c2 b4a2 c4g8 c4c8 c4f7 c4c7 c4e6 c4c6 c4a6 c4d5 c4c5 c4b5 c4h4 c4g4 c4f4 c4e4
c4d4 c4b4 c4a4 c4d3 c4c3 c4b3 c4e2 c4c2 c4a2 c4f1 c4c1 c4d6 c4b6 c4e5 c4a5 c4e3
c4a3 c4d2 c4b2 d4h8 d4d8 d4g7 d4d7 d4a7 d4f6 d4d6 d4b6 d4e5 d4d5 d4c5 d4h4 d4g4
d4f4 d4e4 d4c4 d4b4 d4a4 d4e3 d4d3 d4c3 d4f2 d4d2 d4b2 d4g1 d4d1 d4a1 d4e6 d4c6
d4f5 d4b5 d4f3 d4b3 d4e2 d4c2 e4e8 e4a8 e4h7 e4e7 e4b7 e4g6 e4e6 e4c6 e4f5 e4e5
e4d5 e4h4 e4g4 e4f4 e4d4 e4c4 e4b4 e4a4 e4f3 e4e3 e4d3 e4g2 e4e2 e4c2 e4h1 e4e1
e4b1 e4f6 e4d6 e4g5 e4c5 e4g3 e4c3 e4f2 e4d2 f4f8 f4b8 f4f7 f4c7 f4h6 f4f6 f4d6
f4g5 f4f5 f4e5 f4h4 f4g4 f4e4 f4d4 f4c4 f4b4 f4a4 f4g3 f4f3 f4e3 f4h2 f4f2 f4d2
f4f1 f4c1 f4g6 f4e6 f4h5 f4d5 f4h3 f4d3 f4g2 f4e2 g4g8 g4c8 g4g7 g4d7 g4g6 g4e6
g4h5 g4g5 g4f5 g4h4 g4f4 g4e4 g4d4 g4c4 g4b4 g4a4 g4h3 g4g3 g4f3 g4g2 g4e2 g4g1
g4d1 g4h6 g4f6 g4e5 g4e3 g4h2 g4f2 h4h8 h4d8 h4h7 h4e7 h4h6 h4f6 h4h5 h4g5 h4g4
h4f4 h4e4 h4d4 h4c4 h4b4 h4a4 h4h3 h4g3 h4h2 h4f2 h4h1 h4e1 h4g6 h4f5 h4f3 h4g2
a5d8 a5a8 a5c7 a5a7 a5b6 a5a6 a5h5 a5g5 a5f5 a5e5 a5d5 a5c5 a5b5 a5b4 a5a4 a5c3
a5a3 a5d2 a5a2 a5e1 a5a1 a5b7 a5c6 a5c4 a5b3 b5e8 b5b8 b5d7 b5b7 b5c6 b5b6 b5a6
b5h5 b5g5 b5f5 b5e5 b5d5 b5c5 b5a5 b5c4 b5b4 b5a4 b5d3 b5b3 b5e2 b5b2 b5f1 b5b1
b5c7 b5a7 b5d6 b5d4 b5c3 b5a3 c5f8 c5c8 c5e7 c5c7 c5a7 c5d6 c5c6 c5b6 c5h5 c5g5
c5f5 c5e5 c5d5 c5b5 c5a5 c5d4 c5c4 c5b4 c5e3 c5c3 c5a3 c5f2 c5c2 c5g1 c5c1 c5d7
c5b7 c5e6 c5a6 c5e4 c5a4 c5d3 c5b3 d5g8 d5d8 d5a8 d5f7 d5d7 d5b7 d5e6 d5d6 d5c6
d5h5 d5g5 d5f5 d5e5 d5c5 d5b5 d5a5 d5e4 d5d4 d5c4 d5f3 d5d3 d5b3 d5g2 d5d2 d5a2
d5h1 d5d1 d5e7 d5c7 d5f6 d5b6 d5f4 d5b4 d5e3 d5c3 e5h8 e5e8 e5b8 e5g7 e5e7 e5c7
e5f6 e5e6 e5d6 e5h5 e5g5 e5f5 e5d5 e5c5 e5b5 e5a5 e5f4 e5e4 e5d4 e5g3 e5e3 e5c3
e5h2 e5e2 e5b2 e5e1 e5a1 e5f7 e5d7 e5g6 e5c6 e5g4 e5c4 e5f3 e5d3 f5f8 f5c8 f5h7
f5f7 f5d7 f5g6 f5f6 f5e6 f5h5 f5g5 f5e5 f5d5 f5c5 f5b5 f5a5 f5g4 f5f4 f5e4 f5h3
f5f3 f5d3 f5f2 f5c2 f5f1 f5b1 f5g7 f5e7 f5h6 f5d6 f5h4 f5d4 f5g3 f5e3 g5g8 g5d8
g5g7 g5e7 g5h6 g5g6 g5f6 g5h5 g5f5 g5e5 g5d5 g5c5 g5b5 g5a5 g5h4 g5g4 g5f4 g5g3
g5e3 g5g2 g5d2 g5g1 g5c1 g5h7 g5f7 g5e6 g5e4 g5h3 g5f3 h5h8 h5e8 h5h7 h5f7 h5h6
h5g6 h5g5 h5f5 h5e5 h5d5 h5c5 h5b5 h5a5 h5h4 h5g4 h5h3 h5f3 h5h2 h5e2 h5h1 h5d1
h5g7 h5f6 h5f4 h5g3 a6c8 a6a8 a6b7 a6a7 a6h6 a6g6 a6f6 a6e6 a6d6 a6c6 a6b6 a6b5
a6a5 a6c4 a6a4 a6d3 a6a3 a6e2 a6a2 a6f1 a6a1 a6b8 a6c7 a6c5 a6b4 b6d8 b6b8 b6c7
b6b7 b6a7 b6h6 b6g6 b6f6 b6e6 b6d6 b6c6 b6a6 b6c5 b6b5 b6a5 b6d4 b6b4 b6e3 b6b3
b6f2 b6b2 b6g1 b6b1 b6c8 b6a8 b6d7 b6d5 b6c4 b6a4 c6e8 c6c8 c6a8 c6d7 c6c7 c6b7
c6h6 c6g6 c6f6 c6e6 c6d6 c6b6 c6a6 c6d5 c6c5 c6b5 c6e4 c6c4 c6a4 c6f3 c6c3 c6g2
c6c2 c6h1 c6c1 c6d8 c6b8 c6e7 c6a7 c6e5 c6a5 c6d4 c6b4 d6f8 d6d8 d6b8 d6e7 d6d7
d6c7 d6h6 d6g6 d6f6 d6e6 d6c6 d6b6 d6a6 d6e5 d6d5 d6c5 d6f4 d6d4 d6b4 d6g3 d6d3
d6a3 d6h2 d6d2 d6d1 d6e8 d6c8 d6f7 d6b7 d6f5 d6b5 d6e4 d6c4 e6g8 e6e8 e6c8 e6f7
e6e7 e6d7 e6h6 e6g6 e6f6 e6d6 e6c6 e6b6 e6a6 e6f5 e6e5 e6d5 e6g4 e6e4 e6c4 e6h3
e6e3 e6b3 e6e2 e6a2 e6e1 e6f8 e6d8 e6g7 e6c7 e6g5 e6c5 e6f4 e6d4 f6h8 f6f8 f6d8
f6g7 f6f7 f6e7 f6h6 f6g6 f6e6 f6d6 f6c6 f6b6 f6a6 f6g5 f6f5 f6e5 f6h4 f6f4 f6d4
f6f3 f6c3 f6f2 f6b2 f6f1 f6a1 f6g8 f6e8 f6h7 f6d7 f6h5 f6d5 f6g4 f6e4 g6g8 g6e8
g6h7 g6g7 g6f7 g6h6 g6f6 g6e6 g6d6 g6c6 g6b6 g6a6 g6h5 g6g5 g6f5 g6g4 g6e4 g6g3
g6d3 g6g2 g6c2 g6g1 g6b1 g6h8 g6f8 g6e7 g6e5 g6h4 g6f4 h6h8 h6f8 h6h7 h6g7 h6g6
h6f6 h6e6 h6d6 h6c6 h6b6 h6a6 h6h5 h6g5 h6h4 h6f4 h6h3 h6e3 h6h2 h6d2 h6h1 h6c1
h6g8 h6f7 h6f5 h6g4 a7b8 a7a8 a7h7 a7g7 a7f7 a7e7 a7d7 a7c7 a7b7 a7b6 a7a6 a7c5
a7a5 a7d4 a7a4 a7e3 a7a3 a7f2 a7a2 a7g1 a7a1 a7c8 a7c6 a7b5 b7c8 b7b8 b7a8 b7h7
b7g7 b7f7 b7e7 b7d7 b7c7 b7a7 b7c6 b7b6 b7a6 b7d5 b7b5 b7e4 b7b4 b7f3 b7b3 b7g2
b7b2 b7h1 b7b1 b7d8 b7d6 b7c5 b7a5 c7d8 c7c8 c7b8 c7h7 c7g7 c7f7 c7e7 c7d7 c7b7
c7a7 c7d6 c7c6 c7b6 c7e5 c7c5 c7a5 c7f4 c7c4 c7g3 c7c3 c7h2 c7c2 c7c1 c7e8 c7a8
c7e6 c7a6 c7d5 c7b5 d7e8 d7d8 d7c8 d7h7 d7g7 d7f7 d7e7 d7c7 d7b7 d7a7 d7e6 d7d6
d7c6 d7f5 d7d5 d7b5 d7g4 d7d4 d7a4 d7h3 d7d3 d7d2 d7d1 d7f8 d7b8 d7f6 d7b6 d7e5
d7c5 e7f8 e7e8 e7d8 e7h7 e7g7 e7f7 e7d7 e7c7 e7b7 e7a7 e7f6 e7e6 e7d6 e7g5 e7e5
e7c5 e7h4 e7e4 e7b4 e7e3 e7a3 e7e2 e7e1 e7g8 e7c8 e7g6 e7c6 e7f5 e7d5 f7g8 f7f8
f7e8 f7h7 f7g7 f7e7 f7d7 f7c7 f7b7 f7a7 f7g6 f7f6 f7e6 f7h5 f7f5 f7d5 f7f4 f7c4
f7f3 f7b3 f7f2 f7a2 f7f1 f7h8 f7d8 f7h6 f7d6 f7g5 f7e5 g7h8 g7g8 g7f8 g7h7 g7f7
g7e7 g7d7 g7c7 g7b7 g7a7 g7h6 g7g6 g7f6 g7g5 g7e5 g7g4 g7d4 g7g3 g7c3 g7g2 g7b2
g7g1 g7a1 g7e8 g7e6 g7h5 g7f5 h7h8 h7g8 h7g7 h7f7 h7e7 h7d7 h7c7 h7b7 h7a7 h7h6
h7g6 h7h5 h7f5 h7h4 h7e4 h7h3 h7d3 h7h2 h7c2 h7h1 h7b1 h7f8 h7f6 h7g5 a8h8 a8g8
a8f8 a8e8 a8d8 a8c8 a8b8 a8b7 a8a7 a8c6 a8a6 a8d5 a8a5 a8e4 a8a4 a8f3 a8a3 a8g2
a8a2 a8h1 a8a1 a8c7 a8b6 b8h8 b8g8 b8f8 b8e8 b8d8 b8c8 b8a8 b8c7 b8b7 b8a7 b8d6
b8b6 b8e5 b8b5 b8f4 b8b4 b8g3 b8b3 b8h2 b8b2 b8b1 b8d7 b8c6 b8a6 c8h8 c8g8 c8f8
c8e8 c8d8 c8b8 c8a8 c8d7 c8c7 c8b7 c8e6 c8c6 c8a6 c8f5 c8c5 c8g4 c8c4 c8h3 c8c3
c8c2 c8c1 c8e7 c8a7 c8d6 c8b6 d8h8 d8g8 d8f8 d8e8 d8c8 d8b8 d8a8 d8e7 d8d7 d8c7
d8f6 d8d6 d8b6 d8g5 d8d5 d8a5 d8h4 d8d4 d8d3 d8d2 d8d1 d8f7 d8b7 d8e6 d8c6 e8h8
e8g8 e8f8 e8d8 e8c8 e8b8 e8a8 e8f7 e8e7 e8d7 e8g6 e8e6 e8c6 e8h5 e8e5 e8b5 e8e4
e8a4 e8e3 e8e2 e8e1 e8g7 e8c7 e8f6 e8d6 f8h8 f8g8 f8e8 f8d8 f8c8 f8b8 f8a8 f8g7
f8f7 f8e7 f8h6 f8f6 f8d6 f8f5 f8c5 f8f4 f8b4 f8f3 f8a3 f8f2 f8f1 f8h7 f8d7 f8g6
f8e6 g8h8 g8f8 g8e8 g8d8 g8c8 g8b8 g8a8 g8h7 g8g7 g8f7 g8g6 g8e6 g8g5 g8d5 g8g4
g8c4 g8g3 g8b3 g8g2 g8a2 g8g1 g8e7 g8h6 g8f6 h8g8 h8f8 h8e8 h8d8 h8c8 h8b8 h8a8
h8h7 h8g7 h8h6 h8f6 h8h5 h8e5 h8h4 h8d4 h8h3 h8c3 h8h2 h8b2 h8h1 h8a1 h8f7 h8g6
a7a8q a7a8r a7a8b a7a8n a7b8q a7b8r a7b8b a7b8n b7b8q b7b8r b7b8b b7b8n b7a8q b7a8r b7a8b b7a8n
b7c8q b7c8r b7c8b b7c8n c7c8q c7c8r c7c8b c7c8n c7b8q c7b8r c7b8b c7b8n c7d8q c7d8r c7d8b c7d8n
d7d8q d7d8r d7d8b d7d8n d7c8q d7c8r d7c8b d7c8n d7e8q d7e8r d7e8b d7e8n e7e8q e7e8r e7e8b e7e8n
e7d8q e7d8r e7d8b e7d8n e7f8q e7f8r e7f8b e7f8n f7f8q f7f8r f7f8b f7f8n f7e8q f7e8r f7e8b f7e8n
f7g8q f7g8r f7g8b f7g8n g7g8q g7g8r g7g8b g7g8n g7f8q g7f8r g7f8b g7f8n g7h8q g7h8r g7h8b g7h8n
h7h8q h7h8r h7h8b h7h8n h7g8q h7g8r h7g8b h7g8n
"""
        return text.split(separator: " ").map(String.init)
    }()

    private static let moveIndex: [String: Int] = {
        var result: [String: Int] = [:]
        for (index, move) in moveList.enumerated() { result[move] = index }
        return result
    }()

    static var isBundled: Bool {
        Bundle.main.url(forResource: modelName, withExtension: "mlmodelc") != nil
            || Bundle.main.url(forResource: modelName, withExtension: "mlmodel") != nil
    }

    static var statusText: String {
        isBundled
            ? "Maia-2 rapid CoreML bundled offline · \(moveList.count) move outputs"
            : "Maia-2 rapid CoreML is missing from this build"
    }

    static func playerElo() -> Int {
        let defaults = UserDefaults.standard
        let pgnOverride = defaults.integer(forKey: "workshopAnalysisELO")
        if pgnOverride > 0 { return pgnOverride }
        guard let data = defaults.data(forKey: "chess.profile.v1"),
              let state = try? JSONDecoder().decode(ChessSaveState.self, from: data) else { return 1200 }
        return state.elo
    }

    static var onlineEndpoint: String? {
        guard let raw = UserDefaults.standard.string(forKey: "workshopMaiaOnlineURL") else { return nil }
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let url = URL(string: text), let scheme = url.scheme?.lowercased() else { return nil }
        if scheme == "https" { return text }
        if scheme == "http", let host = url.host?.lowercased(), host == "localhost" || host == "127.0.0.1" { return text }
        return nil
    }

    static var hasOnlineEndpoint: Bool { onlineEndpoint != nil }

    static func onlineRequest(fen: String, selfElo: Int, opponentElo: Int) -> URLRequest? {
        guard let endpoint = onlineEndpoint, let url = URL(string: endpoint) else { return nil }
        let body: [String: Any] = [
            "fen": fen,
            "selfElo": selfElo,
            "oppoElo": opponentElo,
            "elo": selfElo
        ]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 6
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])
        let token = UserDefaults.standard.string(forKey: "workshopMaiaOnlineToken")?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !token.isEmpty { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        return request
    }

    static func parseOnlineMove(from data: Data?) -> String? {
        guard let data = data else { return nil }
        if let object = (try? JSONSerialization.jsonObject(with: data, options: [])) as? [String: Any] {
            for key in ["move", "uci", "bestMove"] {
                if let text = object[key] as? String, looksLikeUCI(text) { return text.lowercased() }
            }
            if let nested = object["data"] as? [String: Any] {
                for key in ["move", "uci", "bestMove"] {
                    if let text = nested[key] as? String, looksLikeUCI(text) { return text.lowercased() }
                }
            }
        }
        guard let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
              looksLikeUCI(text) else { return nil }
        return text.lowercased()
    }

    private static func looksLikeUCI(_ text: String) -> Bool {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard value.count == 4 || value.count == 5 else { return false }
        return value.utf8.allSatisfy { byte in
            (byte >= 97 && byte <= 104) || (byte >= 49 && byte <= 56) || (byte >= 97 && byte <= 122)
        }
    }

    static func bestMove(for position: ChessPosition, selfElo: Int, opponentElo: Int) -> Prediction? {
        let blackToMove = position.turn == .black
        let modelPosition = blackToMove ? mirrored(position) : position
        guard let tensor = boardTensor(modelPosition),
              let logits = predict(board: tensor, selfElo: selfElo, opponentElo: opponentElo),
              logits.count == moveList.count else { return nil }

        var candidates: [(uci: String, logit: Double)] = []
        for move in modelPosition.legalMoves(for: .white) {
            let uci = ChessBotEngine.uci(move)
            guard let index = moveIndex[uci], index < logits.count else { continue }
            candidates.append((uci, Double(logits[index])))
        }
        guard !candidates.isEmpty else { return nil }

        let peak = candidates.map(\.logit).max() ?? 0
        let weights = candidates.map { exp($0.logit - peak) }
        let total = weights.reduce(0, +)
        guard total > 0 else { return nil }

        let useTop = Double.random(in: 0...1) < 0.82
        var choice = 0
        if useTop {
            for index in candidates.indices where candidates[index].logit > candidates[choice].logit {
                choice = index
            }
        } else {
            let roll = Double.random(in: 0..<total)
            var running = 0.0
            for index in weights.indices {
                running += weights[index]
                if roll <= running {
                    choice = index
                    break
                }
            }
        }

        for index in [choice] + candidates.indices.filter({ $0 != choice }) {
            let modelUCI = candidates[index].uci
            let finalUCI = blackToMove ? mirrorUCI(modelUCI) : modelUCI
            guard LocalStockfish.move(fromUCI: finalUCI, in: position) != nil else { continue }
            return Prediction(
                uci: finalUCI,
                probability: weights[index] / total,
                source: "maia2 rapid"
            )
        }
        return nil
    }

    private static func loadModel() -> MLModel? {
        if let cachedModel { return cachedModel }
        if modelLoadFailed { return nil }
        lock.lock()
        defer { lock.unlock() }
        if let cachedModel { return cachedModel }

        var modelURL = Bundle.main.url(forResource: modelName, withExtension: "mlmodelc")
        if modelURL == nil, let source = Bundle.main.url(forResource: modelName, withExtension: "mlmodel") {
            modelURL = try? MLModel.compileModel(at: source)
        }
        guard let modelURL else {
            modelLoadFailed = true
            return nil
        }

        let configuration = MLModelConfiguration()
        configuration.computeUnits = .all
        do {
            let model = try MLModel(contentsOf: modelURL, configuration: configuration)
            cachedModel = model
            return model
        } catch {
            modelLoadFailed = true
            return nil
        }
    }

    private static func predict(board: MLMultiArray, selfElo: Int, opponentElo: Int) -> [Float]? {
        guard let model = loadModel() else { return nil }
        guard let selfArray = try? MLMultiArray(shape: [1], dataType: .int32),
              let opponentArray = try? MLMultiArray(shape: [1], dataType: .int32) else { return nil }
        selfArray[[0] as [NSNumber]] = NSNumber(value: eloCategory(selfElo))
        opponentArray[[0] as [NSNumber]] = NSNumber(value: eloCategory(opponentElo))
        guard let provider = try? MLDictionaryFeatureProvider(dictionary: [
            "board": board,
            "selfElo": selfArray,
            "oppoElo": opponentArray
        ]), let output = try? model.prediction(from: provider),
              let multiArray = output.featureValue(for: "move")?.multiArrayValue else { return nil }

        var result = [Float](repeating: 0, count: multiArray.count)
        for index in 0..<multiArray.count {
            result[index] = multiArray[[NSNumber(value: index)]].floatValue
        }
        return result
    }

    private static func eloCategory(_ elo: Int) -> Int32 {
        if elo < 1100 { return 0 }
        if elo >= 2000 { return 10 }
        return Int32((elo - 1100) / 100 + 1)
    }

    private static func boardTensor(_ position: ChessPosition) -> MLMultiArray? {
        guard let array = try? MLMultiArray(shape: [1, 18, 8, 8], dataType: .float32) else { return nil }
        for channel in 0..<18 {
            for rank in 0..<8 {
                for file in 0..<8 {
                    array[[0, channel, rank, file] as [NSNumber]] = NSNumber(value: 0)
                }
            }
        }

        for (square, piece) in position.pieces {
            let channel = pieceChannel(piece.kind, color: piece.color)
            array[[0, channel, square.rank, square.file] as [NSNumber]] = NSNumber(value: 1)
        }
        if position.turn == .white {
            for rank in 0..<8 {
                for file in 0..<8 { array[[0, 12, rank, file] as [NSNumber]] = NSNumber(value: 1) }
            }
        }
        setCastling("K", color: .white, kingSide: true, in: position, on: array)
        setCastling("Q", color: .white, kingSide: false, in: position, on: array)
        setCastling("k", color: .black, kingSide: true, in: position, on: array)
        setCastling("q", color: .black, kingSide: false, in: position, on: array)
        if let ep = position.enPassant {
            array[[0, 17, ep.rank, ep.file] as [NSNumber]] = NSNumber(value: 1)
        }
        return array
    }

    private static func pieceChannel(_ kind: ChessKind, color: ChessColor) -> Int {
        let base: Int
        switch kind {
        case .pawn: base = 0
        case .knight: base = 1
        case .bishop: base = 2
        case .rook: base = 3
        case .queen: base = 4
        case .king: base = 5
        }
        return color == .white ? base : base + 6
    }

    private static func setCastling(
        _ right: Character,
        color: ChessColor,
        kingSide: Bool,
        in position: ChessPosition,
        on array: MLMultiArray
    ) {
        let homeRank = color == .white ? 0 : 7
        let rookFile = kingSide ? 7 : 0
        guard position.castling.contains(right),
              let king = position.kingSquare(for: color),
              king.file == 4, king.rank == homeRank,
              let rook = position.pieces[ChessSquare(file: rookFile, rank: homeRank)],
              rook.color == color, rook.kind == .rook else { return }
        let channel = 13 + (color == .white ? 0 : 2) + (kingSide ? 0 : 1)
        for rank in 0..<8 {
            for file in 0..<8 { array[[0, channel, rank, file] as [NSNumber]] = NSNumber(value: 1) }
        }
    }

    private static func mirrored(_ position: ChessPosition) -> ChessPosition {
        var result = position
        result.pieces = [:]
        for (square, piece) in position.pieces {
            let target = ChessSquare(file: square.file, rank: 7 - square.rank)
            result.pieces[target] = ChessPiece(color: piece.color.opposite, kind: piece.kind)
        }
        result.turn = position.turn.opposite
        result.castling = Set(position.castling.compactMap { right in
            switch right {
            case "K": return Character("k")
            case "Q": return Character("q")
            case "k": return Character("K")
            case "q": return Character("Q")
            default: return nil
            }
        })
        if let ep = position.enPassant {
            result.enPassant = ChessSquare(file: ep.file, rank: 7 - ep.rank)
        } else {
            result.enPassant = nil
        }
        return result
    }

    private static func mirrorUCI(_ uci: String) -> String {
        guard uci.count >= 4 else { return uci }
        let from = String(uci.prefix(2))
        let to = String(uci.dropFirst(2).prefix(2))
        let promotion = String(uci.dropFirst(4))
        return mirrorSquare(from) + mirrorSquare(to) + promotion
    }

    private static func mirrorSquare(_ text: String) -> String {
        guard let square = ChessSquare.parse(text) else { return text }
        return ChessSquare(file: square.file, rank: 7 - square.rank).notation
    }
}


struct AlgorithmOption: Identifiable, Hashable, Sendable {
    let id: String
    let label: String
    let algorithm: String
    let source: String

    var moves: [CubeMove] {
        AlgorithmParser.parse(algorithm)
    }

    var moveCountHTM: Int {
        moves.filter { $0.base != .x && $0.base != .y && $0.base != .z }.count
    }

    var fingertrickFocus: String {
        moves.map { "\($0.notation): \($0.fingertrick.hand.rawValue) \($0.fingertrick.finger.rawValue), \($0.fingertrick.summary)" }.joined(separator: " · ")
    }

    var chunks: [String] {
        let sequence = moves.map(\.notation)
        guard !sequence.isEmpty else { return [] }
        var result: [String] = []
        var current: [String] = []
        for move in sequence {
            current.append(move)
            if current.count == 3 {
                result.append(current.joined(separator: " "))
                current = []
            }
        }
        if !current.isEmpty { result.append(current.joined(separator: " ")) }
        return result
    }
}

enum AlgorithmAlternativeStore {
    static let rawOptions: [String: [String]] = [
        "ft-sexy-move": ["Curriculum", "R U R' U'"],
        "ft-reverse-sexy": ["Curriculum", "R' F R F'", "U R U' R'", "U2 R U2 R'", "U2 R' F R F' U2 R' F R F'"],
        "ft-u2-double-flick": ["Curriculum", "R U2 R' U2 R U2 R'"],
        "ft-sledgehammer": ["Curriculum", "R' F R F'", "U R U' R'", "U2 R U2 R'", "U2 R' F R F' U2 R' F R F'"],
        "ft-hedgeslammer": ["Curriculum", "F R' F' R", "y U' L' U L", "y' U' R' U R", "r U R' U' M"],
        "ft-d-ring-push": ["Curriculum", "R2 D R' U2 R D' R' U2 R'", "U2 R2 D' R U2 R' D R U2 R", "R U R' U R U2 R2 U' R U' R' U2 R", "U R U R' U' R U' R' U2 R U' R' U2 R U R'"],
        "ft-m-slice-flicks": ["Curriculum", "M2 U M2 U2 M2 U M2", "M2 U' M2 U2 M2 U' M2"],
        "ft-left-mirror": ["Curriculum", "L' U' L U"],
        "alt-keyhole-edge": ["Curriculum", "D' R U' R' D"],
        "alt-keyhole-flipped": ["Curriculum", "D' R' F R F' D"],
        "alt-keyhole-corner": ["Curriculum", "D R U R' D'"],
        "alt-8355-working-corner": ["Curriculum", "R U R' U' U' R U R'"],
        "alt-3trig-hide-pair": ["Curriculum", "y F R U2 R' F'", "R U' R' U2 R U R'", "U2 R U R2 F R F'", "U2 R U R' U R U' R'"],
        "alt-3trig-white-up": ["Curriculum", "R U2 R' U' R U R'", "U' R U' R' U2 R U2 R2 F R F'", "y L F' L' F L' U L U' L' U L"],
        "alt-2gen-no-rotate": ["Curriculum", "R U' R2 F R F'", "R U' R' U R U' R'", "y L' U' L U2 F U' F'"],
        "alt-lbl-comparison": ["Curriculum", "U R U' R' d' L' U L", "U R U' R' F R' F' R", "U R U' R' U' F' U F", "y r U r' U' r' F r F'"],
        "cfop-cross-flip": ["Curriculum", "F R' D' R F2"],
        "cfop-f2l-basic-right": ["Curriculum", "R' F R F'", "U R U' R'", "U2 R U2 R'", "U2 R' F R F' U2 R' F R F'"],
        "cfop-f2l-back-insert": ["Curriculum", "U' R' U R"],
        "cfop-f2l-split-pair": ["Curriculum", "R U2 R U R' U R U2 R2", "R U R' U2 R U' R' U R U R'", "R U' R' U R U2 R' U R U' R'", "R U2 R' U R U' R' U R U R'"],
        "tl-oll-eo-line": ["Curriculum", "F R U R' U' F'", "U2 f U R U' R' f'", "U2 F' L' U' L U F", "F R2 D R' U R D' R2 U' F'"],
        "tl-oll-eo-lshape": ["Curriculum", "f R U R' U' f'", "U' L d R U' R' F'", "U2 F U R U' R' F'", "U2 r U x' R U' R' U x U' r'"],
        "tl-oll-eo-dot": ["Curriculum", "F R U R' U' S R U R' U' f'", "R' U2 r U' r' U2 r U r' U2 R", "F R U R' U' F' f R U R' U' f'", "U r U r' U2 R U2 R' U2 r U' r'"],
        "tl-oll-ocll-sune": ["Curriculum", "R U R' U R U2 R'", "R U' L' U R' U' L", "U' R' U2 R U R' U R", "U2 L U L' U L U2 L'"],
        "tl-oll-ocll-antisune": ["Curriculum", "R U2 R' U' R U' R'"],
        "tl-oll-ocll-h": ["Curriculum", "R U R' U R U' R' U R U2 R'", "R' U' R U' R' U R U' R' U2 R", "U R U2 R' U' R U R' U' R U' R'", "U F R U R' U' R U R' U' R U R' U' F'"],
        "tl-oll-ocll-pi": ["Curriculum", "R U2 R2 U' R2 U' R2 U2 R", "R' U2 R2 U R2 U R2 U2 R'", "f R U R' U' f' F R U R' U' F'"],
        "tl-pll-t": ["Curriculum", "R U R' U' R' F R2 U' R' U' R U R' F'"],
        "tl-pll-y": ["Curriculum", "F R' F R2 U' R' U' R U R' F' R U R' U' F'", "F R U' R' U' R U R' F' R U R' U' R' F R F'"],
        "tl-pll-ua": ["Curriculum", "M2 U M U2 M' U M2", "U' R2 U' S' U2 S U' R2", "U2 M2 U M' U2 M U M2", "R U' R U R U R U' R' U' R2", "U2 R2 U' R' U' R U R U R U' R", "U2 R U R' U R' U' R2 U' R' U R' U R"],
        "tl-pll-ub": ["Curriculum", "R2 U R U R' U' R' U' R' U R'"],
        "tl-pll-h": ["Curriculum", "M2 U M2 U2 M2 U M2", "M2 U' M2 U2 M2 U' M2"],
        "tl-pll-z": ["Curriculum", "M' U M2 U M2 U M' U2 M2"],
        "f2l-01": ["Curriculum", "R' F R F'", "U R U' R'", "U2 R U2 R'", "U2 R' F R F' U2 R' F R F'"],
        "f2l-02": ["Curriculum", "F R' F' R", "y U' L' U L", "y' U' R' U R", "r U R' U' M"],
        "f2l-03": ["Curriculum", "F' U' F", "y L' U' L", "y' R' U' R", "U M R U' R' U M'"],
        "f2l-04": ["Curriculum", "R U R'", "U2 L R U' R' U L'", "R U' R2 F R F' R U2 R'", "R' D' r U r' D R2 U R'"],
        "f2l-05": ["Curriculum", "F2 L' U' L U F2", "U' R U R' U' R U2 R'", "U' R U R' U2 R U' R'", "U' R U R' U R' F R F'"],
        "f2l-06": ["Curriculum", "d R' U' R U R' U2 R", "d R' U' R U2 R' U R", "U' r U' R' U R U r'", "y U L' U' L U2 L' U L"],
        "f2l-07": ["Curriculum", "M' U' M U2 r U' r'", "U' R U2 R' U' R U2 R'", "U' R U2 R' U2 R U' R'", "U' R U2 R' U R' F R F'"],
        "f2l-08": ["Curriculum", "r' U2 R2 U R2 U r", "d R' U2 R U R' U2 R", "d R' U2 R U2 R' U R", "y U L' U2 L U2 L' U L"],
        "f2l-09": ["Curriculum", "U' R U' R' d R' U' R", "U' R U' R' U F' U' F", "y' U R' U' R U' R' U' R", "F R U R' U' F' R U' R'"],
        "f2l-10": ["Curriculum", "d R' U R d' R U R'", "U y' R' U R U' y R U R'", "U' R U R' U R U R'", "U2 R U' R' U' R U R'"],
        "f2l-11": ["Curriculum", "y' R U2 R2 U' R2 U' R'", "U' R U2 R' d R' U' R", "U' R U2 R' U F' U' F", "R U' R' U R U' R2 F R F' R U' R'"],
        "f2l-12": ["Curriculum", "R' U2 R2 U R2 U R", "U F' U2 F U' R U R'", "R U' R' U R U' R' U2 R U' R'", "U R U' R' U' R U R' U' R U R'"],
        "f2l-13": ["Curriculum", "d R' U R U' R' U' R", "y' U R' U R U' R' U' R", "M' U' R U R' U' R U2 r'", "U R U' R' U R U' R' U' F' U F"],
        "f2l-14": ["Curriculum", "U' R U' R' U R U R'", "R U' R' U R U2 R' U2 R U' R'", "y L' U2 L U2 F U2 F' U F U' F'"],
        "f2l-15": ["Curriculum", "R U R' U2 R U' R' U R U' R'", "R U2 R' U R U R' U R U' R'", "R' D' R U' R' D R U R U' R'"],
        "f2l-16": ["Curriculum", "R U' R' U2 F' U' F", "R U' R' U2 y L' U' L", "R U' R' U d R' U' R", "R2 B' R' B R' U2 R U' R'", "U F R U R' U' F' U R U' R'"],
        "f2l-17": ["Curriculum", "R U2 R' U' R U R'", "U' R U' R' U2 R U2 R2 F R F'", "y L F' L' F L' U L U' L' U L"],
        "f2l-18": ["Curriculum", "y L' U2 L U L' U' L", "y' R' U2 R U R' U' R", "R' F R F' R U' R' U R U' R'", "R U R' U' R U R' U' F R' F' R"],
        "f2l-19": ["Curriculum", "U R U2 R2 F R F'", "y U F U2 F2 L F L'", "U R U2 R' U R U' R'", "R U' R' U R U' R' U R U R'"],
        "f2l-20": ["Curriculum", "y U' L' U2 L U' L' U L", "y' U' R' U2 R U' R' U R", "y L' U L U' L' U L U' L' U' L", "y' R' U R U' R' U R U' R' U' R"],
        "f2l-21": ["Curriculum", "y F R U2 R' F'", "R U' R' U2 R U R'", "U2 R U R2 F R F'", "U2 R U R' U R U' R'"],
        "f2l-22": ["Curriculum", "F' L' U2 L F", "r U' r' U2 r U r'", "y L' U L U2 L' U' L", "y' R' U R U2 R' U' R"],
        "f2l-23": ["Curriculum", "U2 R2 U2 R' U' R U' R2", "R U R' U2 R U R' U' R U R'", "U R U' R' U' R U' R2 F R F'", "U R U' R' U' R U' R' U R U' R'"],
        "f2l-24": ["Curriculum", "U F' r' F r F R U R'", "R U' R2 F' U' F U R2 U' R'", "R U R' d R' U R U' R' U R"],
        "f2l-25": ["Curriculum", "R' F' R U R U' R' F", "U' R' F R F' R U R'", "y U' L' U L y' U R U' R'", "R' U' R' U' R' U R U R"],
        "f2l-26": ["Curriculum", "U R U' R' d' L' U L", "U R U' R' F R' F' R", "U R U' R' U' F' U F", "y r U r' U' r' F r F'", "y' R U R U R U' R' U' R'"],
        "f2l-27": ["Curriculum", "R U' R2 F R F'", "R U' R' U R U' R'", "y L' U' L U2 F U' F'"],
        "f2l-28": ["Curriculum", "R U R' U2 F' U F", "y L' U L U' L' U L", "y' R' U R U' R' U R", "R U R' U' F R' F' R"],
        "f2l-29": ["Curriculum", "y L' U' L U L' U' L", "y' R' U' R U R' U' R", "R' F R F' R' F R F'", "M' U R U' r' U R U' R'"],
        "f2l-30": ["Curriculum", "R U R' U' R U R'", "F R' F' R F R' F' R", "y U' L' U' L U2 F U2 F' U F U' F'"],
        "f2l-31": ["Curriculum", "R U' R' y L' U2 L", "l F' R U' R' U l'", "R U' R' d R' U R", "U' R' F R F' R U' R'", "U' R' F R F' U' R' F R F'"],
        "f2l-32": ["Curriculum", "R2 U R2 U R2 U2 R2", "R U R' U' 2 R U R'", "R U R' U' R U R' U' R U R'", "y L' U' L U L' U' L U L' U' L", "U R U' R' U R U' R' U R U' R'"],
        "f2l-33": ["Curriculum", "y R' D R U' R' D' R", "U' R U' R' U' R U2 R'", "U' R U' R' U2 R U' R'", "U' R U' R' U R' F R F'"],
        "f2l-34": ["Curriculum", "U F' U F U2 F' U F", "U R U R' U2 R U R'", "U' R U2 R' U R U R'", "y U L' U L U2 L' U L", "y' U R' U R U2 R' U R"],
        "f2l-35": ["Curriculum", "U' l U' R U l' U R'", "U' R U R' U F' U' F", "U2 R U R' F R' F' R", "U M' U R U' r' R U' R'"],
        "f2l-36": ["Curriculum", "U F' U' F U' R U R'", "y U L' U' L y' U' R U R'", "U2 R' F R F' U2 R U R'", "R2 u R U R' U' u' R' U R'"],
        "f2l-37": ["Curriculum", "R2 U2 F R2 F' U2 R' U R'", "R U R' U2 R U2 R' U F' U' F", "R U' R' d R' U2 R U2 R' U R", "R' F R F' R U' R' U R U' R' U2 R U' R'"],
        "f2l-38": ["Curriculum", "R2 U2 F R2 F' U2 R' U R'", "R U R' U2 R U2 R' U F' U' F", "R U' R' d R' U2 R U2 R' U R", "R' F R F' R U' R' U R U' R' U2 R U' R'"],
        "f2l-39": ["Curriculum", "R2 U2 R' U' R U' R' U2 R'", "F R' F' R2 U2 R' U' R U R'", "R U R' U' R U2 R' U' R U R'", "R U' R' U' R U R' U2 R U' R'"],
        "f2l-40": ["Curriculum", "R U2 R U R' U R U2 R2", "R U R' U2 R U' R' U R U R'", "R U' R' U R U2 R' U R U' R'", "R U2 R' U R U' R' U R U R'"],
        "f2l-41": ["Curriculum", "F' L' U2 L F R U R'", "R F U R U' R' F' U' R'", "r U' r' U2 r U r' R U R'", "R U' R' F R U R' U' F' R U' R'"],
        "f2l-41b": ["Curriculum", "R U' R' r U' r' U2 r U r'"],
        "oll-01": ["Curriculum", "R U B' R B R2 U' R' F R F'", "R U2 R2 F R F' U2 R' F R F'", "U R U' R2 D' r U' r' D R2 U R'", "r U R' U R' r2 U' R' U R' r2 U2 r'"],
        "oll-02": ["Curriculum", "F R U R' U' S R U R' U' f'", "R' U2 r U' r' U2 r U r' U2 R", "F R U R' U' F' f R U R' U' f'", "U r U r' U2 R U2 R' U2 r U' r'"],
        "oll-03": ["Curriculum", "r' R2 U R' U r U2 r' U M'", "r' R U R' F2 R U L' U L M'", "U f R U R' U' f' U' F R U R' U' F'", "U F U R U' R' F' U F R U R' U' F'", "U' f R U R' U' f' U' F R U R' U' F'"],
        "oll-04": ["Curriculum", "M U' r U2 r' U' R U' R2 r", "f R U R' U' f' U F R U R' U' F'", "U' f R U R' d' l' F R U R' U' F'", "U F U R U' R' F' U' F R U R' U' F'", "U' f R U R' U' f' U F R U R' U' F'"],
        "oll-05": ["Curriculum", "r' U2 R U R' U r", "U2 l' U2 L U L' U l", "U2 R' F2 r U r' F R", "F R U R' U' F' U' F R U R' U' F'"],
        "oll-06": ["Curriculum", "r U2 R' U' R U' r'", "U' x' D R2 U' R' U R' D' x", "U2 l U2 L' U' L U' l'", "U2 r U2 R' U' R U' r'", "U2 R U R2 F R F2 U F"],
        "oll-07": ["Curriculum", "r U R' U R U2 r'", "F R' F' R U2 R U2 R'", "L' U2 L U2 L F' L' F", "U2 l U L' U L U2 l'"],
        "oll-08": ["Curriculum", "l' U' L U' L' U2 l", "F' L F L' U2 L' U2 L", "R U2 R' U2 R' F R F'", "U2 r' U' R U' R' U2 r"],
        "oll-09": ["Curriculum", "r' R2 U2 R' U' R U' R' U' M'", "U R U R' U' R' F R2 U R' U' F'", "U' L' U' L U' L F' L' F L' U2 L", "U' R U R' U' R' F R2 U R' U' F'", "U2 R' U' R U' R' U R' F R F' U R"],
        "oll-10": ["Curriculum", "F U F' R' F R U' R' F' R", "R U R' y R' F R U' R' F' R", "R U R' y' r' U r U' r' U' r", "R U R' U R' F R F' R U2 R'", "U2 L' U' L U L F' L2 U' L U F"],
        "oll-11": ["Curriculum", "M R U R' U R U2 R' U M'", "r' R2 U R' U R U2 R' U M'", "U' r' R2 U R' U R U2 R' U M'", "U2 r U R' U R' F R F' R U2 r'", "U F' L' U' L U F U F R U R' U' F'"],
        "oll-12": ["Curriculum", "U' M' R' U' R U' R' U2 R U' M", "U M U2 R' U' R U' R' U2 R U M'", "U' r R2 U' R U' R' U2 R U' R r'", "U' r R2 U' R U' R' U2 R U' r' R", "F R U R' U' F' U F R U R' U' F'"],
        "oll-13": ["Curriculum", "F U R U2 R' U' R U R' F'", "r U' r' U' r U r' F' U F", "r U' r' U' r U r' y' R' U R", "F U R U' R2 F' R U R U' R'"],
        "oll-14": ["Curriculum", "l' U l U l' U' l y' R U' R'", "R' F R U R' F' R F U' F'", "R' F R U R' F' R y' R U' R'", "r' U r U r' U' r y R U' R'"],
        "oll-15": ["Curriculum", "r' U' M' U' R U r' U r", "r' U' r R' U' R U r' U r", "U2 l' U' l L' U' L U l' U l", "U2 R' F' R L' U' L U R' F R"],
        "oll-16": ["Curriculum", "r U M U R' U' r U' r'", "r U r' R U R' U' r U' r'", "U2 l U l' L U L' U' l U' l'", "U2 r U r' R U R' U' r U' r'", "U2 R' F R U R' U' F' R U' R' U2 R"],
        "oll-17": ["Curriculum", "R' F R U' M' U2 r' U' F' U R", "U2 F R' F' R2 r' U R U' R' U' M'", "R U R' U R' F R F' U2 R' F R F'", "f R U R' U' f' U' R U R' U' R' F R F'"],
        "oll-18": ["Curriculum", "R U2 R2 F R F' U2 M' U R U' r'", "U2 F R U R' d R' U2 R' F R F'", "U2 F R U R' U y' R' U2 R' F R F'", "r U R' U R U2 r2 U' R U' R' U2 r", "U R U2 R2 F R F' U2 M' U R U' r'"],
        "oll-19": ["Curriculum", "M U R U R' U' M' R' F R F'", "R' U2 F R U R' U' F2 U2 F R", "r' R U R U R' U' r R2 F R F'", "r' U2 R U R' U r2 U2 R' U' R U' r'"],
        "oll-20": ["Curriculum", "M U R U R' U' M2 U R U' r'", "M' U2 M U2 M' U M U2 M' U2 M", "r U R' U' M2 U R U' R' U' M'", "r' R U R U R' U' r R' M' U R U' r'", "M' U M' U M' U M' U' M' U M' U M' U M'"],
        "oll-21": ["Curriculum", "R U R' U R U' R' U R U2 R'", "R' U' R U' R' U R U' R' U2 R", "U R U2 R' U' R U R' U' R U' R'", "U F R U R' U' R U R' U' R U R' U' F'"],
        "oll-22": ["Curriculum", "R U2 R2 U' R2 U' R2 U2 R", "R' U2 R2 U R2 U R2 U2 R'", "f R U R' U' f' F R U R' U' F'"],
        "oll-23": ["Curriculum", "R2 D' R U2 R' D R U2 R", "U2 L2 D' L U2 L' D L U2 L", "L U' R U' L' U R' U2 L U' L'", "U2 x R' U R D' R' U2 R D R' U R x'"],
        "oll-24": ["Curriculum", "L F R' F' L' F R F'", "r U R' U' r' F R F'", "U' x' R U R' D R U' R' D' x", "U2 l' U' L U R U' r' F"],
        "oll-25": ["Curriculum", "U2 F R' F' r U R U' r'"],
        "oll-26": ["Curriculum", "L' U' L U' L' U2 L", "R' U' R U' R' U2 R", "U R U2 R' U' R U' R'", "U2 L' U R U' L U R'", "U2 L' U' L U' L' U2 L"],
        "oll-27": ["Curriculum", "R U R' U R U2 R'", "R U' L' U R' U' L", "U' R' U2 R U R' U R", "U2 L U L' U L U2 L'"],
        "oll-28": ["Curriculum", "M U M' U2 M U M'", "U' M' U' M U2 M' U' M", "U2 M' U M U2 M' U M", "r U R' U' M U R U' R'", "r U R' U' r' R U R U' R'"],
        "oll-29": ["Curriculum", "M U R U R' U' R' F R F' M'", "r2 D' r U r' D r2 U' r' U' r", "U2 R' F R F' R U2 R' U' F' U' F", "U R U R' U' R U' R' F' U' F R U R'"],
        "oll-30": ["Curriculum", "M U' L' U' L U L F' L' F M'", "R2 U R' B' R U' R2 U R B R'", "U2 F R' F R2 U' R' U' R U R' F2", "U2 F U R U2 R' U' R U2 R' U' F'", "U' r' D' r U' r' D r2 U' r' U r U r'"],
        "oll-31": ["Curriculum", "R' U' F U R U' R' F' R", "U S R U R' U' f' U' F", "U2 R' U' F U R U' R' F' R", "U2 S' L' U' L U L F' L' f", "U' F R' F' R U R U R' U' R U' R'"],
        "oll-32": ["Curriculum", "R d L' d' R' U l U l'", "R U B' U' R' U R B R'", "S R U R' U' R' F R f'", "U2 L U F' U' L' U L F L'"],
        "oll-33": ["Curriculum", "R U R' U' R' F R F'", "F R U' R' U R U R' F'", "U2 L' U' L U L F' L' F", "U' r' U' r' D' r U r' D r2"],
        "oll-34": ["Curriculum", "R U R2 U' R' F R U R U' F'", "U2 R U R' U' B' R' F R F' B", "U2 R U R' U' x D' R' U R U' D x'", "F R U R' U' R' F' r U R U' r'", "U2 R U R2 U' R' F R U R U' F'"],
        "oll-35": ["Curriculum", "R U2 R2 F R F' R U2 R'", "U' R' U2 R l U' R' U l' U2 R", "f R U R' U' f' R U R' U R U2 R'", "U' R U2 R' U' R U' R' U2 F R U R' U' F'"],
        "oll-36": ["Curriculum", "R' U' R U' R' U R U l U' R' U x", "R' U' R U' R' U R U R y R' F' R", "U2 L' U' L U' L' U L U L F' L' F", "U2 R U R' F' R U R' U' R' F R U' R' F R F'"],
        "oll-37": ["Curriculum", "F R' F' R U R U' R'", "R' F R F' U' F' U F", "F R U' R' U' R U R' F'", "U F R' F' R U R U' R'", "U' R U2 R' F R' F' R2 U2 R'"],
        "oll-38": ["Curriculum", "R' U2 r' D' r U2 r' D R r", "R U R' U R U' R' U' R' F R F'", "U2 R U R' U R U' R' U' R' F R F'", "U2 R U R' U R U2 R' U F R U R' U' F'", "L' U' L F L' U' L U L F' L' U L F' L' F"],
        "oll-39": ["Curriculum", "L F' L' U' L U F U' L'", "U L F' L' U' L U F U' L'", "U' R B' R' U' R U B U' R'", "U' R U R' F' U' F U R U2 R'", "F R U R' U' R U R' U' R U' R' U' R U R' F'"],
        "oll-40": ["Curriculum", "R' F R U R' U' F' U R", "R r D r' U r D' r' U' R'", "U R' F R U R' U' F' U R", "U' f R' F' R U R U' R' S'", "U' F R U R' U' F' R U R' U R U2 R'"],
        "oll-41": ["Curriculum", "R U' R' U2 R U y R U' R' U' F'", "f R U R' U' f' U' R U R' U R U2 R'", "U2 R U R' U R U2 R' F R U R' U' F'", "U' L F' L' F L F' L' F L' U' L U L' U' L"],
        "oll-42": ["Curriculum", "M U F R U R' U' F' M'", "L' U L U2 L' U' y' L' U L U F", "R' U' R U' R' U2 R F R U R' U' F'", "U R' F R F' R' F R F' R U R' U' R U R'"],
        "oll-43": ["Curriculum", "B' U' R' U R B", "f' L' U' L U f", "U R' U' F' U F R", "U2 F' U' L' U L F"],
        "oll-44": ["Curriculum", "f R U R' U' f'", "U' L d R U' R' F'", "U2 F U R U' R' F'", "U2 r U x' R U' R' U x U' r'"],
        "oll-45": ["Curriculum", "F R U R' U' F'", "U2 f U R U' R' f'", "U2 F' L' U' L U F", "F R2 D R' U R D' R2 U' F'"],
        "oll-46": ["Curriculum", "R' U' R' F R F' U R", "U2 r' F' L' U L U' F r", "U F R U R' y' R' U R U2 R'", "U' F R U R2 U' R F' U' R' U2 R"],
        "oll-47": ["Curriculum", "F' L' U' L U L' U' L U F", "U2 B' R' U' R U R' U' R U B", "R' U' l' U R U' R' U R U' x' U R", "R' U' R' F R F' R' F R F' U R"],
        "oll-48": ["Curriculum", "F R U R' U' R U R' U' F'", "U2 f U R U' R' U R U' R' f'", "R U2 R' U' R U R' U2 R' F R F'"],
        "oll-49": ["Curriculum", "l U' l2 U l2 U l2 U' l", "R B' R2 F R2 B R2 F' R", "U2 r U' r2 U r2 U r2 U' r", "U2 R' F R' F' R2 U2 B' R B R'"],
        "oll-50": ["Curriculum", "r' U r2 U' r2 U' r2 U r'", "U2 l' U l2 U' l2 U' l2 U l'", "U2 R' F R2 B' R2 F' R2 B R'", "U' R U2 R' U' R U' R' F R U R' U' F'"],
        "oll-51": ["Curriculum", "f R U R' U' R U R' U' f'", "F U R U' R' U R U' R' F'", "U2 F U R U' R' U R U' R' F'", "U2 f' L' U' L U L' U' L U f", "U' R' U' R' F R F' R U' R' U2 R"],
        "oll-52": ["Curriculum", "R U R' U R d' R U' R' F'", "R U R' U R U' B U' B' R'", "R U R' U R U' y R U' R' F'", "R' U' R U' R' d R' U R B", "R' U' R U' R' U F' U F R"],
        "oll-53": ["Curriculum", "l' U' L U' L' U L U' L' U2 l", "r' U' R U' R' U R U' R' U2 r", "U r' U2 R U R' U' R U R' U r", "U' l' U2 L U L' U' L U L' U l", "U2 l' U' L U' L' U L U' L' U2 l"],
        "oll-54": ["Curriculum", "r U R' U R U' R' U R U2 r'", "U' r U2 R' U' R U R' U' R U' r'", "F' L' U' L U L' U L U' L' U' L F", "U' r U r' R U R' U' R U R' U' r U' r'"],
        "oll-55": ["Curriculum", "r U2 R2 F R F' U2 r' F R F'", "R U2 R2 U' R U' R' U2 F R F'", "U r U2 R' U' R2 r' U R' U' r U' r'", "U R' F R U R U' R2 F' R2 U' R' U R U R'"],
        "oll-56": ["Curriculum", "F R U R' U' R F' r U R' U' r'", "r U r' U R U' R' U R U' R' r U' r'", "r' U' r U' R' U R U' R' U R r' U r", "U f R U R' U' f' F R U R' U' R U R' U' F'"],
        "oll-57": ["Curriculum", "R U R' U' M' U R U' r'", "R U R' U' r R' U R U' r'", "M' U M' U M' U2 M U M U M", "M' U M' U M' U M' U2 M' U M' U M' U M'"],
        "pll-h": ["Curriculum", "M2 U M2 U2 M2 U M2", "M2 U' M2 U2 M2 U' M2"],
        "pll-ua": ["Curriculum", "R U R' U R' U' R2 U' R' U R' U R"],
        "pll-ub": ["Curriculum", "M2 U' M' U2 M U' M2", "U2 M2 U' M U2 M' U' M2", "R' U R' U' R' U' R' U R U R2"],
        "pll-z": ["Curriculum", "M' U' M2 U' M2 U' M' U2 M2", "M2 U M2 U M' U2 M2 U2 M'", "U M' U M2 U M2 U M' U2 M2", "U M2 U' M2 U' M' U2 M2 U2 M'"],
        "pll-aa": ["Curriculum", "x' R2 D2 R' U' R D2 R' U R' x"],
        "pll-ab": ["Curriculum", "x' R U' R D2 R' U R D2 R2 x"],
        "pll-e": ["Curriculum", "x' R U' R' D R U R' D' R U R' D R U' R' D' x", "R' D' R U' R' D R U R' D' R U2 R' D R U' R' D' R U R' D R"],
        "pll-f": ["Curriculum", "U R' U2 R' d' R' F' R2 U' R' U R' F R U' F", "y L R2 U R U R2 U' R' U' R2 U' R U2 L' U R'", "R' U' F' R U R' U' R' F R2 U' R' U' R U R' U R"],
        "pll-ga": ["Curriculum", "R U2 R' U' F' R U R2 U' R' F R U R2 U2 R'"],
        "pll-gb": ["Curriculum", "R' U' R y R2 u R' U R U' R u' R2", "U F' U' F R2 u R' U R U' R u' R2", "R' U' R U D' R2 U R' U R U' R U' R2 D"],
        "pll-gc": ["Curriculum", "L' U' L U L U' F' L' U' L' U L F U' L U2 L'"],
        "pll-gd": ["Curriculum", "R U2 R' U B' R' U' R U R B U R' U' R' U R"],
        "pll-ja": ["Curriculum", "U R U R' U' R' F R2 U' R' U2 R U R' F' R U R' U' R' F R F'"],
        "pll-jb": ["Curriculum", "R U R' F' R U R' U' R' F R2 U' R' U'"],
        "pll-na": ["Curriculum", "z D R' U R2 D' R U' D R' U R2 D' R U' z'", "z U R' D R2 U' R D' U R' D R2 U' R D' z'", "R U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R'"],
        "pll-nb": ["Curriculum", "B R' U' R U R B' R2 B' U R U R' U' B R"],
        "pll-ra": ["Curriculum", "R U2 R' U2 R B' R' U' R U R B R2 U"],
        "pll-rb": ["Curriculum", "R' U2 R U2 R' F R U R' U' R' F' R2", "R' U2 R' D' R U' R' D R U R U' R' U' R"],
        "pll-t": ["Curriculum", "R U R' U' R' F R2 U' R' U' R U R' F'"],
        "pll-v": ["Curriculum", "R' U R' d' R' F' R2 U' R' U R' F R F", "R' U R' U' B' R' B2 U' B' U B' R B R", "U2 L' U L' U' y' R' F' R2 U' R' U R' F R F", "z D' R2 D R2 U R' D' R U' R U R' D R U' z'", "R' U R' U' R D' R' D R' U D' R2 U' R2 D R2", "R' U R U' x' U R U2 R' U' R U' R' U2 R U R' U' x"],
        "pll-y": ["Curriculum", "F R' F R2 U' R' U' R U R' F' R U R' U' F'", "R' U' R U' L R U2 R' U' R U2 L' U R2 U R", "F R U' R' U' R U R' F' R U R' U' R' F R F'"],
        "zb-why": ["Curriculum", "R U R' U R U2 R'", "R U' L' U R' U' L", "U' R' U2 R U R' U R", "U2 L U L' U L U2 L'"],
        "zb-eo-check": ["Curriculum", "F R U R' U' F'", "U2 f U R U' R' f'", "U2 F' L' U' L U F", "F R2 D R' U R D' R2 U' F'"],
        "zb-auf-rotation": ["Curriculum", "y R U R' U' y'"],
        "zb-recognition-order": ["Curriculum", "R U2 R' U' R U R' U' R U' R'"],
        "zb-subset-ladder": ["Curriculum", "R U R' U R U2 R'", "R U' L' U R' U' L", "U' R' U2 R U R' U R", "U2 L U L' U L U2 L'"],
        "zb-drill-path": ["Curriculum", "R U R' U R U2 R'", "R U' L' U R' U' L", "U' R' U2 R U R' U R", "U2 L U L' U L U2 L'"],
        "zbls-01": ["Curriculum", "y R' F' R U2 L R' F' L' R y'"],
        "zbls-02": ["Curriculum", "L F L' U2 R' L F R L'"],
        "zbls-03": ["Curriculum", "F D B' R' B D' F2 U' F"],
        "zbls-04": ["Curriculum", "R' D' L F L' D R2 U R'"],
        "zbls-07": ["Curriculum", "L R' F' L' R U2 L F' L'"],
        "zbls-42": ["Curriculum", "R U' R' F' L' U2 L F", "R U F R U R' U' F' R'", "R U' M' U' r' U2 r U r'", "R U R' U' R U' R' U2 y' R' U' R"],
        "zbll-t-01": ["Curriculum", "R' U R U2 R' U2 R' U' R U' R' U2 R U2 R y"],
        "zbll-t-02": ["Curriculum", "R' U R U2 R' U' R U2 R' U' R U' R' U R y"],
        "zbll-u-01": ["Curriculum", "y' R' U2 R' U2 R U R' U R U2 R U2 R' U' R"],
        "zbll-u-02": ["Curriculum", "R U2 R' U2 R2 U R' U R' U' R U R U2 R2"],
        "zbll-l-01": ["Curriculum", "R U2 R' U2 R' U' R U R U' R' U2 R' U2 R y'"],
        "zbll-l-02": ["Curriculum", "R2 U R' U R' U2 R' U' R' U R2 U R U' R2 y"],
        "zbll-h-01": ["Curriculum", "y R U2 R' U' R U' R' U' R' U' R U' R' U2 R"],
        "zbll-h-02": ["Curriculum", "R U R' U R U' R' U R U2 R'", "R' U' R U' R' U R U' R' U2 R", "U R U2 R' U' R U R' U' R U' R'", "U F R U R' U' R U R' U' R U R' U' F'"],
        "zbll-pi-01": ["Curriculum", "R' U' R U R U2 R' U' R U' R2 U2 R y2"],
        "zbll-pi-02": ["Curriculum", "R' U2 R2 U R2 U R2 U2 R' y2"],
        "zbll-su-03": ["Curriculum", "y R U R' U R U2 R' y"],
        "zbll-as-03": ["Curriculum", "L U2 L' U' L U' L' y2"],
        "coll-01": ["Alg Trainer COLL", "R U2 R' U' R U' R2 U2 R U R' U R", "R U2 R' U' R U' R' U R U R' U R U2 R'", "U' R U R' U R U2 R' L' U' L U' L' U2 L", "U' R U R' U R U2 R' U' R U2 R' U' R U' R'"],
        "coll-02": ["Alg Trainer COLL", "R' U R U2 R' L' U R U' L", "U2 R U' R' U2 L R U' R' U L'", "R' U2 R U R2 F R U R U' R' F' R", "U2 R' F R U R' U' R' F' R2 U' R' U2 R"],
        "coll-03": ["Alg Trainer COLL", "U l' U' L U R U' r' F", "U' F R F' r U R' U' r'", "U2 x' R U R' D R U' R' D' x", "U2 R' U' R' D' R U R' D R2"],
        "coll-04": ["Alg Trainer COLL", "F U' L' U R2 U' L U R2 F'", "U' x' R U2 R D2 R' U2 R D2 R2 x", "U R U2 R' F2 R U2 R' U2 R' F2 R", "U2 F R U R' U' R U' R' U' R U R' F'"],
        "coll-05": ["Alg Trainer COLL", "R U R D R' U' R D' R2", "U' r U R' U' r' F R F'", "U' R U R' U' L' U R U' M'", "U' R U R' U' L' U R U' R' L"],
        "coll-06": ["Alg Trainer COLL", "R U' R2 D' r U2 r' D R2 U R'", "R' U R2 D r' U2 r D' R2 U' R", "R' U' R U R2 D' R U2 R' D R2 U' R' U R", "U2 R' U' R U' R' U R U R' F' R U R' U' R' F R2"],
        "coll-07": ["Alg Trainer COLL", "R' U' R U' R' U2 R2 U R' U R U2 R'", "U' R U R' U R U2 R2 U' R U' R' U2 R", "U2 R U R' U R U2 R2 U' R U' R' U2 R", "U' R U R' U' R U' R' U2 R U' R' U2 R U R'"],
        "coll-08": ["Alg Trainer COLL", "U' R' U' R F R2 D' R U R' D R2 U' F'", "R U' R2 U' R2 U R' F' R U R2 U' R' F R2", "R2 F' R U R2 U' R' F R U' R2 U R2 U R'", "R' F R U' R' U' R U R' F' R U R' U' R' F R F' R"],
        "coll-09": ["Alg Trainer COLL", "U2 R2 D R' U2 R D' R' U2 R'", "R' U L' U R U' L U2 R' U R", "x' R U' R' D R U2 R' D' R U' R' x", "U R2 D R' U R D' R2 U R U2 R'"],
        "coll-10": ["Alg Trainer COLL", "x' R2 D2 R' U2 R D2 R' U2 R'", "U F R2 U' L' U R2 U' L U F'", "U2 R' F2 R U2 R U2 R' F2 R U2 R'", "F R U' R' U R U R' U R U' R' F'"],
        "coll-11": ["Alg Trainer COLL", "R2 D' R U2 R' D R U2 R", "U2 L2 D' L U2 L' D L U2 L", "L U' R U' L' U R' U2 L U' L'", "U2 x R' U R D' R' U2 R D R' U R x'"],
        "coll-12": ["Alg Trainer COLL", "R' U2 R F U' R' U' R U F'", "R' D R2 U' R' U' R U2 R2 D' R", "R U' R' U' R U R D R' U R D' R2", "R2 D' R U R' D R U R U' R' U' R"],
        "coll-13": ["Alg Trainer COLL", "R' U' R U' R' U2 R U' R U R' U R U2 R'", "U' R U R' U R U' R' U R U' R' U R U2 R'", "U' R U2 R' U' R U R' U' R U R' U' R U' R'", "U2 R' U' R U' R' U R U' R' U R U' R' U2 R"],
        "coll-14": ["Alg Trainer COLL", "R' U2 R' D' R U2 R' D R2", "U2 L' U2 L' D' L U2 L' D L2", "R U R' U2 L U' R U L' U R'", "U' R' U2 R U R2 D' R U R' D R2"],
        "coll-15": ["Alg Trainer COLL", "U R U2 R D R' U2 R D' R2", "F R F' r U R2 U' r' F R F'", "R' D' r U2 r' D R U2 R U R'", "R' F' R U R' U' R' F R2 U' R' U2 R"],
        "coll-16": ["Alg Trainer COLL", "x' R U' R' D R U R' D' x", "U F l' U' L U l F' L'", "U F R' F' r U R U' r'", "U2 R2 D R' U R D' R' U' R'"],
        "coll-17": ["Alg Trainer COLL", "U x R' U R D' R' U' R D x'", "U2 F' r U R' U' r' F R", "U2 r U R U' r' F R' F'", "U' F R U' R' U' R U2 R' U' F'"],
        "coll-18": ["Alg Trainer COLL", "U r U2 R2 F R F' R U2 r'", "U' L' U2 R U' R' U2 L R U' R'", "F R U R' U' R U' R' U2 R U2 R' U' F'", "U' R' U' R U R' F' R U R' U' R' F R2"],
        "coll-19": ["Alg Trainer COLL", "R U R' U R U' R' U R U2 R'", "R' U' R U' R' U R U' R' U2 R", "U' R U2 R' U' R U R' U' R U' R'", "U' R U2 R' U' R U' R' U' R' U' R U' R' U2 R"],
        "coll-20": ["Alg Trainer COLL", "f R2 S' U' R2 U' R2 U R2 F'", "L' U R U' L U' R' U2 r' F R F' M'", "F R U' R' U R U2 R' U' R U R' U' F'", "R L' U' L U' L' U L U2 R' U L' U2 L"],
        "coll-21": ["Alg Trainer COLL", "R U R' U R U L' U R' U' L", "R U R' U R U r' F R' F' r", "R' U' R U' R' U' L U' R U L'", "R' F' R U2 R U2 R' F U' R U' R'"],
        "coll-22": ["Alg Trainer COLL", "U R U R' U y' R' U R U' R2 F R F' R", "U F R U R' U' R U R' U' R U R' U' F'", "U F U R U' R' U R U' R' U R U' R' F'", "U R' U' R' F R F' R' F R F' R' F R F' U R"],
        "coll-23": ["Alg Trainer COLL", "R U2 R2 U' R2 U' R2 U2 R", "R' U2 R2 U R2 U R2 U2 R'", "f R U R' U' S' R U R' U' F'", "f R U R' U' f' F R U R' U' F'"],
        "coll-24": ["Alg Trainer COLL", "R' F2 R U2 R U2 R' F2 U' R U' R'", "R' U2 R U R' U' R U2 L U' R' U R L'", "U L' U R U' L U R2 U' R U' R' U2 R", "U F U R U' R' U R U' R2 F' R U R U' R'"],
        "coll-25": ["Alg Trainer COLL", "U F R2 U' R2 U R2 U S R2 f'", "R U2 R' U L' U2 R U R' U' R U' R' L", "R' U' F' R U R' U' R' F R2 U2 R' U2 R", "U F U R U' R' U R U2 R' U' R U R' F'"],
        "coll-26": ["Alg Trainer COLL", "R U2 R' U' R U R' U2 r' F R F' M'", "U' R' U2 R U R' U R2 U' L' U R' U' L", "R U R' U R U2 R' U' R U' L' U R' U' L", "R U R' U' R' F R2 U R' U' R U R' U' F'"],
        "coll-27": ["Alg Trainer COLL", "R U' L' U R' U L U L' U L", "U2 L' U R U' L U' R' U' R U' R'", "r U' r' U' r U r' U' x' R2 U' R' U R' x", "U' R U R' U F' R U2 R' U2 R' F R"],
        "coll-28": ["Alg Trainer COLL", "F R2 U' R U' R U' R' U2 R' U R2 F'", "R U D' R U R' D R2 U' R' U' R2 U2 R", "R2 D' R U R' D R U R U' R' U R U R' U R", "U R U2 R' U' F' R U2 R' U' R U' R' F R U' R'"],
        "coll-29": ["Alg Trainer COLL", "R U R' U R U2 R'", "U L' U2 L U L' U L", "U' R' U2 R U R' U R", "U2 L U L' U L U2 L'"],
        "coll-30": ["Alg Trainer COLL", "L' U2 L U2 l F' L' F M'", "L' U2 L U2 R U' L' U M' x'", "L' U2 L U2 R U' L' U L R'", "U2 R U R' U R2 D R' U2 R D' R2"],
        "coll-31": ["Alg Trainer COLL", "M F R' F' r U2 R U2 R'", "L' R U R' U' L U2 R U2 R'", "F R' U' R2 U' R2 U2 R2 U' R' F'", "U2 R2 D' R U2 R' D R2 U R' U R"],
        "coll-32": ["Alg Trainer COLL", "U' F R' U2 R F' R' F U2 F' R", "U' R U R' U R U' R D R' U' R D' R2", "U2 R2 D' R U' R' D R U' R U R' U R", "U R' U' R U' R2 F' R U R U' R' F U2 R"],
        "coll-33": ["Alg Trainer COLL", "R U' L' U R' U' L", "U2 L U' R' U L' U' R", "U' M' U R U' r' F R' F' R"],
        "coll-34": ["Alg Trainer COLL", "R' U2 L U' R U L' U R' U R", "F R U' R2 U2 R U R' U R2 U R' F'", "F' R U2 R' U2 R' F2 R U R U' R' F'", "U2 R U R' F' R U R' U R U2 R' F R U' R'"],
        "coll-35": ["Alg Trainer COLL", "R' U' R U' R' U2 R", "U R U2 R' U' R U' R'", "U' L U2 L' U' L U' L'", "U2 L' U' L U' L' U2 L"],
        "coll-36": ["Alg Trainer COLL", "U' F' L U2 L' F L F' U2 F L'", "U R' U' R U' R' U R' D' R U R' D R2", "U' L' U' L U' L' U L' D' L U L' D L2", "U2 R2 D R' U R D' R' U R' U' R U' R'"],
        "coll-37": ["Alg Trainer COLL", "L R' U' R U L' U2 R' U2 R", "U' F U R' U' R F' U' R' U2 R", "U2 R L' U' L U R' U2 L' U2 L", "U2 R2 D R' U2 R D' R2 U' R U' R'"],
        "coll-38": ["Alg Trainer COLL", "U2 R U2 R' U2 r' F R F' M'", "U2 R U2 R' U2 L' U R U' R' L", "U2 R' U' R U' R2 D' R U2 R' D R2", "R' U' R U R' F R U R' U' R' F' R2"],
        "coll-39": ["Alg Trainer COLL", "R' U L U' R U L'", "U2 L' U R U' L U R'"],
        "coll-40": ["Alg Trainer COLL", "L' U' L U' R U' L' U R' U2 L", "R' U' R U' L U' R' U L' U2 R", "R D R' U R D' R' U2 R' U' R U2 R' U' R", "R U' R' U2 R U' R' U2 R' D' R U R' D R"],
        "lib-zbls-01-01": ["Alg Trainer ZBLS", "U R U' R'"],
        "lib-zbls-01-02": ["Alg Trainer ZBLS", "R' U' F U R2 U' R' F'", "U R U R' U2 R' F R F'", "U R U R' U2 M' U R U' r'"],
        "lib-zbls-01-03": ["Alg Trainer ZBLS", "R' F R F'", "M' U R U' r'"],
        "lib-zbls-01-04": ["Alg Trainer ZBLS", "U S' R U' R' S", "M U R U' R' U' M'", "U2 R U' B U' B' R'"],
        "lib-zbls-01-05": ["Alg Trainer ZBLS", "U R B U' B' R'", "U2 F2 r U r' F", "y' U2 R2 F R F' R", "U R' F R F2 U F", "U2 R' F R F' R U2 R'"],
        "lib-zbls-01-06": ["Alg Trainer ZBLS", "R' F R2 U R' U' F'", "U2 R U' R' U' R' F R F'"],
        "lib-zbls-01-07": ["Alg Trainer ZBLS", "U F' L' U' L F", "R' U' F U R U' F'", "U2 R U2 B U B' U' R'"],
        "lib-zbls-01-08": ["Alg Trainer ZBLS", "y R' F' R U2 M' U' M", "U2 R' F R F' U2 R' F R F'", "M' U R U' r2 U2 R U R' U r"],
        "lib-zbls-02-01": ["Alg Trainer ZBLS", "y U' L' U L"],
        "lib-zbls-02-02": ["Alg Trainer ZBLS", "U R' D' r U' r' D R", "U' R2 D r' U r D' R2"],
        "lib-zbls-02-03": ["Alg Trainer ZBLS", "F R' F' R", "r U R' U' M"],
        "lib-zbls-02-04": ["Alg Trainer ZBLS", "U' F2 r U r' U F", "U' R' D' r U r' D R"],
        "lib-zbls-02-05": ["Alg Trainer ZBLS", "U2 R2 B' R' B R'", "U2 l R U' R' U l'", "U' r U' r' U r U r'"],
        "lib-zbls-02-06": ["Alg Trainer ZBLS", "R U2 R D r' U' r D' R2"],
        "lib-zbls-02-07": ["Alg Trainer ZBLS", "d' F R U R' F'", "U2 R U R' U' R' F R F' R U' R'"],
        "lib-zbls-02-08": ["Alg Trainer ZBLS", "r U r' U2 M' U M"],
        "lib-zbls-03-01": ["Alg Trainer ZBLS", "y L' U' L"],
        "lib-zbls-03-02": ["Alg Trainer ZBLS", "y' S' R' U' R S"],
        "lib-zbls-03-03": ["Alg Trainer ZBLS", "R U' R' F' r U' r' F2"],
        "lib-zbls-03-04": ["Alg Trainer ZBLS", "U R2 D r' U' r D' R2"],
        "lib-zbls-03-05": ["Alg Trainer ZBLS", "F' r U' r' F2 R U' R'"],
        "lib-zbls-03-06": ["Alg Trainer ZBLS", "U2 R' D' r U' r' D R2 U' R'"],
        "lib-zbls-03-07": ["Alg Trainer ZBLS", "U' R' F R U R U' R2 F' R"],
        "lib-zbls-03-08": ["Alg Trainer ZBLS", "R' F R2 U' M' U2 r' U' F'"],
        "lib-zbls-04-01": ["Alg Trainer ZBLS", "R U R'"],
        "lib-zbls-04-02": ["Alg Trainer ZBLS", "S' R U R' S", "R U y R U R' U' F'", "R U R' U' F R U R' U' F'"],
        "lib-zbls-04-03": ["Alg Trainer ZBLS", "U M U' R U R' M'", "R U R' F R U R' U' F'"],
        "lib-zbls-04-04": ["Alg Trainer ZBLS", "U F U R U' R2 F' R", "R U R' U' r' U2 R U R' U r"],
        "lib-zbls-04-05": ["Alg Trainer ZBLS", "U' F' U2 F U R U' R'", "R U R' F U R U' R' F'"],
        "lib-zbls-04-06": ["Alg Trainer ZBLS", "R U' R' F2 r U r' F", "R U' R2 F R F' R U2 R'"],
        "lib-zbls-04-07": ["Alg Trainer ZBLS", "R U' R' U2 R' F R F'", "U2 r U' r' U' r U r'"],
        "lib-zbls-04-08": ["Alg Trainer ZBLS", "R' D' r U' r' D R2 U R'"],
        "lib-zbls-05-01": ["Alg Trainer ZBLS", "U' R U R' U2 R U' R'"],
        "lib-zbls-05-02": ["Alg Trainer ZBLS", "U' R U R' U R' F R F'"],
        "lib-zbls-05-03": ["Alg Trainer ZBLS", "R U' R B2 r' U' r B' R2", "U2 R U' R' U2 R U' R' U R' F R F'"],
        "lib-zbls-05-04": ["Alg Trainer ZBLS", "U' r U R' U' R2 r' U2 R'"],
        "lib-zbls-05-05": ["Alg Trainer ZBLS", "y' U r' U R U' R' U' r", "r U' r' U' r U r' F' r U' r' F2"],
        "lib-zbls-05-06": ["Alg Trainer ZBLS", "U' F R U R' U' F' R U2 R'", "U R U' R' U' R' F R F' R U R'"],
        "lib-zbls-05-07": ["Alg Trainer ZBLS", "R' D' R U R' D F R F'"],
        "lib-zbls-05-08": ["Alg Trainer ZBLS", "U' r U' r' U2 r U r' U' R U' R'"],
        "lib-zbls-06-01": ["Alg Trainer ZBLS", "y F2 R U R' U' F2"],
        "lib-zbls-06-02": ["Alg Trainer ZBLS", "y U L' U' L U' L F' L' F", "F R U' R' U' R U R' F2 U F"],
        "lib-zbls-06-03": ["Alg Trainer ZBLS", "U2 R' F' U' F U R2 U' R'", "R U R' U' R U R' U' F' U' F"],
        "lib-zbls-06-04": ["Alg Trainer ZBLS", "R2 D r' U' r D' R' U R'", "U' R' F R F' R U2 R2 F R F'"],
        "lib-zbls-06-05": ["Alg Trainer ZBLS", "U' r U' R' U R U r'"],
        "lib-zbls-06-06": ["Alg Trainer ZBLS", "U2 F' L' U' L U2 F", "U2 y' R' F' U' F U2 R", "U' R' F2 R U' F U' R U2 R' F2", "U R U R2 F R F' r U' r' U' r U r'"],
        "lib-zbls-06-07": ["Alg Trainer ZBLS", "R' D' F r U2 r' F D R"],
        "lib-zbls-06-08": ["Alg Trainer ZBLS", "U M' U M U2 r U R' U M", "U R U' R' d' L' U L2 F' L' F", "U R U R D r' U' r D' R2 U' R U R'"],
        "lib-zbls-07-01": ["Alg Trainer ZBLS", "U' R U2 R' U2 R U' R'"],
        "lib-zbls-07-02": ["Alg Trainer ZBLS", "U' R U2 R' U R' F R F'"],
        "lib-zbls-07-03": ["Alg Trainer ZBLS", "R U R' U R U' R2 F R F'", "U R' F R F' R U' R' U R U R'"],
        "lib-zbls-07-04": ["Alg Trainer ZBLS", "r' F' R2 U R' U2 R U' R2 F r", "F R' F' R U2 R U' R' U R U' R'"],
        "lib-zbls-07-05": ["Alg Trainer ZBLS", "R' D' R U2 R' D F R F'"],
        "lib-zbls-07-06": ["Alg Trainer ZBLS", "U' R B r' U r B2 U' R'", "U R U' R' U R' F R F' R U R'"],
        "lib-zbls-07-07": ["Alg Trainer ZBLS", "R' D' r U2 r' D F R F'", "y' R2 F R F' U R U2 R' U R", "F2 r U r' F R U R' U2 R U R'"],
        "lib-zbls-07-08": ["Alg Trainer ZBLS", "M' U' M U2 r U' r'"],
        "lib-zbls-08-01": ["Alg Trainer ZBLS", "y' U R' U2 R U2 R' U R"],
        "lib-zbls-08-02": ["Alg Trainer ZBLS", "r' U2 R2 U R2 F' U F r", "U y L' U2 L U' L F' L' F"],
        "lib-zbls-08-03": ["Alg Trainer ZBLS", "B' R' U' R2 U R' B", "U2 R U' R' F' U' F U' R U R'"],
        "lib-zbls-08-04": ["Alg Trainer ZBLS", "x' R2 U' R' U F' l' U R' F R F'", "F R' F' R U' R U R' U' F' U' F", "R2 D R' U' R r' U' r D' R' U R'"],
        "lib-zbls-08-05": ["Alg Trainer ZBLS", "r' U2 R2 U R2 U r", "U2 r' D' r U r' D r2 U' R' U R U r'"],
        "lib-zbls-08-06": ["Alg Trainer ZBLS", "U' r' F' r U r U' r2 F2 r F", "r' U2 R U R' U r2 U' R' U' R U r'"],
        "lib-zbls-08-07": ["Alg Trainer ZBLS", "r' U2 R2 U R' U' R' U2 r", "R l U' R' U F' l' U2 R U' R'", "U R U' R' d R' U R U' R' U R"],
        "lib-zbls-08-08": ["Alg Trainer ZBLS", "r U r' U' R U' M' U r'"],
        "lib-zbls-09-01": ["Alg Trainer ZBLS", "U y' R' U' R U' R' U' R", "y' U2 R' U R U R' U' R", "R' D' R U' R' D R F' U' F"],
        "lib-zbls-09-02": ["Alg Trainer ZBLS", "M' U R2 r' U2 M' U r'", "F R U R' U' F' U' R' F R F'"],
        "lib-zbls-09-03": ["Alg Trainer ZBLS", "F R U R' U' F' R U' R'"],
        "lib-zbls-09-04": ["Alg Trainer ZBLS", "U r U' r' U2 r U r' R U' R'", "U' r U2 r' U' r U' r' U r U2 r'"],
        "lib-zbls-09-05": ["Alg Trainer ZBLS", "U' R U' R' d R' U' R", "F2 r U r' U' r' F r U' F"],
        "lib-zbls-09-06": ["Alg Trainer ZBLS", "R' F R2 U' R' U' r U2 r' U' F'"],
        "lib-zbls-09-07": ["Alg Trainer ZBLS", "R' F R U2 r U2 r' U2 F'", "U r U R' U' M R U' R'"],
        "lib-zbls-09-08": ["Alg Trainer ZBLS", "U r U r' U2 M' U M R U' R'", "R' F2 R2 U' R' U' R' F' R2 U R' F2", "U2 R U R D r' U' r D' R' U R'", "U2 R U R' U' R' F R F' R U2 R2 F R F'"],
        "lib-zbls-10-01": ["Alg Trainer ZBLS", "U' R U R' U R U R'"],
        "lib-zbls-10-02": ["Alg Trainer ZBLS", "U F R' F' R U2 R U' R'", "R U R' F' U F U R U' R'"],
        "lib-zbls-10-03": ["Alg Trainer ZBLS", "r' D' r U r' D R r U R'", "F R' F' R U R' F R F' R U R'"],
        "lib-zbls-10-04": ["Alg Trainer ZBLS", "R B' R' U' R U B U2 R'", "U2 R U' R' U r U' r' U' r U r'"],
        "lib-zbls-10-05": ["Alg Trainer ZBLS", "U2 r U' R' U' R U r'", "R U R2 F R F' R U R'"],
        "lib-zbls-10-06": ["Alg Trainer ZBLS", "R' F' R U R U' R' F' r U r' F", "U' R U R' U' r U' r' U' r U r'"],
        "lib-zbls-10-07": ["Alg Trainer ZBLS", "R' D2 r U' r2 D r D2 R", "U' F' U' F r U' r' U' r U r'", "R' F R F' U2 R U R' U' R U R'", "U' r' D' r U' r' D r2 U' r' U' r U r'"],
        "lib-zbls-10-08": ["Alg Trainer ZBLS", "R U' R D r' U' r D' R' U' R'", "R' D' R U M' U r' D R2 U R'", "r U' r' U' r U r' U2 R' F R F'"],
        "lib-zbls-11-01": ["Alg Trainer ZBLS", "y' R U2 R2 U' R2 U' R'", "R U2 R' U R U R' F' U' F"],
        "lib-zbls-11-02": ["Alg Trainer ZBLS", "F' U r' F2 r U2 F"],
        "lib-zbls-11-03": ["Alg Trainer ZBLS", "U' R U R' U' R U' R' U' F' U' F", "R U' R' U R U' R2 F R F' R U' R'"],
        "lib-zbls-11-04": ["Alg Trainer ZBLS", "r' U' R2 U' R2 U2 r F' U F", "R U2 R' U' r U' r' U2 r U r'", "R U' R' U' R U' R2 F R F2 U' F"],
        "lib-zbls-11-05": ["Alg Trainer ZBLS", "R U R' U' R U' R' F' U' F"],
        "lib-zbls-11-06": ["Alg Trainer ZBLS", "F' L' U' L U' L' U L U' F", "F' U r' F' r U r' F r F", "R' D' r U r U R U' r2 D"],
        "lib-zbls-11-07": ["Alg Trainer ZBLS", "U' R U2 R' U F' U' F"],
        "lib-zbls-11-08": ["Alg Trainer ZBLS", "R U R' U2 R' F R F2 U' F", "R U' R' U y r' F2 r2 U' r' F", "F R' F' R U' R U' R2 F R F'"],
        "lib-zbls-12-01": ["Alg Trainer ZBLS", "R U' R' U R U' R' U2 R U' R'"],
        "lib-zbls-12-02": ["Alg Trainer ZBLS", "R d' R U2 R' U2 F'"],
        "lib-zbls-12-03": ["Alg Trainer ZBLS", "R U' r' U R U' R' U' r U2 R'"],
        "lib-zbls-12-04": ["Alg Trainer ZBLS", "R U M' U' M U2 M' U' r'", "U2 R' F2 r U r' F R2 U R'"],
        "lib-zbls-12-05": ["Alg Trainer ZBLS", "R U' R' U R U' R' U R' F R F'", "U r U' R' U' R U r' U' R U R'"],
        "lib-zbls-12-06": ["Alg Trainer ZBLS", "R U R' U R' F R F' R U R'"],
        "lib-zbls-12-07": ["Alg Trainer ZBLS", "U F' U2 F U' R U R'"],
        "lib-zbls-12-08": ["Alg Trainer ZBLS", "R U2 R' U' M' U' M U2 r U' r'", "R' D' R U2 M' U r' D R2 U R'"],
        "lib-zbls-13-01": ["Alg Trainer ZBLS", "U y' R' U R U' R' U' R", "R' D' R U R' D R F' U' F"],
        "lib-zbls-13-02": ["Alg Trainer ZBLS", "R' D' r U r' D R U R U' R'", "R' F R F' U' R' F R F' R U R'"],
        "lib-zbls-13-03": ["Alg Trainer ZBLS", "R2 D R' U R D' R2 F' U' F", "U R U' R' U R U' R' U' y' R' U R"],
        "lib-zbls-13-04": ["Alg Trainer ZBLS", "M' U' R U' r' U2 r U' r'"],
        "lib-zbls-13-05": ["Alg Trainer ZBLS", "M' U' R U R' U2 R U' r'", "R U R' U R U' R' F' U' F", "R U' R' U R' F R F' R U' R'"],
        "lib-zbls-13-06": ["Alg Trainer ZBLS", "R' F R U2 r U' r' U2 F'", "U2 r U2 r' U' r U r' U r U2 r'"],
        "lib-zbls-13-07": ["Alg Trainer ZBLS", "R' F' r U R U2 r' F2"],
        "lib-zbls-13-08": ["Alg Trainer ZBLS", "U2 R U R D r' U r D' R' U R'"],
        "lib-zbls-14-01": ["Alg Trainer ZBLS", "U' R U' R' U R U R'"],
        "lib-zbls-14-02": ["Alg Trainer ZBLS", "R U R' U' R' F R F' R U R'"],
        "lib-zbls-14-03": ["Alg Trainer ZBLS", "r' D' r U' r' D r R U R'", "U' R' F R2 U R' U' R' F' R", "U F R U R' D R2 U' R2 D' F'"],
        "lib-zbls-14-04": ["Alg Trainer ZBLS", "R B r' U r B2 U2 R'", "R U R' U' F' U' F U R U R'", "U2 r U R' U R U2 r' U R U' R'"],
        "lib-zbls-14-05": ["Alg Trainer ZBLS", "M' U' R U' R' U R U R' U' M"],
        "lib-zbls-14-06": ["Alg Trainer ZBLS", "F' r U' r' F2 U' R U R'", "U' R U' R' U' r U' r' U' r U r'"],
        "lib-zbls-14-07": ["Alg Trainer ZBLS", "U2 R U R' U R U2 R2 F R F'"],
        "lib-zbls-14-08": ["Alg Trainer ZBLS", "U2 r U' r' U M' U2 R U r'", "U R2 D r' U r D' R2 U2 R U R'", "U2 r U' r' U2 r U r' U R U R'", "R' F R F' R U' R' U R U2 R2 F R F'"],
        "lib-zbls-15-01": ["Alg Trainer ZBLS", "R U R' U2 R U' R' U R U' R'", "R U2 R' U R U R' U R U' R'", "R' D' R U' R' D R U R U' R'"],
        "lib-zbls-15-02": ["Alg Trainer ZBLS", "R U R' U2 R U' R2 F R F'"],
        "lib-zbls-15-03": ["Alg Trainer ZBLS", "M U r U' r' U' M'", "F D R U R U' R2 D' F'"],
        "lib-zbls-15-04": ["Alg Trainer ZBLS", "R U2 R2 F R F' U' R U2 R'"],
        "lib-zbls-15-05": ["Alg Trainer ZBLS", "F' U F U2 R U R'", "U R' F R F' U R U R'"],
        "lib-zbls-15-06": ["Alg Trainer ZBLS", "M U R U R' U' r U' R'"],
        "lib-zbls-15-07": ["Alg Trainer ZBLS", "R' D' R U' R' D F R F'", "y' R2 F R F' R U2 R' U R", "U' R' F R F' R U R' U2 R U R'"],
        "lib-zbls-15-08": ["Alg Trainer ZBLS", "l U r U' r2 F r U2 l'", "r' U' R U M' U' R' F U R U' F'", "U R U' R D r' U r D' R' U' R'"],
        "lib-zbls-16-01": ["Alg Trainer ZBLS", "F' U R U R' U R U2 R' F", "U M' U R U' r' U' R U R'", "r U r' U r U2 r' U' r U' r'", "U F R' F' R2 U' R' U R' F R F'"],
        "lib-zbls-16-02": ["Alg Trainer ZBLS", "r U' r' U l' U2 R U' R' U2 l", "U2 r' F' r U' r' F2 r2 U' r' U2 r U r'"],
        "lib-zbls-16-03": ["Alg Trainer ZBLS", "R U R' U2 R U' R' U' F' U F"],
        "lib-zbls-16-04": ["Alg Trainer ZBLS", "U2 R' D' r U' M U' R' D R", "U r U' r' U2 r U r' U' R U R'"],
        "lib-zbls-16-05": ["Alg Trainer ZBLS", "R U' R' U2 F' U' F"],
        "lib-zbls-16-06": ["Alg Trainer ZBLS", "F' U R U R' U' R' F2 R F'", "U2 R U R' r U' r' U2 r U r'"],
        "lib-zbls-16-07": ["Alg Trainer ZBLS", "l R U' R' U l' U2 R U' R'", "U F U R U' R' F' R U R'", "R' D' R U R' D R F R' F' R"],
        "lib-zbls-16-08": ["Alg Trainer ZBLS", "U R U2 R' F' L' U2 L F", "U' r U' R' U' M U2 r U r'", "U R U2 R' r U' r' U2 r U r'"],
        "lib-zbls-17-01": ["Alg Trainer ZBLS", "R U2 R' U' R U R'"],
        "lib-zbls-17-02": ["Alg Trainer ZBLS", "U' F R U R' U' F2 r U' r' F2", "U' R U2 R' U' F' U' F R U R'", "R U' R' U' F R' F' R U2 R U' R'", "U R U2 R' U' R U R' U R' F R F'"],
        "lib-zbls-17-03": ["Alg Trainer ZBLS", "F' U' F U R U' R' U R U' R'", "R U2 R' U r U' r' U' r U r'"],
        "lib-zbls-17-04": ["Alg Trainer ZBLS", "R U2 R' F U R U' R2 F' R"],
        "lib-zbls-17-05": ["Alg Trainer ZBLS", "R U R' U' F R' F' R2 U R'"],
        "lib-zbls-17-06": ["Alg Trainer ZBLS", "R U' M' U' R' U' R U r'", "R U' R' r U' R' U' R U r'"],
        "lib-zbls-17-07": ["Alg Trainer ZBLS", "B' R U' R U R' U' R2 U B", "F' U2 F R U R' U2 R U' R'", "R U l' U R' U' R U R' U' l", "y' M U' R' U2 R U' R' U R U2 M'"],
        "lib-zbls-17-08": ["Alg Trainer ZBLS", "F' r U' r' F2 R U2 R2 F R F'", "r' D' r U2 r' D r2 U' R' U2 R U r'"],
        "lib-zbls-18-01": ["Alg Trainer ZBLS", "y' R' U2 R U R' U' R", "R' F R F' R U' R' U R U' R'"],
        "lib-zbls-18-02": ["Alg Trainer ZBLS", "M' U2 r' F2 R U2 r U' r' U2 F", "U' R2 D' r U' r' D r U R2 U' r'", "r U R' U R U r' U M' U2 R U r'", "R U2 R' r U r' U2 r U R' U R r'", "R' D' R U2 R' D R r U' r' U2 r U r'"],
        "lib-zbls-18-03": ["Alg Trainer ZBLS", "R U' R' F' U' F U R U' R'", "R U R' d' L' U L U' L' U L"],
        "lib-zbls-18-04": ["Alg Trainer ZBLS", "R' D R2 U2 r' U2 R U r D' R2", "R U' R2 F R F' r U' r' U' r U r'"],
        "lib-zbls-18-05": ["Alg Trainer ZBLS", "R U' R' F' U F U R U R'", "U R U' R2 F R F' U R U' R'", "U R' F R F' R U' R' U F' U' F"],
        "lib-zbls-18-06": ["Alg Trainer ZBLS", "R U R' F' L' U2 L U' F", "R U R' d' r' F r2 U' r' F", "U F2 r U r' U F R U2 R'", "R U' R D r' U' r D' R2 U' R U R'"],
        "lib-zbls-18-07": ["Alg Trainer ZBLS", "R U R' U' R U2 R' F' U2 F", "R' F R F' R U' R2 F R F'"],
        "lib-zbls-18-08": ["Alg Trainer ZBLS", "F R U R' U' F' R U2 R2 F R F'", "F R' F' R2 U' R' U R U2 R2 F R F'"],
        "lib-zbls-19-01": ["Alg Trainer ZBLS", "U R U2 R' U R U' R'"],
        "lib-zbls-19-02": ["Alg Trainer ZBLS", "F R' F' R2 U2 R' U2 R U R'", "U F R' F' R r U' R' U R U r'", "U' l R U' R' U x U' R' U2 R U R'"],
        "lib-zbls-19-03": ["Alg Trainer ZBLS", "R' U R U' R2 F R2 U R' U' R F'", "U' R U' R' U r U' R' U2 R U r'"],
        "lib-zbls-19-04": ["Alg Trainer ZBLS", "U F R U R' U' F' R U R'"],
        "lib-zbls-19-05": ["Alg Trainer ZBLS", "U R U2 r' U R U' R' U' M'", "F' U R U R' U' R' F R2 U R'", "U R' F R F' R U' R' U2 R U' R'"],
        "lib-zbls-19-06": ["Alg Trainer ZBLS", "U R U2 R2 F R F'"],
        "lib-zbls-19-07": ["Alg Trainer ZBLS", "F' U' F U2 R U' R' U R U' R'", "U' r U' R' U' R U r' U R U' R'", "U R U2 R' U R U R' U2 R' F R F'"],
        "lib-zbls-19-08": ["Alg Trainer ZBLS", "U2 R U R2 r U' M U2 r U' r'", "R' U' F' U F2 R2 U R' U' R' F' R"],
        "lib-zbls-20-01": ["Alg Trainer ZBLS", "y' U' R' U2 R U' R' U R y"],
        "lib-zbls-20-02": ["Alg Trainer ZBLS", "R' F2 R U' F U R' F2 R"],
        "lib-zbls-20-03": ["Alg Trainer ZBLS", "R' U' R' F R F' U R2 U' R'", "U2 R U' R' U F' r U' r' F2", "x R' U R U' R' U R U2 x' U' F", "U2 r U' R' U R U r' F' U' F"],
        "lib-zbls-20-04": ["Alg Trainer ZBLS", "F D R2 U' R' U2 R U R2 D' F'", "U' R U' r' U r U2 r' U' r U R'", "r' D' r U r' D r2 U' r' U2 r U r'"],
        "lib-zbls-20-05": ["Alg Trainer ZBLS", "R' F2 r U2 R U' r2 F r F", "U' R U' R' U R U' R' d R' U R"],
        "lib-zbls-20-06": ["Alg Trainer ZBLS", "U' F' U' r U' r' F2", "y U' L' U2 L2 F' L' F"],
        "lib-zbls-20-07": ["Alg Trainer ZBLS", "U' R U' R2 F R F' R U' R'"],
        "lib-zbls-20-08": ["Alg Trainer ZBLS", "U R U' R2 F R F2 U' F", "U' R U' R2 F R F' U' R' F R F'"],
        "lib-zbls-21-01": ["Alg Trainer ZBLS", "U2 R U R' U R U' R'"],
        "lib-zbls-21-02": ["Alg Trainer ZBLS", "r U' R' U2 R U r'"],
        "lib-zbls-21-03": ["Alg Trainer ZBLS", "U2 F' U' F R U R'", "U R' F R F' U' R U2 R'"],
        "lib-zbls-21-04": ["Alg Trainer ZBLS", "U2 F R U R' U' F' U' R U2 R'"],
        "lib-zbls-21-05": ["Alg Trainer ZBLS", "U2 R B' R B R2", "U2 R U R2 F R F'"],
        "lib-zbls-21-06": ["Alg Trainer ZBLS", "r' U2 R' U R2 U' R U2 r", "U2 R U r' U R U' R' U' M'", "U F R' F' R2 U' R' U R U R'"],
        "lib-zbls-21-07": ["Alg Trainer ZBLS", "R U R' U' F' U F R U R'", "U2 F' r U R' U' r' F2 R F'", "U R U' R' U2 R U' R2 F R F'"],
        "lib-zbls-21-08": ["Alg Trainer ZBLS", "U2 F' r' F2 r2 U' r' F2", "U R' F R F2 U' F R U2 R'"],
        "lib-zbls-22-01": ["Alg Trainer ZBLS", "y' R' U R U2 R' U' R y", "U2 R' F R F' R U R' U R U' R'"],
        "lib-zbls-22-02": ["Alg Trainer ZBLS", "F' L' U2 L F", "r U' r' U2 r U r'"],
        "lib-zbls-22-03": ["Alg Trainer ZBLS", "y' R' F' U F U R y", "U2 R U R' F' U' F"],
        "lib-zbls-22-04": ["Alg Trainer ZBLS", "U2 R' F R F2 U' F R U R'"],
        "lib-zbls-22-05": ["Alg Trainer ZBLS", "U2 F' r U' r' F2"],
        "lib-zbls-22-06": ["Alg Trainer ZBLS", "r U' r' U2 y' R U R U' R' y", "U2 R' F R F' R U R2 F R F'"],
        "lib-zbls-22-07": ["Alg Trainer ZBLS", "R2 U2 R2 F R F' R U2 R2", "U R U' R' U' R U' R' y' R' U' R"],
        "lib-zbls-22-08": ["Alg Trainer ZBLS", "M' U R U' r' F2 r U r' U2 F", "U' R U2 r' U r U2 r' U' r U R'", "U' F R' F' R U2 r U' r' U r U r'"],
        "lib-zbls-23-01": ["Alg Trainer ZBLS", "U2 R2 U2 R' U' R U' R2", "R U' R2 D' R U2 R' D R"],
        "lib-zbls-23-02": ["Alg Trainer ZBLS", "R U R' F' U F R U R'", "U F R' F' R U R U R'"],
        "lib-zbls-23-03": ["Alg Trainer ZBLS", "U2 R U2 R' U' R U' R2 F R F'", "U2 R U R' U' R U' R' U R' F R F'"],
        "lib-zbls-23-04": ["Alg Trainer ZBLS", "R U2 R' F' U F U' R U R'", "R U2 R' U r U' R' U' R U r'"],
        "lib-zbls-23-05": ["Alg Trainer ZBLS", "F' U' F U' R U' R' U R U' R'", "U R U' R' U' R U' R2 F R F'"],
        "lib-zbls-23-06": ["Alg Trainer ZBLS", "M U2 R U R' U r U' R'", "U2 r U' r' U r U r' U R U' R'"],
        "lib-zbls-23-07": ["Alg Trainer ZBLS", "F U R U' R' F' U' F' U' F", "U R' F R F' R U R' U2 R U' R'"],
        "lib-zbls-23-08": ["Alg Trainer ZBLS", "U F R' F' R2 r' U R U R' U' M'", "U' F2 r U r' U' r' F' r2 U' r' F2", "U' R' F R F' U2 R U' R' U R' F R F'"],
        "lib-zbls-24-01": ["Alg Trainer ZBLS", "U' R U R2 F R F' R U' R'"],
        "lib-zbls-24-02": ["Alg Trainer ZBLS", "F U R U' R' F2 U' F R U' R'", "U' R U' R' U r U' r' U2 r U r'"],
        "lib-zbls-24-03": ["Alg Trainer ZBLS", "R U' R' U r U' R' U R U r'"],
        "lib-zbls-24-04": ["Alg Trainer ZBLS", "r U' r' U' r U r' F' U2 F", "r U R' U R U r' U' r U r'", "r U' r' U' r U r2 D' r U2 r' D r"],
        "lib-zbls-24-05": ["Alg Trainer ZBLS", "U F' r' F r F R U R'", "R U' R2 F' U' F U R2 U' R'", "R U R' d R' U R U' R' U R"],
        "lib-zbls-24-06": ["Alg Trainer ZBLS", "y' M' U2 R' U' R U' r' U R", "U' R U' R' F' L' U' L U' F", "F' U' r U2 R' U' R U' r' U2 F", "U2 R' F R y' R U2 R U R' U R2", "U' F' U r' F r U r' F r U' F", "U r U' r' U2 r U r' R U2 R' U R U' R'"],
        "lib-zbls-24-07": ["Alg Trainer ZBLS", "F U R U' R' F' R U' R'"],
        "lib-zbls-24-08": ["Alg Trainer ZBLS", "R U R' U2 F' r' F2 r U' F", "R U' R2 D' r U M U R' D R", "U2 R U R' U' r U2 r' U' r U' r' U r U2 r'"],
        "lib-zbls-25-01": ["Alg Trainer ZBLS", "R' F' R U R U' R' F", "R' U' R' U' R' U R U R", "U' F' R U R' U' R' F R"],
        "lib-zbls-25-02": ["Alg Trainer ZBLS", "F2 r U2 R' U' r' F2 R F'", "r U r' U2 r U R' U2 R U' r'"],
        "lib-zbls-25-03": ["Alg Trainer ZBLS", "U' R' F R F' R U R'", "U' M' U R U' r' R U R'"],
        "lib-zbls-25-04": ["Alg Trainer ZBLS", "r' U' R' U' R' U R U r", "U2 r U2 R' U R U' R' U2 R U' r'"],
        "lib-zbls-25-05": ["Alg Trainer ZBLS", "L D R' F R F' D' L'", "U' F' U F U R U' R'"],
        "lib-zbls-25-06": ["Alg Trainer ZBLS", "U r U r' U R U M' U r'", "U2 r U' r' R U' R' U' r U' r'", "U2 F' L' U' L U R U R' U' R' F R"],
        "lib-zbls-25-07": ["Alg Trainer ZBLS", "U' F' U' F U R U R'", "R2 U R U' R' U F R2 F' R'"],
        "lib-zbls-25-08": ["Alg Trainer ZBLS", "U R2 D r' U r D' R' U' R'", "r U r' U2 r U R' U' R U2 r'"],
        "lib-zbls-26-01": ["Alg Trainer ZBLS", "L E' L' U L E L'", "r2 U2 R2 F R2 U2 r2 F", "U2 L E' L' U' L E L'", "U2 R U' R' U' r U' R' U R U r'"],
        "lib-zbls-26-02": ["Alg Trainer ZBLS", "R' D' R U M' U' r' D R", "r U R' U2 R U r' U2 r U' r'"],
        "lib-zbls-26-03": ["Alg Trainer ZBLS", "U R U' M' U R' U' M", "U R U' R' F R' F' R", "R2 U R' U' R' F R F' R'"],
        "lib-zbls-26-04": ["Alg Trainer ZBLS", "R' D' R U' M' U r' D R", "y' r U R U R U' R' U' r'", "r U r' U2 r U' R' U2 R U' r'"],
        "lib-zbls-26-05": ["Alg Trainer ZBLS", "U R U' R' U' F' U F"],
        "lib-zbls-26-06": ["Alg Trainer ZBLS", "r U2 f R f' U2 r'", "F2 R U' R2 F R2 U R' F2", "U F R U' R' r U2 r' U' F'", "R' D r2 U r' U' r U' r2 D' R", "R' D' r U r' D R U' R U R'"],
        "lib-zbls-26-07": ["Alg Trainer ZBLS", "U R U R' U' y' R' U' R", "F U' r U M U' R' U F'"],
        "lib-zbls-26-08": ["Alg Trainer ZBLS", "U R U R D r' U' r D' R2", "r U2 R' U R U' r' U2 r U' r'"],
        "lib-zbls-27-01": ["Alg Trainer ZBLS", "R U' R' U R U' R'"],
        "lib-zbls-27-02": ["Alg Trainer ZBLS", "R U' R2 F R F'"],
        "lib-zbls-27-03": ["Alg Trainer ZBLS", "R U' R2 F R2 U R' U' F'"],
        "lib-zbls-27-04": ["Alg Trainer ZBLS", "R U' R2 U' F U R2 U' R' F'", "U2 r U' r' U r U r' R U2 R'", "R U' R' U R U R' U2 R' F R F'"],
        "lib-zbls-27-05": ["Alg Trainer ZBLS", "R' F2 r U' R U r' F2", "R' D' R U R' D R U' R' F R F'", "R' D' R U' R' D R U R' F R F'"],
        "lib-zbls-27-06": ["Alg Trainer ZBLS", "R U' R2 U' F U R U' F'", "U2 R U R' U R U R2 F R F'"],
        "lib-zbls-27-07": ["Alg Trainer ZBLS", "R U' r' U R U' R' U' M'"],
        "lib-zbls-27-08": ["Alg Trainer ZBLS", "R U' R' y R' F' R U2 M' U' M", "U' R U' R2 r U' M U2 r U' r'"],
        "lib-zbls-28-01": ["Alg Trainer ZBLS", "y' R' U R U' R' U R y"],
        "lib-zbls-28-02": ["Alg Trainer ZBLS", "F' U2 r U' r' F2", "y r' F r2 U' r' F"],
        "lib-zbls-28-03": ["Alg Trainer ZBLS", "R U R' d R' U2 R", "F U R U' R2 F' R2 U R'", "R U R' r' D' r U' r' D r"],
        "lib-zbls-28-04": ["Alg Trainer ZBLS", "R U R' F R U R' U' F2 U' F", "R U2 R' U R2 D r' U r D' R2"],
        "lib-zbls-28-05": ["Alg Trainer ZBLS", "R U2 l U' R' U l'"],
        "lib-zbls-28-06": ["Alg Trainer ZBLS", "y L' U L U' F R U R' F'", "R U2 R' U' F R U R' U' F2 U' F", "R U' R' r U' R' U' R r' U' r U r'"],
        "lib-zbls-28-07": ["Alg Trainer ZBLS", "R U2 R' y' R' U2 R y", "U2 R' F R F' r U' r' U2 r U r'"],
        "lib-zbls-28-08": ["Alg Trainer ZBLS", "R U2 R2 F R F2 U2 F"],
        "lib-zbls-29-01": ["Alg Trainer ZBLS", "y' R' U' R U R' U' R", "M' U R U' r' U R U' R'"],
        "lib-zbls-29-02": ["Alg Trainer ZBLS", "U R' F R F2 U' F"],
        "lib-zbls-29-03": ["Alg Trainer ZBLS", "U2 R U' R' F' U' F"],
        "lib-zbls-29-04": ["Alg Trainer ZBLS", "F' r2 D2 r' U r D2 r' U2 r' F2", "U R2 D r' U' r D' R2 U' R U2 R'"],
        "lib-zbls-29-05": ["Alg Trainer ZBLS", "R' F R F' R' F R F'", "x R' U R U' R' U R U' x'"],
        "lib-zbls-29-06": ["Alg Trainer ZBLS", "U' R U R' U' r U' r' U2 r U r'"],
        "lib-zbls-29-07": ["Alg Trainer ZBLS", "R U' R2 D' r U' r' D F R F'", "R' F R F' U R U R' U2 R' F R F'", "U2 R U' R' U' R' F R U R U' R2 F' R"],
        "lib-zbls-29-08": ["Alg Trainer ZBLS", "M' U' M U2 r U' R' U R U' r'"],
        "lib-zbls-30-01": ["Alg Trainer ZBLS", "R U R' U' R U R'"],
        "lib-zbls-30-02": ["Alg Trainer ZBLS", "U' F R' F' R2 U R'"],
        "lib-zbls-30-03": ["Alg Trainer ZBLS", "U2 F' U F R U R'", "R U R' F U R U' R2 F' R"],
        "lib-zbls-30-04": ["Alg Trainer ZBLS", "R U r' U' R U R2 r"],
        "lib-zbls-30-05": ["Alg Trainer ZBLS", "x U R' U' R U R' U' l"],
        "lib-zbls-30-06": ["Alg Trainer ZBLS", "R U R' U r U' r' U' r U r'"],
        "lib-zbls-30-07": ["Alg Trainer ZBLS", "U2 R' F R F' R U' R' U2 R U R'"],
        "lib-zbls-30-08": ["Alg Trainer ZBLS", "U' F' U2 r' F r2 U' r' F2", "r U R' U' R U r' U2 M' U M", "R U R' U' R' D' r U r' D R2 U R'"],
        "lib-zbls-31-01": ["Alg Trainer ZBLS", "R U' R' U y' R' U R y"],
        "lib-zbls-31-02": ["Alg Trainer ZBLS", "r U' r' U M' U R U r'"],
        "lib-zbls-31-03": ["Alg Trainer ZBLS", "U' R' F R F' R U' R'"],
        "lib-zbls-31-04": ["Alg Trainer ZBLS", "F2 r U r' U2 F R U' R'", "U' R' F R F' U' R' F R F'"],
        "lib-zbls-31-05": ["Alg Trainer ZBLS", "R U2 R' U' F R' F' R"],
        "lib-zbls-31-06": ["Alg Trainer ZBLS", "R U2 R2 D' r U' r' D R"],
        "lib-zbls-31-07": ["Alg Trainer ZBLS", "F' U F R U2 R'", "R' F' R U R U' R' U2 F"],
        "lib-zbls-31-08": ["Alg Trainer ZBLS", "r U' R' U' M U' r U r'"],
        "lib-zbls-32-01": ["Alg Trainer ZBLS", "U R U' R' U R U' R' U R U' R'"],
        "lib-zbls-32-02": ["Alg Trainer ZBLS", "U2 F' U r' F' r U' F", "U R' F R F' d R' U' R", "U2 R' F R F2 r U' r' F2"],
        "lib-zbls-32-03": ["Alg Trainer ZBLS", "R U' R2 F2 r U r' F R2 U R'", "U2 R U r' U R U R' U' r U' R'", "U R U' R' U R U' r' U R U' R' U' M'"],
        "lib-zbls-32-04": ["Alg Trainer ZBLS", "U2 R U' f R f' U R'", "U' F R' F' R U' R U R'", "r U' R2 U' R U' R' U2 R2 U r'", "U' r U r' R' F R F' r U' r'"],
        "lib-zbls-32-05": ["Alg Trainer ZBLS", "U R U' R' U R U' R2 F R F'"],
        "lib-zbls-32-06": ["Alg Trainer ZBLS", "R U R' U F' U F R U R'", "U2 F R' F' R2 U R' U R U' R'", "U2 R U2 R' U2 R U' R2 F R F'"],
        "lib-zbls-32-07": ["Alg Trainer ZBLS", "U' R U R' U' R U R2 F R F'"],
        "lib-zbls-32-08": ["Alg Trainer ZBLS", "r U M U2 r R2 U2 R U r'", "U2 r U2 r' U2 r U' r' U2 r U2 r'", "y U2 R' F2 R U2 R' F R U2 R' F2 R", "U2 R' F R F' U2 r U' r' U2 r U r'"],
        "lib-zbls-33-01": ["Alg Trainer ZBLS", "U' R U' R' U2 R U' R'"],
        "lib-zbls-33-02": ["Alg Trainer ZBLS", "M' U' R U r' U2 r U' r'", "U r U' r' U r U r' R U' R'"],
        "lib-zbls-33-03": ["Alg Trainer ZBLS", "R U M U' R' U r U' R'"],
        "lib-zbls-33-04": ["Alg Trainer ZBLS", "U' R U' R' U M' U R U' r'"],
        "lib-zbls-33-05": ["Alg Trainer ZBLS", "r2 D r2 U' R2 r' U r2 D' R2 r'", "R' F R F' R2 U R' U' R' F R F' R'", "U' R U' R' U2 R U R' U2 R' F R F'"],
        "lib-zbls-33-06": ["Alg Trainer ZBLS", "U' F' U2 L' U2 L F", "y U2 F R U2 R' U2 F'", "R U R' U' F' U' F U' R U2 R'"],
        "lib-zbls-33-07": ["Alg Trainer ZBLS", "U R U' R2 F R F' R U R'"],
        "lib-zbls-33-08": ["Alg Trainer ZBLS", "U' F R' F' R2 U2 R2 F R F'", "D' r U' r' F2 U R' F R F2 D"],
        "lib-zbls-34-01": ["Alg Trainer ZBLS", "U R' D' R U' R' D R", "U' R' D' R U R' D R"],
        "lib-zbls-34-02": ["Alg Trainer ZBLS", "y U L' U L U' L F' L' F", "r' D' r U2 r' U' F2 U F2 D r"],
        "lib-zbls-34-03": ["Alg Trainer ZBLS", "r U r' U' R U M' U' r'", "U' R U R' U' r U' R' U' R U r'"],
        "lib-zbls-34-04": ["Alg Trainer ZBLS", "U R U M' U' r' U' r U r'", "F U' R2 D2 R' U' R D2 R2 U F'"],
        "lib-zbls-34-05": ["Alg Trainer ZBLS", "U R U' R' F R' F' R2 U R'", "r U r' U R U2 R' U r U' r'", "R U' R' U' R' F R F' U R U R'", "U' R U2 R' U' r U' r' U' r U r'"],
        "lib-zbls-34-06": ["Alg Trainer ZBLS", "R U R' U2 R' F R F' R U R'", "U2 R U' R' U r U' R' U' R U r'"],
        "lib-zbls-34-07": ["Alg Trainer ZBLS", "F U R2 D2 R' U' R D2 R2 F'", "U R U' R' U' F' U F R U R'", "U r U' R' U R U r' U' R U R'"],
        "lib-zbls-34-08": ["Alg Trainer ZBLS", "R U R D r' U r D' R' U' R'", "U r U2 r' U2 r U r' U2 r U2 r'"],
        "lib-zbls-35-01": ["Alg Trainer ZBLS", "R' D' r U' r' D F R F'"],
        "lib-zbls-35-02": ["Alg Trainer ZBLS", "R2 D r' U' r D' R2 U R U' R'", "U2 r U' r' U R' F R F' r U2 r'"],
        "lib-zbls-35-03": ["Alg Trainer ZBLS", "U M' U R U' M U' R'", "U' R U R' d R' U' R", "R U R2 F R F' R' F R F'", "R U R' l' U R U' R' U R U' x'"],
        "lib-zbls-35-04": ["Alg Trainer ZBLS", "U2 R U' R D r' U' r D' R2"],
        "lib-zbls-35-05": ["Alg Trainer ZBLS", "U2 R U' R' U' F' U' F", "R U R2 F R F' U R U' R'"],
        "lib-zbls-35-06": ["Alg Trainer ZBLS", "R' D' r U' r' D R U R U' R'"],
        "lib-zbls-35-07": ["Alg Trainer ZBLS", "U2 R U R' F R' F' R", "R2 D R' U2 R D' R2 F' U' F"],
        "lib-zbls-35-08": ["Alg Trainer ZBLS", "U R' D' r U r' D R2 U2 R'", "R' F R F' U2 R' F R F' R U R'"],
        "lib-zbls-36-01": ["Alg Trainer ZBLS", "U F' U' F U' R U R'"],
        "lib-zbls-36-02": ["Alg Trainer ZBLS", "R2 D r' U r D' R' U R'"],
        "lib-zbls-36-03": ["Alg Trainer ZBLS", "U2 F' U' F U R U' R'", "R U R' F U2 r U r' U2 F'", "R U R' U R U' R' d' r' F r"],
        "lib-zbls-36-04": ["Alg Trainer ZBLS", "U2 R' F R F' r U' r' U' r U r'"],
        "lib-zbls-36-05": ["Alg Trainer ZBLS", "U2 R' F R F' U2 R U R'", "R U R2 U' R F' R' U R F"],
        "lib-zbls-36-06": ["Alg Trainer ZBLS", "F' U2 r' F2 r2 U' r' F U' F", "R' F' r U2 r' F2 R2 U2 R' U' F", "R2 D R' U2 R r' U' r D' R' U R'", "U2 R2 D r' U' r D' R2 U' R U R'"],
        "lib-zbls-36-07": ["Alg Trainer ZBLS", "F' U' F R U R' U' R U R'", "R U R U R' U' R' F R F' R'"],
        "lib-zbls-36-08": ["Alg Trainer ZBLS", "R U M' U2 f R f' U2 r'", "U F' U' F2 U R U' R2 F' R", "R' F2 D' F' D R U R U' R2 F' R", "R U R2 D' r U r' D R U' R U R'", "R U R2 D' r U' r' D R U R U R'"],
        "lib-zbls-37-01": ["Alg Trainer ZBLS", "R U' R' B' R' U' R2 U R' B", "U' R' F R F' R' U2 R2 U R2 U R", "U R2 U R' U' R' U2 r U R U' r' R'", "U' R' F R F' R U' R' U R U' R' U2 R U' R'"],
        "lib-zbls-37-02": ["Alg Trainer ZBLS", "R' F R F' U F' U2 F U' R U R'", "R U' R' U R' F R F2 U2 F R U R'", "R' F R F2 U' F U' R U R' U' R U R'", "U' r U' r' R U R' U r U' r' R U R'"],
        "lib-zbls-38-01": ["Alg Trainer ZBLS", "R2 U2 R' U' R U' R' U2 R'"],
        "lib-zbls-38-02": ["Alg Trainer ZBLS", "F R' F' R2 U2 R' U' R U R'"],
        "lib-zbls-38-03": ["Alg Trainer ZBLS", "R' F R U R U' R2 F' R U' R U2 R'", "U R U' R' U' R U R' U R' F R F'"],
        "lib-zbls-38-04": ["Alg Trainer ZBLS", "R U2 B2 r' U' r B' R2 F R F'", "M' U R U' R' U' R U' r' U2 r U' r'", "R U' R' U2 R2 D r' U' r D' R' U' R'", "R U' R' U' r U' r' U2 r U r' R U2 R'"],
        "lib-zbls-39-01": ["Alg Trainer ZBLS", "R U2 R' U R U' R' U R U R'"],
        "lib-zbls-39-02": ["Alg Trainer ZBLS", "R U' R' U R U2 R2 F R F'"],
        "lib-zbls-39-03": ["Alg Trainer ZBLS", "R U2 R' U R' F R2 U R' U' R' F' R"],
        "lib-zbls-39-04": ["Alg Trainer ZBLS", "R U2 R' r U' r' U M' U2 R U r'", "r' U' R2 U' R2 U2 r F' r' F2 r F", "R U R D r' U r D' R2 U2 R U R'"],
        "lib-zbls-40-01": ["Alg Trainer ZBLS", "F2 r U r' F U2 R U R'", "U R U' R' F R U R' U' F' R U' R'"],
        "lib-zbls-40-02": ["Alg Trainer ZBLS", "r U' r' U2 r U r' R U R'", "R' F R D R U R U' R2 D' F'"],
        "lib-zbls-41-01": ["Alg Trainer ZBLS", "R U R' U' R U' R' U2 F' U' F", "U' R U R' F U R U' R' F' R U R'"],
        "lib-zbls-41-02": ["Alg Trainer ZBLS", "R U' M' U' r' U2 r U r'"],
        "lib-zbll-t1-01": ["AlgDB ZBLL", "U r' F' r U' r' F2 r R U R' U R U2 R'", "U' L' U' L U' L' U2 L R U R' U R U2 R'", "U' R U R' U R U2 R' L' U' L U' L' U2 L", "U' R U R' U R U2 R' U2 R' U' R U' R' U2 R"],
        "lib-zbll-t1-02": ["AlgDB ZBLL", "x' U' R' D R U R2 U2 R D' R' U2 R2 x", "U2 R' U2 R2 U' R U' R U' R U' R' U2 R2 U R2", "R' U R U2 R' U' R U' R U R' U' R' U' R U R U' R'"],
        "lib-zbll-t1-03": ["AlgDB ZBLL", "U2 R' U2 R U R' U R2 U2 R' U' R U' R'"],
        "lib-zbll-t1-04": ["AlgDB ZBLL", "R U2 R' U' R U' R2 U2 R U R' U R"],
        "lib-zbll-t1-05": ["AlgDB ZBLL", "R' U R U2 R' U' R U2 R' U' R U' R' U R", "U' R U R' U R U2 R' U' R U2 R' U' R U' R'"],
        "lib-zbll-t1-06": ["AlgDB ZBLL", "L U' L' U2 L U L' U2 L U L' U L U' L'", "U L' U' L U' L' U2 L U' R' U2 R U R' U R", "U' R' U' R U' R' U2 R U R' U2 R U R' U R", "U2 R U' R' U2 R U R' U2 R U R' U R U' R'"],
        "lib-zbll-t1-07": ["AlgDB ZBLL", "R' U R2 U R' U R' U' R U' R' U' R U R U' R'"],
        "lib-zbll-t1-08": ["AlgDB ZBLL", "U' R U R' U R U' R' U R' U' R2 U' R2 U2 R"],
        "lib-zbll-t1-09": ["AlgDB ZBLL", "R U2 R2 U R' U2 R2 U R U' R U' R U' R2", "U2 R' U2 R U R' U R U' R' U' R U' R' U2 R"],
        "lib-zbll-t1-10": ["AlgDB ZBLL", "R U2 R' U' R U' R' U R U R'U R U2 R'"],
        "lib-zbll-t1-11": ["AlgDB ZBLL", "L' U L2 F' L' F r' F U' F U F r", "U' R' U' R2 U R2 U R2 U2 R' U R' U R"],
        "lib-zbll-t1-12": ["AlgDB ZBLL", "R U' R2 F R F' R U' y R U' R' U' F'", "L' U2 L R U2 R' U L' U L U R U' R'", "U' R U R2 U' R2 U' R2 U2 R U' R U' R'"],
        "lib-zbll-t2-01": ["AlgDB ZBLL", "R' U L U R U2 L' U2 R' U2 R U' L U2 L'", "U R U R' U R U R2 D' r U2 r' D R2 U R'", "U R U R' U' R' U R D R' U' R2 D' R D R2 D' R", "U2 R U R' F' R U R' U' R' F R U' R' F R U R U' R' F'"],
        "lib-zbll-t2-02": ["AlgDB ZBLL", "U R' U' R U' R' U' R2 D r' U2 r D' R2 U' R"],
        "lib-zbll-t2-03": ["AlgDB ZBLL", "U2 R U' R2 D' r U2 r' D R2 U R'"],
        "lib-zbll-t2-04": ["AlgDB ZBLL", "R' U R2 D r' U2 r D' R2 U' R", "U R' U' R U R2 D' R U2 R' D R2 U' R' U R"],
        "lib-zbll-t2-05": ["AlgDB ZBLL", "R' U' R U2 R D R' U' R D' R2 U R U' R' U R"],
        "lib-zbll-t2-06": ["AlgDB ZBLL", "U' R U2 R' U' R U r' F r U2 R' r' F r"],
        "lib-zbll-t2-07": ["AlgDB ZBLL", "R' U' R U R2 D' R U2 R' D R2 U2 R' U2 R"],
        "lib-zbll-t2-08": ["AlgDB ZBLL", "U' R2 U' R U F' U2 R' U2 R F U' R", "U L' U' L R U2 L' U' L U' R' U R U2 R'", "U R U R' U' R U R2 D' R U' R' D R U2 R U' R'"],
        "lib-zbll-t2-09": ["AlgDB ZBLL", "U R' D' R U' R' D R U' R U' R' U R U' R' U' R U R'"],
        "lib-zbll-t2-10": ["AlgDB ZBLL", "R U' R' U R U R' U' R U R' U R' D' R U R' D R"],
        "lib-zbll-t2-11": ["AlgDB ZBLL", "U R U R D R' U R D' R' U L' U R' U' L"],
        "lib-zbll-t2-12": ["AlgDB ZBLL", "U' R U2 R U2 R2 U' R' B' R' U' R' U R B R2", "U' R' U2 R' U2 R2 U R F R U R U' R' F' R2", "U2 R2 F R U R' U' R' F' R' U' R2 U2 R U2 R", "R U R' U R U' R' U R L' U L U2 R' U' L' U2 L"],
        "lib-zbll-t3-01": ["AlgDB ZBLL", "R' U L' U' R L U2 L' U' L", "R' U R U2 L' R' U R U' L", "z' U' L D' L' U D z U2 L' U' L", "R' U r U2 R2 F R F' R U2 M"],
        "lib-zbll-t3-02": ["AlgDB ZBLL", "R' U2 R U R2 F R U R U' R' F' R"],
        "lib-zbll-t3-03": ["AlgDB ZBLL", "R U R' U' R' U L' U2 R U' R' U2 L R2 U' R'", "U2 R' U' R2 U R' F' R U R' U' R' F R2 U' R' U' R' U R"],
        "lib-zbll-t3-04": ["AlgDB ZBLL", "r' U r' U2 l U' R' F2 r2 U' x", "U2 r U' r U2 R' F R U2 r2 F", "U' R U2 R U2 F2 R F2 L' U2 L U2 R2", "U' F B' R U R' U' R' F R2 U' R' U' R U R' F2 B"],
        "lib-zbll-t3-05": ["AlgDB ZBLL", "R U R' y' R' U' R U R2 F R F' R", "U R' F R' F' R2 U' R' U' F' U' F R", "U' R' U' R' D' R U R' D R U2 R U R' U R", "R U2 R' U' R' F R2 U' R' U' R U R' F' R U' R'"],
        "lib-zbll-t3-06": ["AlgDB ZBLL", "L' R U R U' L U R2 U R U2 R'", "R' U' R y R U R' U' R l U' R' U l'", "U R U R2 F R F' R U' R' F' U F", "U' R U R D R' U' R D' R' U2 R' U' R U' R'"],
        "lib-zbll-t3-07": ["AlgDB ZBLL", "U L' U2 R U2 R' U2 L U R U R' U' R U' R'"],
        "lib-zbll-t3-08": ["AlgDB ZBLL", "F U' R' U2 R U F' R' U' R U R' U R", "U2 r' F' r U r' F r2 U2 r' U F2 U' r U2 r'", "R' D' R U R' D R U R U' R' U R U' R' U' R U R'"],
        "lib-zbll-t3-09": ["AlgDB ZBLL", "U2 R' U' R U' R' U R F U' R' U2 R U F'", "R U R' D R2 U' R2 U' R2 U2 R2 U' D' R U' R'", "U2 R' U' R U' R' U R U L U2 R' U2 R U2 L'", "R U' R' U R U R' U' R U R' U' R' D' R U' R' D R"],
        "lib-zbll-t3-10": ["AlgDB ZBLL", "R' F R U2 M' U L' U' l y' U' R U' R'", "R U R' U R U' R' B' U R U2 R' U' B", "R U R' U R U' R' U' L' U2 R U2 R' U2 L"],
        "lib-zbll-t3-11": ["AlgDB ZBLL", "R B L U2 L' U L U2 L2 B L B2 R'", "r' U2 R U R' l' U2 R U R' U2 l U r", "R2 U R U' R2 U R U2 L' R U R U' R2 r x'", "R' U2 R U R' U R F U R U2 R' U R U R' F'"],
        "lib-zbll-t3-12": ["AlgDB ZBLL", "r' U' l' U2 R U' R' U2 l R U' R' U2 r"],
        "lib-zbll-t4-01": ["AlgDB ZBLL", "U' l' U2 R' D2 R U2 R' D2 R2 x'", "U R U2 R' F2 R U2 R' U2 R' F2 R", "z R' U' R' F' r U R2 U' r' F R' U", "U2 R U2 R' U2 R' F' R U2 R U2 R' F"],
        "lib-zbll-t4-02": ["AlgDB ZBLL", "U' l U2 R D2 R' U2 R D2 R2 x", "U' L' U2 L F2 L' U2 L U2 L F2 L'", "R' U2 R U' R' F R U R' U' R' F' R U' R", "U' R' F R F' R' F R F' R' F R F' R U R' U' R U R' U' R U R'"],
        "lib-zbll-t4-03": ["AlgDB ZBLL", "R' U2 R' D' R U2 R' D R' U R' U R U2 R'", "U2 R U' R U D' R U' R' D U2 R2 U' R2 U' R'", "U' R U R2 D' R U2 R' D R U2 R U R' U' R U' R'"],
        "lib-zbll-t4-04": ["AlgDB ZBLL", "U' R' F2 R U' R2 F2 R2 U' R' U2 R' F2 R2", "R' U R' U' D R' U R D' U2 R2 U R2 U R", "U2 R U2 R D R' U2 R D' R U' R U' R' U2 R"],
        "lib-zbll-t4-05": ["AlgDB ZBLL", "R' D' R U R' D R U2 R U2 R' U R U R'", "U R U R D R' U' R D' R' U R' U R U2 R'"],
        "lib-zbll-t4-06": ["AlgDB ZBLL", "U R' U' y' R' U l U l' U L y' R U R' U' S z'", "U R' U' R' D' R U R' D R U' R U' R' U2 R", "U2 R D R' U' R D' R' U2 R' U2 R U' R' U' R"],
        "lib-zbll-t4-07": ["AlgDB ZBLL", "L' U' L U' R U2 R' U' R U2 L' U M' x'", "x' M' U' R' U L' U' R U' R U R' U R", "R' U R2 D R' U R D' R' U R' U' R U' R' U' R", "R' U2 R U R' U R U' R U R D R' U' R D' R2"],
        "lib-zbll-t4-08": ["AlgDB ZBLL", "U2 R U' R2 D' R U' R' D R U' R U R' U R U R'"],
        "lib-zbll-t4-09": ["AlgDB ZBLL", "U R' U' R U' F U' R' U R U F' R' U R", "U R' U' R U' F U' R' U R U x' D' R' F R x", "U' L' U' L R U2 L' U L U2 R' U' L' U L"],
        "lib-zbll-t4-10": ["AlgDB ZBLL", "R' D' R U R' D R2 U R' U2 R U' R' U' R U' R'"],
        "lib-zbll-t4-11": ["AlgDB ZBLL", "U2 F R U R' U' R U' R' U' R U R' F'"],
        "lib-zbll-t4-12": ["AlgDB ZBLL", "U' R U2 x U R' U R2 U' R' U R' U2 x' U2 R'", "U' R U2 F U R2 U' R' U R' U' R' F' U2 R'", "U2 R U2 R2 U' R2 U' R' U2 R' U R L' U R' U' R L", "U' R U R' U2 R U' R' U2 R U' R2 F' R U R U' R' F"],
        "lib-zbll-t5-01": ["AlgDB ZBLL", "R U R D R' U' R D' R2", "U' r U R' U' r' F R F'", "R' F' R U R' U' R' F R U R", "U' R U R' U' L' U R U' R' L"],
        "lib-zbll-t5-02": ["AlgDB ZBLL", "U' R U2 R' U2 R' F R U R U' R' F'", "U R' U' R U2 R' F R U R' U' R' F' R U' R"],
        "lib-zbll-t5-03": ["AlgDB ZBLL", "L2 F2 L' U2 L' U2 L F2 L' U L U' L'", "U2 R' U' R U D' R U' R U R U' R2 D", "U2 R2 B2 R' U2 R' U2 R B2 R' U R U' R'", "U L R U' R' U L' R U R' U R U R' U' R U' R'"],
        "lib-zbll-t5-04": ["AlgDB ZBLL", "U' R' D' R U R' D R2 U' R' U R U R' U' R U R'"],
        "lib-zbll-t5-05": ["AlgDB ZBLL", "U' F' U' r' F2 r U' r' F' r F"],
        "lib-zbll-t5-06": ["AlgDB ZBLL", "U' R U R' U' R U' M' x' U' R U R' L'", "U2 x' D R U' R' U R' U' D R' U R D2 x", "U' R U R' U' R U' R' L U' R U R' L'"],
        "lib-zbll-t5-07": ["AlgDB ZBLL", "U R U R' U R U L U R' L' U2 L U L'", "U R U R' U R U R' U2 L R U' R' U L'", "U' L U L' U L U R U L' R' U2 R U R'"],
        "lib-zbll-t5-08": ["AlgDB ZBLL", "R' U' R U' R2 F' R U R U' R' F U R U' R' U2 R"],
        "lib-zbll-t5-09": ["AlgDB ZBLL", "R' U' y' R U l' D l U R' U' R U' R'", "U2 R L' U R' U' L U R U R' U' R U' R'", "U R' U' R U R' U' R2 D R' U2 R D' R' U R' U R"],
        "lib-zbll-t5-10": ["AlgDB ZBLL", "U2 R U2 R' B' U R U' R' U' B R U' R'", "U2 R' U2 D R' U R' U' R' U R2 U D' R", "U' R U2 R2 D R' U' R D' U R U' R2 U' R'", "U2 R U R D R' U2 R D' R' U' R' U R U' R' U' R U' R'"],
        "lib-zbll-t5-11": ["AlgDB ZBLL", "U2 F R U R' U' R' F' U2 R U R U' R2 U2 R", "U2 R2 U2 R U' R' U R' U2 R' U' L U' R' U L'"],
        "lib-zbll-t5-12": ["AlgDB ZBLL", "U L U' R' y' R2 U' R2 U R2 S z'", "U' R U' R' U' R U R D R' U2 R D' R' U' R'"],
        "lib-zbll-t6-01": ["AlgDB ZBLL", "x' U' R' D R U R' D' R x"],
        "lib-zbll-t6-02": ["AlgDB ZBLL", "U L' U2 L U2 L F' L' U' L' U L F", "U R U R' U' R' F' R U2 R U2 R' F", "U r' F2 r U2 r U' r' U' r' F r F"],
        "lib-zbll-t6-03": ["AlgDB ZBLL", "L' U' L' D' L U' r' R U2 R' B L2", "R U R' U' D R' U R' U' R' U R2 D'", "R2 F2 R U2 R U2 R' F2 R U' R' U R", "R U R' U' R' U R' U' D R' U R D' R"],
        "lib-zbll-t6-04": ["AlgDB ZBLL", "U' R D R' U' R D' R2 U R U' R' U' R U R' U' R"],
        "lib-zbll-t6-05": ["AlgDB ZBLL", "L U2 R' U2 R U2 L' U' R' U R", "U F U R U2 R' U R U R' F'"],
        "lib-zbll-t6-06": ["AlgDB ZBLL", "R U R' U' R U' R' U' F R U R' U' R' F' R"],
        "lib-zbll-t6-07": ["AlgDB ZBLL", "U R' U' R U' R' U' L' U' L R U2 L' U' L", "U R' U' R U' R' U' R U2 L' R' U R U' L", "U' L' U' L U' L' U' L U2 R' L' U L U' R", "U' R' U2 R' U' D R' U' R D' R U R U R2"],
        "lib-zbll-t6-08": ["AlgDB ZBLL", "U F R U R' U' R U R' U' F' R U R' U' R' F R F'"],
        "lib-zbll-t6-09": ["AlgDB ZBLL", "x' M' U' R U L' U' R' U' R U R' U R", "L R' U' R U L' U' R' U' R U R' U R", "L U' R' U L' U R U R' U' R U R' U R", "U R U R' U' R U R2 D' R U2 R' D R U' R U' R'"],
        "lib-zbll-t6-10": ["AlgDB ZBLL", "R U2 D' R U' R U R U' R2 D U' R'", "R' U2 R F U' R' U R U F' R' U R", "R' U2 R2 D' R U R' D U' R' U R2 U R"],
        "lib-zbll-t6-11": ["AlgDB ZBLL", "R2 U2 R' U R U' R U2 R U L' U R U' L", "U R' U2 R2 U R' U' R' U2 F' R U2 R U2 R' F", "U2 F' L' U' L U L F U2 L' U' L' U L2 U2 L'"],
        "lib-zbll-t6-12": ["AlgDB ZBLL", "U r' F R U2 F U2 F' U2 M'", "U' R' U L y' R2 U R2 U' R2 S z'", "U' R' U R U R' U' R' D' R U2 R' D R U R"],
        "lib-zbll-u1-01": ["AlgDB ZBLL", "U R U2 R' U' R U' R' L' U2 L U L' U L", "U R' U2 R U R' U R L U2 L' U' L U' L'", "U R U2 R' U' R U' R' U2 R' U2 R U R' U R", "U r' U2 R U R' U r U2 r U2 R' U' R U' r'"],
        "lib-zbll-u1-02": ["AlgDB ZBLL", "x' R2 D2 R' U' R D2 R2 D R U R' D' x", "R U R' U' R U' R U2 R2 U' R U R' U' R2 U' R2", "R U R' U' R' U R U R U' R' U R' U R U2 R' U' R"],
        "lib-zbll-u1-03": ["AlgDB ZBLL", "R' U' R U' R' U2 R2 U R' U R U2 R'", "U2 L' U' L U' L' U2 L2 U L' U L U2 L'"],
        "lib-zbll-u1-04": ["AlgDB ZBLL", "U2 R U R' U R U2 R2 U' R U' R' U2 R"],
        "lib-zbll-u1-05": ["AlgDB ZBLL", "R' U' R U' R' U2 R U' R' U2 R U R' U R", "U' R U R' U' R U' R' U2 R U' R' U2 R U R'", "U2 L' U' L U' L' U2 L U' L' U2 L U L' U L"],
        "lib-zbll-u1-06": ["AlgDB ZBLL", "U' R' U' R U R' U R U2 R' U R U2 R' U' R", "U2 R U R' U R U2 R' U R U2 R' U' R U' R'"],
        "lib-zbll-u1-07": ["AlgDB ZBLL", "U R U2 R2 U' R2 U' R' U R' U' R U R' U R"],
        "lib-zbll-u1-08": ["AlgDB ZBLL", "U R' U' F R' F' R2 U' R' U F' U F R", "U R' U2 R2 U R2 U R U' R U R' U' R U' R'"],
        "lib-zbll-u1-09": ["AlgDB ZBLL", "U R' U2 R U R' U R U R' U' R U' R' U2 R"],
        "lib-zbll-u1-10": ["AlgDB ZBLL", "U R U2 R' U' R U' R' U' R U R' U R U2 R'"],
        "lib-zbll-u1-11": ["AlgDB ZBLL", "R' U' R U' R U2 R2 U' R2 U' R2 U R"],
        "lib-zbll-u1-12": ["AlgDB ZBLL", "U2 R U R' U R' U2 R2 U R2 U R2 U' R'"],
        "lib-zbll-u2-01": ["AlgDB ZBLL", "U2 R' U' R U' F U' R' U R U R' U R U' F'"],
        "lib-zbll-u2-02": ["AlgDB ZBLL", "R U R' U L' U R U' M' x' U' R U' R'", "F R U R' U' x z' R2 U' R U' R' U2 R U' r' R"],
        "lib-zbll-u2-03": ["AlgDB ZBLL", "U L U2 L' R' U L U' L' R U' L U' L'", "U R U R' U R L' U R' U' R L U2 R'", "U' R U2 R2 F R F' M' U' R U' R' U M", "U' r U2 R2 F R F' U2 r' R U R U' R'"],
        "lib-zbll-u2-04": ["AlgDB ZBLL", "U R U L' R' U2 R U M' x' z R U' R U z'", "U R U R' L' U2 R U R' L U L' U L", "U' R' U2 R F U' R' U R U R' U R U' F'"],
        "lib-zbll-u2-05": ["AlgDB ZBLL", "U2 R2 D R' U' R D' R' U' R' U R U R'"],
        "lib-zbll-u2-06": ["AlgDB ZBLL", "R' U2 R F U' R' U' R U F'", "U2 L' U2 L U R U2 L' U' L U2 R'", "R2 D' R U R' D R U R U' R' U' R"],
        "lib-zbll-u2-07": ["AlgDB ZBLL", "R' D R2 U' R' U' R U2 R2 D' R", "R U' R' U' R U R D R' U R D' R2"],
        "lib-zbll-u2-08": ["AlgDB ZBLL", "L U2 R' U R U2 L' U' R' U2 R", "U' F U' R' U R U F' R' U2 R", "U2 R U2 L' U L U2 R' U' L' U2 L", "U2 R' U R U R' U' R' D' R U' R' D R2"],
        "lib-zbll-u2-09": ["AlgDB ZBLL", "M U' M' F R U R' U' F' M U M'", "U F R U R' U' F' R' F R2 F' U2 F' U2 F R'", "R U R2 U' R2 U R U2 R' U' D R' U' R D' U2 R", "U R' L' U2 L U2 R U' L' U R' U R2 U' L U R'"],
        "lib-zbll-u2-10": ["AlgDB ZBLL", "R U' L' U R2 U' R U' L U R' U2 L' U2 L R", "U' F R U R' U' R U R' U' F' U' R' F' U' F U R", "U2 R' U' R U' R' U2 R F U' R' U R U F' R' U2 R", "U2 R' U' R2 U R2 U' R' U2 R U D' R U R' U2 D R'"],
        "lib-zbll-u2-11": ["AlgDB ZBLL", "x' R U2 l' L' U2 L2 U R D L2 D' R' U L", "F R U' R' U' R U2 R' U' R U' R' U' R U2 R' U' F'"],
        "lib-zbll-u2-12": ["AlgDB ZBLL", "U r' U' R' F R U r F R U' R' F'"],
        "lib-zbll-u3-01": ["AlgDB ZBLL", "R D' R2 U R2 U' R2 D R2 U' R2 U R2 U R'", "R U' R2 U' R2 U R' F' R U R2 U' R' F R2", "U' L U2 z' U' L2 U L' z L' U L U R' U L' U2 R", "R' F R U' R' U' R U R' F' R U R' U' R' F R F' R"],
        "lib-zbll-u3-02": ["AlgDB ZBLL", "U2 R' U R U' x' U L' U L U2 R U' R' U x", "U' F R2 U' R2 U' R2 U R' F' R U R2 U' R' F R F'", "U' F2 R U' R' U' R U R' F' R U R' U' R' F R F2"],
        "lib-zbll-u3-03": ["AlgDB ZBLL", "R U' R' U R U' L U r' F U2 R U2 R2 x"],
        "lib-zbll-u3-04": ["AlgDB ZBLL", "D R' U' R D' F2 R2 U' r U2 r' U R2 F2", "L U R' U L' U2 R U' R' L U L' U2 R", "U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R' U2 R", "U F' R U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R' F"],
        "lib-zbll-u3-05": ["AlgDB ZBLL", "U R U' L U L' U R' U' l U2 R U2 R2 x", "F L' U L' F L U' L' F U F U' F2 L2 F'"],
        "lib-zbll-u3-06": ["AlgDB ZBLL", "U R' U L' U' L U' R U l' U2 R' U2 R2 x'"],
        "lib-zbll-u3-07": ["AlgDB ZBLL", "R' L U L2 U2 R U' R' U2 R L2 U2 L'", "U2 R U R' F R2 U R' D R2 D' R U' R2 F'", "F R U R U2 R' U' R U' R' U2 R' U2 R U' R' U' F'", "U' R2 D R' U2 R D' R' U2 R' U' R U2 R' U' R U' R'"],
        "lib-zbll-u3-08": ["AlgDB ZBLL", "L R' U' R2 U2 L' U L U2 L' R2 U2 R", "U' r U R' U' r' F R2 U' R' U' R U2 R' U' F'", "U2 R' U2 R' D' R U2 R' D R2 U' R U2 R' U' R U' R'"],
        "lib-zbll-u3-09": ["AlgDB ZBLL", "U' R' U2 R' U' F' U F R2 U' R' F R' F' R2", "U F U R U2 R' U R U R2 F' r U R U' r'", "R U R' U R U2 R' U R2 D' R U2 R' D R U2 R"],
        "lib-zbll-u3-10": ["AlgDB ZBLL", "U' R U2 R2 L' U2 L U L' U2 R2 U' M' x'", "U2 F R2 U R' D R2 D' R U' R2 F' R U' R'", "U R U R' U R U2 R' U R U2 R D R' U2 R D' R2", "U' R U2 R' U2 R' F R U R U2 R' U' R U2 R' U' F'"],
        "lib-zbll-u3-11": ["AlgDB ZBLL", "U' R' U' R F R2 D' R U R' D R2 U' F'", "U' R' U' R U L U' R2 D' R U R' D R2 L'", "U2 R2 L' D R' U R D' R2 U' L U R U' R'", "U' R' U' R F R' U R U' R' F' r U R U' r'"],
        "lib-zbll-u3-12": ["AlgDB ZBLL", "R2 L D' R U' R' D R2 U L' U' R' U R", "U' F U R2 D' R U' R' D R2 F' R' U R", "U' R U R' B' R2 D R' U' R D' R2 U B", "U' r U R' U' r' F R U R' U' R F' R' U R"],
        "lib-zbll-u4-01": ["AlgDB ZBLL", "x R2 U2 R' D2 R U2 R' D2 R' x'"],
        "lib-zbll-u4-02": ["AlgDB ZBLL", "U2 x R2 D2 R U2 R' D2 R U2 l"],
        "lib-zbll-u4-03": ["AlgDB ZBLL", "U2 L2 F2 L' U2 L' U' L2 F2 L2 U' L F2 L'", "U' R U2 R' U' R U' R D' R U2 R' D R U2 R", "R U R' U R U' R' U2 R' D' R U2 R' D R2 U' R'"],
        "lib-zbll-u4-04": ["AlgDB ZBLL", "U2 R2 F2 R U2 R U R2 F2 R2 U R' F2 R", "U' R' U2 R U R' U R' D R' U2 R D' R' U2 R'", "U2 R U R' U' R' U' F U R2 U' R2 F' R U R U' R'"],
        "lib-zbll-u4-05": ["AlgDB ZBLL", "U L U2 L' U2 R U' R' U2 L U' L' U R U' R'", "U' R U' R' U' R U' R' U R' D' R U R' D R2 U R'"],
        "lib-zbll-u4-06": ["AlgDB ZBLL", "U L' U2 L U2 R' U R U2 L' U L U' R' U R", "U' R' U2 R U2 L' U L U2 R' U R U' L' U L", "U' R' U R U R' U R U' R D R' U' R D' R2 U' R"],
        "lib-zbll-u4-07": ["AlgDB ZBLL", "L' F' U L U L' U2 L U L' F L", "R' U2 R U R' U R' D' R U' R' D R U R"],
        "lib-zbll-u4-08": ["AlgDB ZBLL", "R U' R' U' R U2 R' U2 R' D' R U' R' D R"],
        "lib-zbll-u4-09": ["AlgDB ZBLL", "R' U' R U2 R' F' R U R' U' R' F R2 U2 R' U R"],
        "lib-zbll-u4-10": ["AlgDB ZBLL", "U2 R U R' U R U R' U2 R U' R2 D' R U' R' D R"],
        "lib-zbll-u4-11": ["AlgDB ZBLL", "F R U' R' U R U R' U R U' R' F'"],
        "lib-zbll-u4-12": ["AlgDB ZBLL", "U R U2 x U2 R U' R U R2 U' R U' x' U2 R'", "U2 R U' R2 F R U R U' R2 F' R U' F' U F", "R' L' U R U' R' L U' R U2 R U R2 U R2 U2 R'", "U F' R U R' U' R' F R2 U R' U2 R U R' U2 R U' R'"],
        "lib-zbll-u5-01": ["AlgDB ZBLL", "R2 D' L F2 L' D R U2 R", "R2 D' r U2 r' D R U2 R"],
        "lib-zbll-u5-02": ["AlgDB ZBLL", "R2 D' R U2 R' D R U2 R"],
        "lib-zbll-u5-03": ["AlgDB ZBLL", "R U' R' D R' U' R D' R2 U R' U' R' U2 R'", "R' F R U' R' F R U R' F R U' R' F2 R y' R U R'"],
        "lib-zbll-u5-04": ["AlgDB ZBLL", "U2 R U R' U R U2 R2 U z U R' D R U' z'"],
        "lib-zbll-u5-05": ["AlgDB ZBLL", "U R2 D' R U' R' D R2 U' R' U2 R", "U' L2 D' L U' L' D L2 U' L' U2 L"],
        "lib-zbll-u5-06": ["AlgDB ZBLL", "U' R' U R U R' U2 R U2 y R U' R' U2 R U' R'"],
        "lib-zbll-u5-07": ["AlgDB ZBLL", "U' R2 D R' U R D' R2 U' R U' R' U2 R U' R' U2 R U R'"],
        "lib-zbll-u5-08": ["AlgDB ZBLL", "U R U L' U R' U' L U' R U R' U R U' R'"],
        "lib-zbll-u5-09": ["AlgDB ZBLL", "U L' U2 L2 D L' U2 L D' L2 U L U2 L' U2 L", "U R' U R U2 L' R U' L U R2 U2 L' U2 L R", "U' R' U2 R2 D R' U2 R D' R2 U R U2 R' U2 R"],
        "lib-zbll-u5-10": ["AlgDB ZBLL", "U' R U R' U2 F2 R U2 R' U2 R' F2 R2 U R'", "U R2 U' R2 U' R U2 D' R U' R' U' D R U R2", "U' R U R' U L' U R U2 L U2 R' U L' U2 L", "U F R U' R' U' R U2 R' U' F' U R' U' R U' R' U2 R"],
        "lib-zbll-u5-11": ["AlgDB ZBLL", "R' U L U' R U L' R U R' U R U2 R'", "U' R' U2 R' D' R U2 R' D R U2 R U R' U R"],
        "lib-zbll-u5-12": ["AlgDB ZBLL", "U' F R U R U' R y R U R' U F U2 F L'", "R2 F2 R2 U R2 F2 R2 U' R2 U' R F2 R' U R F2 R", "U' R' U R U' R' U' R U2 R D R' U' R D' R2 U' R", "U L' U L U' L' U' L U L' U' L U L' U' R' U L U' R"],
        "lib-zbll-u6-01": ["AlgDB ZBLL", "L2 D l' U2 l D' L' U2 L'", "L2 D R' F2 R D' L' U2 L'", "U2 R2 D r' U2 r D' R' U2 R'", "R' U2 R U R2 F' R U R U' R' F R"],
        "lib-zbll-u6-02": ["AlgDB ZBLL", "U2 R2 D R' U2 R D' R' U2 R'"],
        "lib-zbll-u6-03": ["AlgDB ZBLL", "R' U' R U' R' U2 R2 U' L' U R' U' L", "U2 R' U R D' R U R' D R2 U' R U R U2 R", "R' U' R U R U R' U' R' U F R U R U' R' F'"],
        "lib-zbll-u6-04": ["AlgDB ZBLL", "R' U' R U' R' U2 R2 U' L' U R' U' L", "R U' R' U' R U2 R' U' R' D' R U2 R' D R"],
        "lib-zbll-u6-05": ["AlgDB ZBLL", "U R U R2 D' R U R' D R2 U2 R'"],
        "lib-zbll-u6-06": ["AlgDB ZBLL", "U' R U' R' U' R U2 R' U2 y' R' U R U2 R' U R"],
        "lib-zbll-u6-07": ["AlgDB ZBLL", "U R2 U F' R2 U' R2 U' R2 U2 R2 U' F U' R2", "U R' U R' U' D' R U' R' U2 R U' R' D R U' R", "U' R2 D' R U' R' D R2 U R' U R U2 R' U R U2 R' U' R"],
        "lib-zbll-u6-08": ["AlgDB ZBLL", "R D' R' U R2 D' r' u2 l' U' R2 U' r2", "U R' U' L U' R U L' U R' U' R U' R' U R", "U2 R2 F2 R2 U R U2 R' U' R U R F2 R' U2 R'"],
        "lib-zbll-u6-09": ["AlgDB ZBLL", "U' R' U' R U R' U R U2 F R' U R U' F' R' U2 R"],
        "lib-zbll-u6-10": ["AlgDB ZBLL", "U R U R' U R U' R' U R U' R' U' L' U R U' R' L"],
        "lib-zbll-u6-11": ["AlgDB ZBLL", "L U' R' U L' U L U2 L' U' L U' L' R", "U2 R U' L' U R' U' L R' U' R U' R' U2 R", "U' R U2 R D R' U2 R D' R' U2 R' U' R U' R'"],
        "lib-zbll-u6-12": ["AlgDB ZBLL", "R F2 U' R2 U' R U2 R' U' R U' R U F2 R'", "U F' L' U' L' U L' y' L' U' L U' F' U2 F' R", "U' R U' R' U R U R' U2 R' D' R U R' D R2 U R'", "U' R U' R' U R U R' U' R U R' U' R U L U' R' U L'"],
        "lib-zbll-l1-01": ["AlgDB ZBLL", "R U2 R' U2 R' U' R U R U' R' U2 R' U2 R"],
        "lib-zbll-l1-02": ["AlgDB ZBLL", "R U R' U R U' R' U R U' R' U R U2 R'"],
        "lib-zbll-l1-03": ["AlgDB ZBLL", "U2 R U2 R' U' R U' R' U2 R U R' U R U2 R'"],
        "lib-zbll-l1-04": ["AlgDB ZBLL", "U2 R U R' U R U2 R' U2 R U2 R' U' R U' R'"],
        "lib-zbll-l1-05": ["AlgDB ZBLL", "R2 U R' U R' U' R U' R' U' R U R U' R2"],
        "lib-zbll-l1-06": ["AlgDB ZBLL", "U' R2 U' R U' R U R' U R U R' U' R' U R2"],
        "lib-zbll-l1-07": ["AlgDB ZBLL", "U R' U2 R U R' U R U' R U2 R' U' R U' R'"],
        "lib-zbll-l1-08": ["AlgDB ZBLL", "U2 R U2 R' U' R U' R' U R' U2 R U R' U R"],
        "lib-zbll-l1-09": ["AlgDB ZBLL", "U R2 U R' U' R' U R U R' U R U' R U' R2"],
        "lib-zbll-l1-10": ["AlgDB ZBLL", "U2 R2 U' R U R U' R' U' R U' R' U R' U R2"],
        "lib-zbll-l1-11": ["AlgDB ZBLL", "U2 R U R' U R U2 R' U R' U' R U' R' U2 R"],
        "lib-zbll-l1-12": ["AlgDB ZBLL", "U R' U' R U' R' U2 R U' R U R' U R U2 R'"],
        "lib-zbll-l2-01": ["AlgDB ZBLL", "F R U' R' U' R U R D R' U' R D' R' U2 R' U' F'"],
        "lib-zbll-l2-02": ["AlgDB ZBLL", "U F R U R' U' R U' R' U2 R U2 R' U' F'"],
        "lib-zbll-l2-03": ["AlgDB ZBLL", "L' U2 R U' R' U2 L R U' R'"],
        "lib-zbll-l2-04": ["AlgDB ZBLL", "R' U' R U R' F' R U R' U' R' F R2"],
        "lib-zbll-l2-05": ["AlgDB ZBLL", "F R U R' U' R' F R2 U' R' U' R U R' F2"],
        "lib-zbll-l2-06": ["AlgDB ZBLL", "R' U' R U R' U' R' F R2 U' R' U' R U R' F' U R"],
        "lib-zbll-l2-07": ["AlgDB ZBLL", "U r U2 R r2 F R' F' r2 U2 r'"],
        "lib-zbll-l2-08": ["AlgDB ZBLL", "U2 r U2 r2 F R F' r2 R' U2 r'"],
        "lib-zbll-l2-09": ["AlgDB ZBLL", "U2 F R U R' U' F' r U r' U R U' R' r U' r'"],
        "lib-zbll-l2-10": ["AlgDB ZBLL", "U r U r' R U R' U' r U' r' F U R U' R' F'"],
        "lib-zbll-l2-11": ["AlgDB ZBLL", "U R U2 R' U' L' U2 R U R' L U L' U L"],
        "lib-zbll-l2-12": ["AlgDB ZBLL", "U R U R' U' R' U2 R' U D R' U' R U2 D' R"],
        "lib-zbll-l3-01": ["AlgDB ZBLL", "U' F' r U R' U' r' F R"],
        "lib-zbll-l3-02": ["AlgDB ZBLL", "R' U' R U R' F2 R U2 R' U2 R' F2 R2"],
        "lib-zbll-l3-03": ["AlgDB ZBLL", "U' F' R U2 R' U2 R' F R U R U' R'"],
        "lib-zbll-l3-04": ["AlgDB ZBLL", "U R' U R U' R' U R U R' U' R2 D R' U R D' R'"],
        "lib-zbll-l3-05": ["AlgDB ZBLL", "F R U' R' U' R U2 R' U' F'"],
        "lib-zbll-l3-06": ["AlgDB ZBLL", "U2 R' U' R U2 R' F' R U R' U' R' F R2 U R' U2 R"],
        "lib-zbll-l3-07": ["AlgDB ZBLL", "R' F R U R U' R' F' U R U R' U R U' R'"],
        "lib-zbll-l3-08": ["AlgDB ZBLL", "R' U R U2 R' L' U R U L U r' F r"],
        "lib-zbll-l3-09": ["AlgDB ZBLL", "U F R' F' R U R U' R' F U R U' R' U R U' R' F'"],
        "lib-zbll-l3-10": ["AlgDB ZBLL", "U' F' R U2 R' U2 R' F U2 R U R U' R2 U2 R"],
        "lib-zbll-l3-11": ["AlgDB ZBLL", "U2 R U R' U R' D' R U2 R' D R2 U' R' U R U' R'"],
        "lib-zbll-l3-12": ["AlgDB ZBLL", "U R' U' R' D' R U2 R' D R U R U' R' U' R"],
        "lib-zbll-l4-01": ["AlgDB ZBLL", "U2 F R' F' r U R U' r'"],
        "lib-zbll-l4-02": ["AlgDB ZBLL", "U' R U R' U' R B2 R' U2 R U2 R B2 R2"],
        "lib-zbll-l4-03": ["AlgDB ZBLL", "U2 F R U R' U' R' F' R U2 R U2 R'"],
        "lib-zbll-l4-04": ["AlgDB ZBLL", "U2 R U' R' U R U' R' U' R U R2 D' R U' R' D R"],
        "lib-zbll-l4-05": ["AlgDB ZBLL", "U F' r' F r U r' F2 r U F"],
        "lib-zbll-l4-06": ["AlgDB ZBLL", "U R U R' U R U R' U' R U R D R' U2 R D' R' U' R'"],
        "lib-zbll-l4-07": ["AlgDB ZBLL", "U L R U' R' U R L' U R' U R U' R'"],
        "lib-zbll-l4-08": ["AlgDB ZBLL", "U L U' R U R' L' U2 R U' R' U' R U' R'"],
        "lib-zbll-l4-09": ["AlgDB ZBLL", "U R' U2 R U R' U' F' R U R' U' R' F R2 U R' U R"],
        "lib-zbll-l4-10": ["AlgDB ZBLL", "U R' U2 R2 U R' U' R' U2 F R U R U' R' F'"],
        "lib-zbll-l4-11": ["AlgDB ZBLL", "U R U R' U R U' R' U' L' U R U' M' x'"],
        "lib-zbll-l4-12": ["AlgDB ZBLL", "U2 R U R D R' U2 R D' R' U' R' U R U R'"],
        "lib-zbll-l5-01": ["AlgDB ZBLL", "U R' U2 R' D' R U2 R' D R2"],
        "lib-zbll-l5-02": ["AlgDB ZBLL", "U R' U2 R' D' r U2 r' D R2"],
        "lib-zbll-l5-03": ["AlgDB ZBLL", "U2 R D R' U2 R D' R' U' R' U2 R U' R' U' R"],
        "lib-zbll-l5-04": ["AlgDB ZBLL", "U2 R U2 R U R U' R2 D R' U R D' R U R'"],
        "lib-zbll-l5-05": ["AlgDB ZBLL", "U R U R' U2 R U R' U2 y' R' U2 R U' R' U' R"],
        "lib-zbll-l5-06": ["AlgDB ZBLL", "R' U2 R U R2 D' R U R' D R2"],
        "lib-zbll-l5-07": ["AlgDB ZBLL", "U R U R' U' R U' R' U L' U R U' L U' R'"],
        "lib-zbll-l5-08": ["AlgDB ZBLL", "U R U' R' U2 R U R' U2 R U R' U R2 D R' U' R D' R2"],
        "lib-zbll-l5-09": ["AlgDB ZBLL", "U R' U2 R U2 R' U' R2 D R' U2 R D' R2 U2 R"],
        "lib-zbll-l5-10": ["AlgDB ZBLL", "U2 F' R U R' U' R' F R2 U' R' U' R U' R' U R U R'"],
        "lib-zbll-l5-11": ["AlgDB ZBLL", "R U' R2 F2 R U2 R U2 R' F2 U2 R U' R'"],
        "lib-zbll-l5-12": ["AlgDB ZBLL", "U R' U R2 D R' U R D' R' U2 R' U R U R' U' R"],
        "lib-zbll-l6-01": ["AlgDB ZBLL", "U2 R U2 R D R' U2 R D' R2"],
        "lib-zbll-l6-02": ["AlgDB ZBLL", "U R' F' R U R' U' R' F R2 U' R' U2 R"],
        "lib-zbll-l6-03": ["AlgDB ZBLL", "U' L' U R U' L U R2 U2 R U R' U R"],
        "lib-zbll-l6-04": ["AlgDB ZBLL", "U' F R U R' U' R' F' U' R U R U' R' U' R' U R"],
        "lib-zbll-l6-05": ["AlgDB ZBLL", "U2 R' U' R U2 R' U' R y U2 R U2 R' U R U R'"],
        "lib-zbll-l6-06": ["AlgDB ZBLL", "U' R U2 R' U' R2 D R' U' R D' R2"],
        "lib-zbll-l6-07": ["AlgDB ZBLL", "U2 R' U' R U R' U R U' L U' R' U L' U R"],
        "lib-zbll-l6-08": ["AlgDB ZBLL", "U2 R' U R' D' R U R' U2 R U R' D U R U' R"],
        "lib-zbll-l6-09": ["AlgDB ZBLL", "U2 R U2 R' U2 R U R2 D' R U2 R' D R2 U2 R'"],
        "lib-zbll-l6-10": ["AlgDB ZBLL", "U' R U R' U R U2 R D R' U2 R D' R' U2 R'"],
        "lib-zbll-l6-11": ["AlgDB ZBLL", "U' R' U R2 B2 R' U2 R' U2 R B2 U2 R' U R"],
        "lib-zbll-l6-12": ["AlgDB ZBLL", "U2 R U' R2 D' R U' R' D R U2 R U' R' U' R U R'"],
        "lib-zbll-pi1-01": ["AlgDB ZBLL", "R' U' R U R U2 R' U' R U' R2 U2 R", "R' U2 R2 U R' U R U2 R' U' R' U R", "R U R' U R U2 R' U' R U R' U R U2 R'"],
        "lib-zbll-pi1-02": ["AlgDB ZBLL", "U2 F U R U' R' S U R U' R' f'", "R U R' U' R' U2 R U R' U R2 U2 R'", "U2 F U R U' R' F' f U R U' R' f'", "R' U' R U' R' U2 R U R' U' R U' R' U2 R"],
        "lib-zbll-pi1-03": ["AlgDB ZBLL", "U R U R' U R U2 R2 U2 R U R' U R", "U' R' U2 R U R' U R2 U R' U R U2 R'", "R U2 R' U' R U' R' U2 R' U' R U' R' U2 R"],
        "lib-zbll-pi1-04": ["AlgDB ZBLL", "U R U2 R' U' R U' R2 U' R U' R' U2 R", "U' R' U' R U' R' U2 R2 U2 R' U' R U' R'", "R' U2 R U R' U R U2 R U R' U R U2 R'"],
        "lib-zbll-pi1-05": ["AlgDB ZBLL", "z U' R' U R U2 R' U R' U' R2 U2 R U' R' U", "U' R U2 R' U2 R U' R' U2 R U' R' U2 R U R'", "U2 R U R' U' R2 U R' U R' U' R U R U2 R2"],
        "lib-zbll-pi1-06": ["AlgDB ZBLL", "S R2 S' R' U2 R2 U' R2 U R2 U2 R'", "L U L' U' L2 U L' U L U2 L2 U' L U L'", "U R' U2 R U2 R' U R U2 R' U R U2 R' U' R", "U2 R U R' U' R2 U R' U R U2 R2 U' R U R'"],
        "lib-zbll-pi1-07": ["AlgDB ZBLL", "L' U L U' L2 U2 L U L' U L2 U' L' U L", "U2 R U' R' U2 R U R' U2 R U R' U2 R U2 R'"],
        "lib-zbll-pi1-08": ["AlgDB ZBLL", "L U' L' U L2 U2 L' U' L U' L2 U L U' L'", "z U' R U R2 U' R' U R2 U' R' U R2 U' R2 U", "U2 R U' R' U R2 U2 R' U' R U' R2 U R U' R'", "U2 R' U R U2 R' U' R U2 R' U' R U2 R' U2 R"],
        "lib-zbll-pi1-09": ["AlgDB ZBLL", "R' U2 R2 U R2 U R2 U2 R'", "U2 L' U2 L2 U L2 U L2 U2 L'"],
        "lib-zbll-pi1-10": ["AlgDB ZBLL", "R U2 R2 U' R2 U' R2 U2 R"],
        "lib-zbll-pi1-11": ["AlgDB ZBLL", "R U R2 U' R2 U' R2 U2 R2 U' R' U R U2 R'", "U' R' U2 R U R' U' R2 U2 R2 U' R2 U' R2 U R", "F R U R' U' R U R' U' F' R U R' U' M' U R U' r'", "R U R' U' R' U' R U R U R' U' R' U R U' R U' R'"],
        "lib-zbll-pi1-12": ["AlgDB ZBLL", "R U2 R' U' R U' R' U' R U2 R' U' R U' R'", "R' U2 R U R' U R U R' U2 R U R' U R", "z U2 R' U R' U' R U2 R' U' R U' R U R' U", "U R U R' U R U2 R' U R U R' U R U2 R'"],
        "lib-zbll-pi2-01": ["AlgDB ZBLL", "F R2 U' R U' R U' R' U2 R' U R2 F'", "U2 B' R2 U R' U2 R' U' R U' R U' R2 B"],
        "lib-zbll-pi2-02": ["AlgDB ZBLL", "B' R2 U R' U R' U R U2 R U' R2 B", "U2 F R2 U' R U2 R U R' U R' U R2 F'", "R' U' L' U2 R2 U R' U R U2 R2 U2 L U R"],
        "lib-zbll-pi2-03": ["AlgDB ZBLL", "F U R' U' R2 U' R2 U2 R U2 R U R' F'"],
        "lib-zbll-pi2-04": ["AlgDB ZBLL", "r' U' R U' R' U R U' R' U R' F R F' U r"],
        "lib-zbll-pi2-05": ["AlgDB ZBLL", "U R U2 R2 U' R2 U' M' x' U' R' U L' U2 R", "U R U2 R' U' F' R U2 R' U' R U' R' F R U' R'"],
        "lib-zbll-pi2-06": ["AlgDB ZBLL", "R' U' L' U2 R2 U R' U R U2 R2 U2 L U R", "U' R U R' U L' U R U' L U' R' U R U2 R'", "R' U2 l R U' R' U R U' R' U R U' R' U l' U2 R", "U R' U' R' D' R U R' D R U2 R' D' R U2 R' D R2"],
        "lib-zbll-pi2-07": ["AlgDB ZBLL", "R U' R' U2 L' U R U' M' x' U2 R U R'", "U' r U R' U R' F R F' R U' R' U R U2 r'", "U' R' U' R U R' U' R2 D R' U R D' R' U R' U2 R"],
        "lib-zbll-pi2-08": ["AlgDB ZBLL", "R' U R U2 L U' R' U M x U2 R' U' R", "U R U R' U' R U R2 D' R U' R' D R U' R U2 R'"],
        "lib-zbll-pi2-09": ["AlgDB ZBLL", "R' U' D R' U' R D' R2 U R U R2 U2 R'", "U2 R U2 R' U R' D' R U R' D R2 U' R' U R U' R'"],
        "lib-zbll-pi2-10": ["AlgDB ZBLL", "R U D' R U R' D R2 U' R' U' R2 U2 R", "U2 R' U2 R U' R D R' U' R D' R2 U R U' R' U R"],
        "lib-zbll-pi2-11": ["AlgDB ZBLL", "R' L U L' U L U R U L' U R' U R", "R2 D R' U' R D' R' U' R' U R U' R' U' R U' R'", "U2 R U R' U R U R' U' R U R D R' U R D' R2"],
        "lib-zbll-pi2-12": ["AlgDB ZBLL", "L U L' U R' U L U R U R' U M x", "R2 D' R U R' D R U R U' R' U R U R' U R"],
        "lib-zbll-pi3-01": ["AlgDB ZBLL", "U R U2 R2 U' R2 U' R D' r U2 r' D R2", "U' F U R U2 R' U R U R' F' R U2 R' U' R U' R'"],
        "lib-zbll-pi3-02": ["AlgDB ZBLL", "r U' r' U' r U r' U' l R U' R' U l'"],
        "lib-zbll-pi3-03": ["AlgDB ZBLL", "r' U r U r' U' r U R2 F R F' R"],
        "lib-zbll-pi3-04": ["AlgDB ZBLL", "r' U' R U' R' U2 r U' R U2 R' U2 R' F R F'"],
        "lib-zbll-pi3-05": ["AlgDB ZBLL", "R' U' R U R2 F' R U R U' R' F U' R U R' U R"],
        "lib-zbll-pi3-06": ["AlgDB ZBLL", "R U2 R D' R U' R' D R' U' R2 U2 R", "R U R' U R2 D R' U' R D' R2 U R U2 R'"],
        "lib-zbll-pi3-07": ["AlgDB ZBLL", "R' U2 R' D R' U R D' R U R2 U2 R'", "R' U' R U' R2 D' R U R' D R2 U' R' U2 R"],
        "lib-zbll-pi3-08": ["AlgDB ZBLL", "U2 L' U R U' L U' R' U' R U' R'", "U2 r' F R F' r U' R' U' R U' R'", "U' R U2 R' U R' D' R U2 R' D R2 U' R'", "U R' U' R U' R' U R' F R U R U' R' F' R"],
        "lib-zbll-pi3-09": ["AlgDB ZBLL", "R U' L' U R' U L U L' U L", "R U' r' F R' F r U r' F r"],
        "lib-zbll-pi3-10": ["AlgDB ZBLL", "L' U L U' L' U L U L' U2 R' U L U' R", "U R2 D' R U2 R' D R2 U R2 D' R U R' D R2", "U2 R' U R U' R' U R U R' U2 L' U R U' L", "U R U2 R' U2 F R U' R' U R U R2 F' R2 U2 R'"],
        "lib-zbll-pi3-11": ["AlgDB ZBLL", "L U2 R' U L' U L U' L' U' L U' R U2 L'", "U' R2 D R' U2 R D' R2 U' R2 D R' U' R D' R2", "U2 R U' R' U R U' R' U' R U2 L U' R' U L'", "U2 R' U2 R' F' R U R U' R' F U R U' R' U2 R"],
        "lib-zbll-pi3-12": ["AlgDB ZBLL", "R2 U R' U' R' U2 R' U2 R U R' D R' U R D'", "U2 R U2 R' U' R U L' U2 L U2 R' U' L' U L", "U2 R U2 R' U' R U r' F2 r U2 R' U' r' F r"],
        "lib-zbll-pi4-01": ["AlgDB ZBLL", "R U2 R2 U' R' D R' U' R D2 L F2 L' D R2", "U R U2 R2 U' R U' R' U2 F R U R U' R' F'", "R2 F R U R U' R' F' R U' R' U' R U R' U R"],
        "lib-zbll-pi4-02": ["AlgDB ZBLL", "U' R U R' U R U2 R2 F' r U R U' r' F"],
        "lib-zbll-pi4-03": ["AlgDB ZBLL", "U' r' F' r U' r' F2 r2 U R' U' r' F R F'"],
        "lib-zbll-pi4-04": ["AlgDB ZBLL", "U R2 F2 r U r' F R2 U2 x' U' R U l'", "U' R U L' R' U2 R U2 R' U2 L U' R U2 R'", "F R U R' U' R' F' R U2 R' U' R2 U' R2 U2 R"],
        "lib-zbll-pi4-05": ["AlgDB ZBLL", "U L U2 R' L' U L U2 R U2 L' U R' U2 R", "U R' U' R L U2 R' U2 R U2 L' U R' U2 R", "U' R U2 R' U F2 R U2 R' U2 R' F2 R2 U R'", "R U R' F' U' R U2 R2 U' R U' R' U2 F R2 U' R'"],
        "lib-zbll-pi4-06": ["AlgDB ZBLL", "U' F U' R U' R' U R U R' U2 R U2 R' U F' U"],
        "lib-zbll-pi4-07": ["AlgDB ZBLL", "U' R F U R2 U2 R2 U R2 U R2 F' R'", "U L U L2 R U2 L2 U L2 U L2 U R' U' L'", "U' R U R' U' D R' U2 R' U' R U R U2 R D' R U2 R'", "U R2 D' R U' R' D R U R' D' R U R' D R U R U' R' U' R"],
        "lib-zbll-pi4-08": ["AlgDB ZBLL", "R' U' F' R U R' U' R' F R2 U2 R' U2 R", "R' U' R U' L U2 R' U' L' U2 L R U2 L'"],
        "lib-zbll-pi4-09": ["AlgDB ZBLL", "U F R2 U' R2 U R2 U F' B U2 B'", "U F R2 U' R2 U R2 U R2 B' R2 F' B", "R U R' U L' U2 R U R' U2 L R U2 R'", "U' R U R' U R U' R' U' R' F' R U2 R U2 R' F"],
        "lib-zbll-pi4-10": ["AlgDB ZBLL", "U' L U F' U L2 U' L2 U' F L2 U2 L", "U2 R' U' R' D' R U R' D R' U R' U R U2 R'", "U2 R2 U2 R' U2 R' F R F' R2 F R F' U R U R'", "U R U R' U R' D R2 U' R' U R U' R D' R' U' R'"],
        "lib-zbll-pi4-11": ["AlgDB ZBLL", "U' R' U' F U' R2 U R2 U F' R2 U2 R'", "U' R' D R2 U2 R2 D' R U R' D R2 U R2 D' R", "U2 R U R D R' U' R D' R U' R U' R' U2 R"],
        "lib-zbll-pi4-12": ["AlgDB ZBLL", "R U y R U' R' U R U2 R' U' R U R' F'", "U F U R U' R' U R U2 R' U' R U R' F'"],
        "lib-zbll-pi5-01": ["AlgDB ZBLL", "R' F R U R2 U' F' U R U' R U B U B'", "r' F' r U r U2 r' F2 U' R U R' U' R U' R'", "U' R' F U R' F' R2 U F U2 R2 U R' U' R2 F'", "R U R' U' R' U2 R U2 R' D' R U' R' U D R2 U2 R'"],
        "lib-zbll-pi5-02": ["AlgDB ZBLL", "U' F' r U2 R' U R U r' F r' F2 r", "U2 R U2 R' U2 l' U R' z' R' U' R U' r'", "U2 R U2 R' U' R U2 R' U2 L R U' R' U L'", "U2 R U2 R' U2 R' F R2 U' R' U2 R U2 R' U' F'"],
        "lib-zbll-pi5-03": ["AlgDB ZBLL", "U' R U R' U R2 F2 R' U2 R' U2 R2 F2 R2", "R' F R U R' U' R' F' R2 U' R' U R U' R' U2 R"],
        "lib-zbll-pi5-04": ["AlgDB ZBLL", "R' L U2 R2 U R2 U R U L' U' R U2 R'"],
        "lib-zbll-pi5-05": ["AlgDB ZBLL", "l U2 l' U2 R' U2 R B2 U R' U R", "R B2 R' U2 R' U2 R B2 U R' U R", "U2 R U2 R' U2 R' F2 R F2 U L' U L"],
        "lib-zbll-pi5-06": ["AlgDB ZBLL", "U' R U R' U F2 R U2 R' U2 R' F2 R"],
        "lib-zbll-pi5-07": ["AlgDB ZBLL", "U' R' U2 R U R' U R2 U' L' U R' U' L", "U' R' U2 R U R' U R2 U' r' F R' F' r", "U' R2 B2 R2 U R U R B2 R2 U' R B2 R'", "U2 R2 D' R U' R' D R U' R U R' U' R U R' U R"],
        "lib-zbll-pi5-08": ["AlgDB ZBLL", "U' L U' R' U L' U' R2 U R' U R U2 R'", "U' R' F2 R U' R2 F2 R U R U R2 F2 R2", "U R U R' U R U' R' U R U' R D R' U' R D' R2"],
        "lib-zbll-pi5-09": ["AlgDB ZBLL", "R U R' U' l' U R2 x' U R' U' R U R' U' F'", "R U R' U' R' F R2 U R' U' R U R' U' F'"],
        "lib-zbll-pi5-10": ["AlgDB ZBLL", "U2 R' U' R U' R' U' R U' x' U L' U L U2 R U' R' U x"],
        "lib-zbll-pi5-11": ["AlgDB ZBLL", "R U2 R' U' R U R' U2 L' U R U' M' x'"],
        "lib-zbll-pi5-12": ["AlgDB ZBLL", "U' x' M' U' R U L' U2 R' U R U' R' U2 R", "U' L R' U' R U L' U2 R' U R U' R' U2 R", "U F' R U2 R' U2 R' F R U2 R U' R' U R U2 R'", "U' R' U' R U' R' U R U' R2 D' R U R' D R U R"],
        "lib-zbll-pi6-01": ["AlgDB ZBLL", "L' U L' U2 L' U L U' R U' L U L R' U2 L2", "U B U' B' U' R' U R' U' F U R2 U' R' F' R", "U' R U R' U R U' R' U F2 r U2 r' U' r' F r", "R' U' R U R U2 R' U2 R D R' U R D' U' R2 U2 R"],
        "lib-zbll-pi6-02": ["AlgDB ZBLL", "L' U2 R U' L U' R' U' R U2 L' U M' x'", "L U' R U R' L' U2 R U2 R' U R U2 R'", "R U' L' U R' U' L U' R U' L' U R' U' L", "U F U R U2 R' U2 R U R2 F' R U2 R U2 R'"],
        "lib-zbll-pi6-03": ["AlgDB ZBLL", "U' R U2 R F2 R2 U' R U' R' U R2 F2 R2", "U' R U2 R' U L U' R' U' R2 U' R2 U2 R L'", "R U' R' U' R U' R' U R U R' U R' F' R U R U' R' F"],
        "lib-zbll-pi6-04": ["AlgDB ZBLL", "R L' U2 R2 U' R2 U' R' U' L U R' U2 R"],
        "lib-zbll-pi6-05": ["AlgDB ZBLL", "R' F2 R U2 R U2 R' F2 U' R U' R'", "R' U' R U' R' U2 R U' L' U R U' L U R'"],
        "lib-zbll-pi6-06": ["AlgDB ZBLL", "U R' U' R U' B2 R' U2 R U2 l U2 l'", "U' R U2 R' U2 R2 F2 R2 U R U' R F2 R2"],
        "lib-zbll-pi6-07": ["AlgDB ZBLL", "U R U2 R' U' R U' R2 U L U' R U L'", "U R2 F2 R2 U' R' U' R' F2 R2 U R' F2 R"],
        "lib-zbll-pi6-08": ["AlgDB ZBLL", "U L' U R U' L U R2 U' R U' R' U2 R", "U R B2 R' U R2 B2 R' U' R' U' R2 B2 R2", "U' R' U' R U' R' U R U' R' U R' D' R U R' D R2"],
        "lib-zbll-pi6-09": ["AlgDB ZBLL", "U F U R U' R' U R U' R2 F' R U R U' R'", "U' R U' R U2 R U2 R2 U R' F2 R' U R' U' R2 F2", "R U R' U R' F R2 U' R' U' R U R' F' U R U' R'"],
        "lib-zbll-pi6-10": ["AlgDB ZBLL", "R U R' U R U2 R' U' R L' U R' U' L U2 R U2 R'"],
        "lib-zbll-pi6-11": ["AlgDB ZBLL", "R' U2 R U R' U' R U2 L U' R' U R L'", "U2 L' U2 L U L' U' L U2 R U' L' U M' x'"],
        "lib-zbll-pi6-12": ["AlgDB ZBLL", "U R L' U R' U' L U2 R U' R' U R U2 R'"],
        "lib-zbll-h1-01": ["AlgDB ZBLL", "R U2 R' U' R U' R' U' R' U' R U' R' U2 R"],
        "lib-zbll-h1-02": ["AlgDB ZBLL", "R' U2 R U R' U R U R U R' U R U2 R'"],
        "lib-zbll-h1-03": ["AlgDB ZBLL", "U R' U' R U' R' U R U' R' U2 R"],
        "lib-zbll-h1-04": ["AlgDB ZBLL", "U' R U R' U R U' R' U R U2 R'"],
        "lib-zbll-h1-05": ["AlgDB ZBLL", "R' U2 R U R' U' R U R' U R"],
        "lib-zbll-h1-06": ["AlgDB ZBLL", "R U2 R' U' R U R' U' R U' R'"],
        "lib-zbll-h1-07": ["AlgDB ZBLL", "U R U R' U R U' R' U R U' R' U R' U' R2 U' R' U R' U R"],
        "lib-zbll-h1-08": ["AlgDB ZBLL", "U R U R' U R U2 R' U' R' U2 R U R' U R"],
        "lib-zbll-h2-01": ["AlgDB ZBLL", "U x' U' R U' R' U R' F2 R U' R U R' U x"],
        "lib-zbll-h2-02": ["AlgDB ZBLL", "F U R U' R' U R U' R' U R U' R' F'"],
        "lib-zbll-h2-03": ["AlgDB ZBLL", "R U R' y' U R' U R U' R2 F R F' R"],
        "lib-zbll-h2-04": ["AlgDB ZBLL", "R' U' R y U' R U' R' U R l U' R' U l'"],
        "lib-zbll-h2-05": ["AlgDB ZBLL", "F R U R' U' R U R' U' F' U R' F' U' F U R"],
        "lib-zbll-h2-06": ["AlgDB ZBLL", "R' U' R U' R' U2 R U R' U' R U R' F' R U R' U' R' F R2"],
        "lib-zbll-h2-07": ["AlgDB ZBLL", "U L' U L U' L' U' L U R' U' R U L' U' L U2 R' U' R"],
        "lib-zbll-h2-08": ["AlgDB ZBLL", "U R U' R' U R U R' U' L U L' U' R U R' U2 L U L'"],
        "lib-zbll-h3-01": ["AlgDB ZBLL", "U2 R U R' U R U2 R' F R U' R' U' R U2 R' U' F'"],
        "lib-zbll-h3-02": ["AlgDB ZBLL", "l U' R U R' l' U r U' r' U r U r'"],
        "lib-zbll-h3-03": ["AlgDB ZBLL", "U2 R' F R' F' R2 U' r' U r U' r' U' r"],
        "lib-zbll-h3-04": ["AlgDB ZBLL", "U R' U' R U' R' U' L U' R U L'"],
        "lib-zbll-h3-05": ["AlgDB ZBLL", "U R U R' U R U L' U R' U' L"],
        "lib-zbll-h3-06": ["AlgDB ZBLL", "U' R' U' R U' R U R2 U R2 U L' U R' U' L"],
        "lib-zbll-h3-07": ["AlgDB ZBLL", "U' R U R' U R' U' R2 U' R2 U' L U' R U L'"],
        "lib-zbll-h3-08": ["AlgDB ZBLL", "R U2 R2 U' R' D R' U' R D' R U2 R"],
        "lib-zbll-h3-09": ["AlgDB ZBLL", "R U2 R' U' R2 D R' U R D' R2 U' R U' R'"],
        "lib-zbll-h3-10": ["AlgDB ZBLL", "U2 R U R' U' L' U2 R U2 R' U L U' r' F2 r"],
        "lib-zbll-h3-11": ["AlgDB ZBLL", "U' R2 D' R U' R' D R2 U' R2 D' R U2 R' D R2"],
        "lib-zbll-h3-12": ["AlgDB ZBLL", "U' R2 D R' U R D' R2 U R2 D R' U2 R D' R2"],
        "lib-zbll-h4-01": ["AlgDB ZBLL", "U2 F R' F' r U R U' r2 F2 r U r' F r"],
        "lib-zbll-h4-02": ["AlgDB ZBLL", "U R U R' U' R' F R U R U' R' F' R U R' U R U2 R'"],
        "lib-zbll-h4-03": ["AlgDB ZBLL", "R' U2 R U' L U2 R' U2 R U2 L' R' U R"],
        "lib-zbll-h4-04": ["AlgDB ZBLL", "R U2 R' U L' U2 R U2 R' U2 L R U' R'"],
        "lib-zbll-h4-05": ["AlgDB ZBLL", "U' F U' R U2 R' U2 R U' R' U' R U R' U F'"],
        "lib-zbll-h4-06": ["AlgDB ZBLL", "U' R' F R U R' U' F' R U' R' U R' F R F' U R"],
        "lib-zbll-h4-07": ["AlgDB ZBLL", "U' R U2 R' U' R U' R D' R U' R' D R U R"],
        "lib-zbll-h4-08": ["AlgDB ZBLL", "R U2 R2 F U' R2 U' R2 U F' U R"],
        "lib-zbll-h4-09": ["AlgDB ZBLL", "U2 R' U2 R U2 R2 F' R U R U' R' F U R"],
        "lib-zbll-h4-10": ["AlgDB ZBLL", "U' F B' R2 B R2 U' R2 U' R2 U R2 F'"],
        "lib-zbll-h4-11": ["AlgDB ZBLL", "U2 F R U R' U' R' F' U2 R U R' U R2 U2 R'"],
        "lib-zbll-h4-12": ["AlgDB ZBLL", "U F R U' R' U R U2 R' U' R U R' U' F'"],
        "lib-zbll-s1-01": ["AlgDB ZBLL", "R U R' U R' D' R L F2 L' U2 R2 D R2", "U' R' U R2 U R' U R U2 R U2 R U R' U R2", "U' R U2 R' U' R U' R' U' R U2 R2 U' R2 U' R2 U2 R"],
        "lib-zbll-s1-02": ["AlgDB ZBLL", "R' U2 R2 U2 R2 U' R2 U' R2 U R", "U' R' U2 R2 U R U' R' U R U R2 U' R'"],
        "lib-zbll-s1-03": ["AlgDB ZBLL", "R U R' U R U2 R'"],
        "lib-zbll-s1-04": ["AlgDB ZBLL", "U' R' U2 R U R' U R"],
        "lib-zbll-s1-05": ["AlgDB ZBLL", "R U R2 U' R2 U' R2 U2 R2 U2 R'"],
        "lib-zbll-s1-06": ["AlgDB ZBLL", "L' U' L U' L U L2 U L2 U2 L'", "U' R' U2 R2 U R2 U R U' R U' R'", "U2 R' U' R U' R U R2 U R2 U2 R'"],
        "lib-zbll-s1-07": ["AlgDB ZBLL", "R U R' U R2 U R U R2 U' R' U' R2", "U' R U R' U' R' U2 R U R U' R' U R' U R"],
        "lib-zbll-s1-08": ["AlgDB ZBLL", "U' R' U2 R2 U R U R U' R' U' R2 U R", "U' R' U' R U R U R' U' R' U R U R U' R'"],
        "lib-zbll-s1-09": ["AlgDB ZBLL", "U' R2 U' R2 U' R U2 R U' R' U' R U R2", "R U R' U R U' R' U R' U' R2 U' R' U R' U R"],
        "lib-zbll-s1-10": ["AlgDB ZBLL", "R U R' U R U R U R U R U' R' U' R2"],
        "lib-zbll-s1-11": ["AlgDB ZBLL", "U R U R' U R' U' R2 U' R' U R' U' R U R' U R"],
        "lib-zbll-s1-12": ["AlgDB ZBLL", "U' R2 U' R2 U' R' U2 R U' R' U' R' U R2", "R U R' U' R' U2 R U R' U R U' R U' R'", "U2 R U' R' U' R U2 R' U2 R U R' U2 R U R'", "R U R' U R U' R' U R' U' R' U R U' R' U' R2 U R"],
        "lib-zbll-s2-01": ["AlgDB ZBLL", "F U' R' U R U F' R U R2 U R2 U2 R'", "U' R U' L U' L2 U R' U' R L2 U L' U R'"],
        "lib-zbll-s2-02": ["AlgDB ZBLL", "U R' D' R U' R' D R U2 R U R' U2 R U R'"],
        "lib-zbll-s2-03": ["AlgDB ZBLL", "R' U2 R U R' U' R F U' R' U' R U F'"],
        "lib-zbll-s2-04": ["AlgDB ZBLL", "R' U R U2 R' U R U2 R D R' U' R D' R'"],
        "lib-zbll-s2-05": ["AlgDB ZBLL", "L' U2 R U' R' U2 L U R U' R' U R U2 R'"],
        "lib-zbll-s2-06": ["AlgDB ZBLL", "U F R U R' U' R U R2 U' F' U R U R U' R'"],
        "lib-zbll-s2-07": ["AlgDB ZBLL", "F R U' R2 U2 R U R' U R2 U R' F'", "U2 R U R' F' R U R' U R U2 R' F R U' R'"],
        "lib-zbll-s2-08": ["AlgDB ZBLL", "U R U2 L' R' U2 R U2 R' U2 L U' R U' R'"],
        "lib-zbll-s2-09": ["AlgDB ZBLL", "U' R U' R2 U2 D' R U R' U D R2 U R'"],
        "lib-zbll-s2-10": ["AlgDB ZBLL", "U F U R' F R F' R U' R' U R U' R' F'"],
        "lib-zbll-s2-11": ["AlgDB ZBLL", "R U R' U' L' U R U' L U' L' U R' U' L"],
        "lib-zbll-s2-12": ["AlgDB ZBLL", "U2 r' F2 R F' r U' R' U r' F r U2 R U2 R'"],
        "lib-zbll-s3-01": ["AlgDB ZBLL", "R U' L' U R' U' L", "U' M' U R U' r' F R' F' R", "U' r' R U R U' L' U R' U' R' r2", "U2 R U R' F' R U R' U' R' F R U R U2 R'"],
        "lib-zbll-s3-02": ["AlgDB ZBLL", "U R' U2 R U R' U' R' D' R U2 R' D R2"],
        "lib-zbll-s3-03": ["AlgDB ZBLL", "U' R' D U' R' U R U2 D' R2 U R' U' R'"],
        "lib-zbll-s3-04": ["AlgDB ZBLL", "U R' U' R' U R2 D' U2 R U R' U' D R'"],
        "lib-zbll-s3-05": ["AlgDB ZBLL", "R2 D R' U2 R D' R' U' R' U R U2 R'"],
        "lib-zbll-s3-06": ["AlgDB ZBLL", "D' R U R' U R U' R' U' D R2 U' R U' R' U R' U R2"],
        "lib-zbll-s3-07": ["AlgDB ZBLL", "R U R' U R U R' U' R U R D R' U' R D' R' U2 R'"],
        "lib-zbll-s3-08": ["AlgDB ZBLL", "U' R' U2 R U R' U' R' D' R U' R' D R U R U' R' U' R"],
        "lib-zbll-s3-09": ["AlgDB ZBLL", "U' R' U2 F' R U R' U' R' F R U2 R"],
        "lib-zbll-s3-10": ["AlgDB ZBLL", "R2 U R U R' U' R' U' R' L' U R' U' L"],
        "lib-zbll-s3-11": ["AlgDB ZBLL", "U R U2 R' U2 R' F R2 U R' U' R U R' U' F'"],
        "lib-zbll-s3-12": ["AlgDB ZBLL", "R U R' U R U' R' U' R' F R2 U' R' U' R U R' F'"],
        "lib-zbll-s4-01": ["AlgDB ZBLL", "R' D R2 D' R2 U R2 D R2 D' R2 U' R'"],
        "lib-zbll-s4-02": ["AlgDB ZBLL", "U' R U R' U R U' R D R' U' R D' R2"],
        "lib-zbll-s4-03": ["AlgDB ZBLL", "U2 R U' R' U' R U' R' U2 R U R2 D' R U2 R' D R"],
        "lib-zbll-s4-04": ["AlgDB ZBLL", "U F U R U' R' U R U' l U' R2 D' R U R' x"],
        "lib-zbll-s4-05": ["AlgDB ZBLL", "U2 R2 D' R U' R' D R U' R U R' U R"],
        "lib-zbll-s4-06": ["AlgDB ZBLL", "U R U2 R' L' U2 R U R' U2 L R U2 R'"],
        "lib-zbll-s4-07": ["AlgDB ZBLL", "R' D' R U R' D R2 U' R' U R U R' U' R U2 R' U R U2 R'"],
        "lib-zbll-s4-08": ["AlgDB ZBLL", "R U' R' U' R U R D R' U2 R D' R2 U R U2 R'"],
        "lib-zbll-s4-09": ["AlgDB ZBLL", "U' R' U2 R' D' R U R' D R U' R U R' U R"],
        "lib-zbll-s4-10": ["AlgDB ZBLL", "U R' U' R U' R2 F' R U R U' R' F U2 R"],
        "lib-zbll-s4-11": ["AlgDB ZBLL", "U2 R U R' U R' D' R U R' D R U' R U2 R'"],
        "lib-zbll-s4-12": ["AlgDB ZBLL", "U2 R U2 R' U' R U R' U' R U R D R' U2 R D' R2"],
        "lib-zbll-s5-01": ["AlgDB ZBLL", "f R' F' R U2 R U2 R' U2 S'"],
        "lib-zbll-s5-02": ["AlgDB ZBLL", "U R' D' R U R' D R2 U R' U2 R U R'"],
        "lib-zbll-s5-03": ["AlgDB ZBLL", "R' D R' U R D' U R U' R' U' R2 U R U' R'"],
        "lib-zbll-s5-04": ["AlgDB ZBLL", "U R' U2 R U R2 D' R U' R' D R U2 R"],
        "lib-zbll-s5-05": ["AlgDB ZBLL", "U2 R2 D' r U2 r' D R2 U R' U R"],
        "lib-zbll-s5-06": ["AlgDB ZBLL", "R' U2 R U R' U R' D' R U2 R' D R U2 R"],
        "lib-zbll-s5-07": ["AlgDB ZBLL", "R L' U R' U' L U2 R U2 R'"],
        "lib-zbll-s5-08": ["AlgDB ZBLL", "U2 R2 D' R U2 R' D R2 U R' U R"],
        "lib-zbll-s5-09": ["AlgDB ZBLL", "R2 F R U R U' R' F' R U' R' U R"],
        "lib-zbll-s5-10": ["AlgDB ZBLL", "U R U R' U R' U' R' D' R U R' D R' U2 R'"],
        "lib-zbll-s5-11": ["AlgDB ZBLL", "U' R' U' F U' R2 U R2 U F' R U' R U' R'"],
        "lib-zbll-s5-12": ["AlgDB ZBLL", "U' R' U' R' D' R U' R' D R' U R2 U R U' R U' R'"],
        "lib-zbll-s6-01": ["AlgDB ZBLL", "U2 R U R' U' R U R2 D' R U2 R' D R2 U2 R'"],
        "lib-zbll-s6-02": ["AlgDB ZBLL", "R U R' U R U' R2 F' R U R U' R' F R U' R'"],
        "lib-zbll-s6-03": ["AlgDB ZBLL", "U2 R U R' U R2 D r' U2 r D' R2"],
        "lib-zbll-s6-04": ["AlgDB ZBLL", "R' U R U2 R' U R2 D R' U R D' R'", "U L' U R U' L U' R2 U' R2 U' R2 U2 R", "U' R' U' R U R2 F' R U R U' R' F U R"],
        "lib-zbll-s6-05": ["AlgDB ZBLL", "U' R' U' R U R2 U' R' U' R U D' R U R' D R'"],
        "lib-zbll-s6-06": ["AlgDB ZBLL", "U2 R U R' U R2 D R' U2 R D' R2"],
        "lib-zbll-s6-07": ["AlgDB ZBLL", "U2 R' U2 R U2 L U' R' U L' R"],
        "lib-zbll-s6-08": ["AlgDB ZBLL", "R U2 R D R' U2 R D' R' U R' U R U2 R'"],
        "lib-zbll-s6-09": ["AlgDB ZBLL", "F R' U' R2 U' R2 U2 R2 U' R' F'", "R U R2 F' R U2 R U2 R' F R U' R'"],
        "lib-zbll-s6-10": ["AlgDB ZBLL", "U R U R' U' R U R2 D' R U R' D R U R U2 R'"],
        "lib-zbll-s6-11": ["AlgDB ZBLL", "F' R U R' U R U2 R' F U R U' R' U2 R U' R'"],
        "lib-zbll-s6-12": ["AlgDB ZBLL", "U R' F R U R' U' R' F' D' R U R' D R2"],
        "lib-zbll-as1-01": ["AlgDB ZBLL", "U R U' R2 U' R U' R' U2 R' U2 R' U' R U' R2", "U R U2 R' U' R U' R' U' R' U R' U' R' U' R' U R U R2"],
        "lib-zbll-as1-02": ["AlgDB ZBLL", "U R U2 R2 U' R' U R U' R' U' R2 U R"],
        "lib-zbll-as1-03": ["AlgDB ZBLL", "R' U' R U' R' U2 R"],
        "lib-zbll-as1-04": ["AlgDB ZBLL", "U R U2 R' U' R U' R'"],
        "lib-zbll-as1-05": ["AlgDB ZBLL", "R' U' R2 U R2 U R2 U2 R2 U2 R"],
        "lib-zbll-as1-06": ["AlgDB ZBLL", "U2 R U R' U R' U' R2 U' R2 U2 R"],
        "lib-zbll-as1-07": ["AlgDB ZBLL", "R' U' R U' R2 U' R' U' R2 U R U R2", "U R' U' R U R U2 R' U' R' U R U' R U' R'"],
        "lib-zbll-as1-08": ["AlgDB ZBLL", "U R U2 R2 U' R' U' R' U R U R2 U' R'", "U R U R' U' R' U' R U R U' R' U' R' U R"],
        "lib-zbll-as1-09": ["AlgDB ZBLL", "U R U R' U R' U' R U R' U' R2 U' R2 U R U' R' U R"],
        "lib-zbll-as1-10": ["AlgDB ZBLL", "U' R2 F2 R' U2 R' U' R U' R F2 R2", "R' U' R U' R' U' R' U' R' U' R' U R U R2"],
        "lib-zbll-as1-11": ["AlgDB ZBLL", "U R2 U' R' U R U R' U2 R' U R2 U R2", "U R U R' U' R U R2 U' R2 U' R' U R U' R' U R' U R"],
        "lib-zbll-as1-12": ["AlgDB ZBLL", "U R2 U R2 U R U2 R' U R U R U' R2", "U2 R U R' U R' U' R' U R U' R' U' R' U' R' U2 R"],
        "lib-zbll-as2-01": ["AlgDB ZBLL", "U L U' R U' L' R2 U L U' R2 U R' U L'", "U' R U' L U' R' L2 U R U' L2 U L' U R'", "U' R U2 R2 U' R2 U' R' F U' R' U' R U F'"],
        "lib-zbll-as2-02": ["AlgDB ZBLL", "L' U' L U' R U' L' U R' U2 L", "U2 R' U' R U' L U' R' U L' U2 R", "U' R D R' U R D' R' U2 R' U' R U2 R' U' R"],
        "lib-zbll-as2-03": ["AlgDB ZBLL", "U' R U2 R' U' R U R' L' U R U' L U2 R'"],
        "lib-zbll-as2-04": ["AlgDB ZBLL", "R U2 L' U R' U' L U' R U' R'", "R U' R' U2 R U' R' U2 R' D' R U R' D R"],
        "lib-zbll-as2-05": ["AlgDB ZBLL", "U' F U' R' U R U F' R' U R U' R' U2 R"],
        "lib-zbll-as2-06": ["AlgDB ZBLL", "U R U R' U L' U2 R U2 R' U2 R L U2 R'"],
        "lib-zbll-as2-07": ["AlgDB ZBLL", "U2 F R U' R2 U' R U' R' U2 R2 U R' F'", "R U R' F' R U2 R' U' R U' R' F R U' R'"],
        "lib-zbll-as2-08": ["AlgDB ZBLL", "R U R' U' R' U' F U R2 U' R' U R U' R' F'"],
        "lib-zbll-as2-09": ["AlgDB ZBLL", "U R' U R2 U2 D R' U' R U' D' R2 U' R"],
        "lib-zbll-as2-10": ["AlgDB ZBLL", "R' U R U R' U r U' R' U R U r' R' F R F' U R"],
        "lib-zbll-as2-11": ["AlgDB ZBLL", "z D' R' D R U R' D' R U' R U R' D R U' z'"],
        "lib-zbll-as2-12": ["AlgDB ZBLL", "R U2 R' U' R U r' F r U2 R' U' r' F2 r"],
        "lib-zbll-as3-01": ["AlgDB ZBLL", "R' U L U' R U L'", "U2 L' U R U' L U R'"],
        "lib-zbll-as3-02": ["AlgDB ZBLL", "U' R U2 R' U' R U R D R' U2 R D' R2"],
        "lib-zbll-as3-03": ["AlgDB ZBLL", "U R D' U R U' R' U2 D R2 U' R U R"],
        "lib-zbll-as3-04": ["AlgDB ZBLL", "U' R U R U' R2 D U2 R' U' R U D' R"],
        "lib-zbll-as3-05": ["AlgDB ZBLL", "R2 D' R U2 R' D R U R U' R' U2 R"],
        "lib-zbll-as3-06": ["AlgDB ZBLL", "D R' U' R U' R' U R U D' R2 U R' U R U' R U' R2"],
        "lib-zbll-as3-07": ["AlgDB ZBLL", "R' U' R U' R' U' R U R' U' R' D' R U R' D R U2 R"],
        "lib-zbll-as3-08": ["AlgDB ZBLL", "U R U2 R' U' R U R D R' U R D' R' U' R' U R U R'"],
        "lib-zbll-as3-09": ["AlgDB ZBLL", "U2 F U R U' R' U R U' R2 F' R U2 R U2 R'"],
        "lib-zbll-as3-10": ["AlgDB ZBLL", "U2 F R U' R' U R U R2 F' R U R U R' U' R U' R'"],
        "lib-zbll-as3-11": ["AlgDB ZBLL", "U2 R' U2 R' F' R U R U' R' F U2 R"],
        "lib-zbll-as3-12": ["AlgDB ZBLL", "U2 L' U R U' L R U R U R U' R' U' R2"],
        "lib-zbll-as4-01": ["AlgDB ZBLL", "R D' R2 D R2 U' R2 D' R2 D R2 U R"],
        "lib-zbll-as4-02": ["AlgDB ZBLL", "U R' U' R U' R' U R' D' R U R' D R2"],
        "lib-zbll-as4-03": ["AlgDB ZBLL", "l U' R' D R2 U l' U R' U' R U R' U' F'"],
        "lib-zbll-as4-04": ["AlgDB ZBLL", "U' R' D' R U2 R' D R2 U' R' U2 R U R' U R U R'"],
        "lib-zbll-as4-05": ["AlgDB ZBLL", "U2 L' U R U' L2 U2 R' U R U2 L' R'", "U2 R2 D R' U R D' R' U R' U' R U' R'"],
        "lib-zbll-as4-06": ["AlgDB ZBLL", "U R U2 R' L' U2 R U' R' U2 L R U2 R'"],
        "lib-zbll-as4-07": ["AlgDB ZBLL", "U' R U R' U' R' U' R U R U' R' U' R2 D' R U' R' D R U2 R"],
        "lib-zbll-as4-08": ["AlgDB ZBLL", "U' R U2 R' U' R2 D R' U2 R D' R' U' R' U R U R'"],
        "lib-zbll-as4-09": ["AlgDB ZBLL", "U R U2 R' U R' D' R U' R' D R U' R U' R'"],
        "lib-zbll-as4-10": ["AlgDB ZBLL", "U' R2 D R' U2 R D' R' U' R' U R U' R' U R U2 R'"],
        "lib-zbll-as4-11": ["AlgDB ZBLL", "U2 R' U' R U' R D R' U' R D' R' U R' U2 R"],
        "lib-zbll-as4-12": ["AlgDB ZBLL", "U2 R' U2 F' R U R' U' R' F R2 U R' U R"],
        "lib-zbll-as5-01": ["AlgDB ZBLL", "U' R U2 R2 D' R U2 R' D R2 U' R' U R U' R'"],
        "lib-zbll-as5-02": ["AlgDB ZBLL", "R' U' F' R U R' U' R' F R2 U' R' U R", "U' R D R' U' R D' R2 U' R U2 R' U' R", "U' R U' R' U2 L' U R U' L2 U' R' U L'"],
        "lib-zbll-as5-03": ["AlgDB ZBLL", "R D' R U' R' D U' R' U R U R2 U' R' U R"],
        "lib-zbll-as5-04": ["AlgDB ZBLL", "R U R' F' R U R' U' R' F R2 U R' U' R U' R'"],
        "lib-zbll-as5-05": ["AlgDB ZBLL", "U2 R2 D r' U2 r D' R2 U' R U' R'"],
        "lib-zbll-as5-06": ["AlgDB ZBLL", "R U2 R' U' R U' R D R' U2 R D' R' U2 R'"],
        "lib-zbll-as5-07": ["AlgDB ZBLL", "L R' U' R U L' U2 R' U2 R"],
        "lib-zbll-as5-08": ["AlgDB ZBLL", "U2 R2 D R' U2 R D' R2 U' R U' R'"],
        "lib-zbll-as5-09": ["AlgDB ZBLL", "U F R U R2 U2 R2 U R2 U R F'", "R U R' F' R U2 R' U2 R' F R2 U' R'"],
        "lib-zbll-as5-10": ["AlgDB ZBLL", "U' R' U' R U' R U R D R' U' R D' R U2 R"],
        "lib-zbll-as5-11": ["AlgDB ZBLL", "U R U R' U2 R U R' U' F' R U2 R' U' R U' R' F"],
        "lib-zbll-as5-12": ["AlgDB ZBLL", "R2 D' R U' R' D F R U R U' R' F' R"],
        "lib-zbll-as6-01": ["AlgDB ZBLL", "U' R U2 R' U' F' R U R' U' R' F R2 U' R'"],
        "lib-zbll-as6-02": ["AlgDB ZBLL", "U' R' U2 R' D' R U R' D R2 U' R' U2 R"],
        "lib-zbll-as6-03": ["AlgDB ZBLL", "U2 R' U' R U' R2 D' r U2 r' D R2"],
        "lib-zbll-as6-04": ["AlgDB ZBLL", "R U' R' U2 R U' R2 D' R U' R' D R"],
        "lib-zbll-as6-05": ["AlgDB ZBLL", "U R U R' U' R2 U R U R' U' D R' U' R D' R"],
        "lib-zbll-as6-06": ["AlgDB ZBLL", "U2 R' U' R U' R2 D' R U2 R' D R2"],
        "lib-zbll-as6-07": ["AlgDB ZBLL", "U2 R U2 R' U2 L' U R U' R' L"],
        "lib-zbll-as6-08": ["AlgDB ZBLL", "R' U2 R' D' R U2 R' D R U' R U' R' U2 R"],
        "lib-zbll-as6-09": ["AlgDB ZBLL", "R' U' R U R' F R U R' U' R' F' R2"],
        "lib-zbll-as6-10": ["AlgDB ZBLL", "U R U2 R D' R U' R' D R U R U' R U' R'"],
        "lib-zbll-as6-11": ["AlgDB ZBLL", "U R U R' U R' F U' R2 U' R2 U F' U R"],
        "lib-zbll-as6-12": ["AlgDB ZBLL", "U' R U R' U R' U' R2 U' R D' R U R' D R U R"],
        "lib-zbll-pll-01": ["Alg Trainer PLL", "M2 U M U2 M' U M2", "U' R2 U' S' U2 S U' R2", "U2 M2 U M' U2 M U M2", "R U' R U R U R U' R' U' R2", "U2 R2 U' R' U' R U R U R U' R", "U2 R U R' U R' U' R2 U' R' U R' U R"],
        "lib-zbll-pll-02": ["Alg Trainer PLL", "M2 U' M' U2 M U' M2", "U2 M2 U' M U2 M' U' M2", "R' U R' U' R' U' R' U R U R2"],
        "lib-zbll-pll-03": ["Alg Trainer PLL", "M2 U M2 U2 M2 U M2", "M2 U' M2 U2 M2 U' M2"],
        "lib-zbll-pll-04": ["Alg Trainer PLL", "M' U' M2 U' M2 U' M' U2 M2", "M2 U M2 U M' U2 M2 U2 M'", "U M' U M2 U M2 U M' U2 M2", "U M2 U' M2 U' M' U2 M2 U2 M'"],
        "lib-zbll-pll-05": ["Alg Trainer PLL", "l' U R' D2 R U' R' D2 R2 x'", "U x' R2 D2 R' U' R D2 R' U R' x"],
        "lib-zbll-pll-06": ["Alg Trainer PLL", "x R2 D2 R U R' D2 R U' R x'", "U x' R U' R D2 R' U R D2 R2 x"],
        "lib-zbll-pll-07": ["Alg Trainer PLL", "x' R U' R' D R U R' D' R U R' D R U' R' D' x"],
        "lib-zbll-pll-08": ["Alg Trainer PLL", "R2 u R' U R' U' R u' R2 y' R' U R", "R2 U R' U R' U' R U' R2 D U' R' U R D'"],
        "lib-zbll-pll-09": ["Alg Trainer PLL", "R' U' R y R2 u R' U R U' R u' R2", "U F' U' F R2 u R' U R U' R u' R2", "R' U' R U D' R2 U R' U R U' R U' R2 D"],
        "lib-zbll-pll-10": ["Alg Trainer PLL", "R2 u' R U' R U R' D x' U2 r U' r'", "R2 u' R U' R U R' u R2 y R U' R'", "R2 U' R U' R U R' U R2 D' U R U' R' D", "U2 R2 F2 R U2 R U2 R' F R U R' U' R' F R2"],
        "lib-zbll-pll-11": ["Alg Trainer PLL", "R U R' y' R2 u' R U' R' U R' u R2", "R U R' U' D R2 U' R U' R' U R' U R2 D'"],
        "lib-zbll-pll-12": ["Alg Trainer PLL", "U' L U2 L' U2 L F' L' U' L U L F L2", "R U R' F' R U2 R' U2 R' F R U R U2 R'", "R U' R' U' R U R D R' U' R D' R' U2 R'"],
        "lib-zbll-pll-13": ["Alg Trainer PLL", "R' U2 R U2 R' F R U R' U' R' F' R2", "R' U2 R' D' R U' R' D R U R U' R' U' R"],
        "lib-zbll-pll-14": ["Alg Trainer PLL", "R' U L' U2 R U' R' U2 R L", "U x R2 F R F' R U2 r' U r U2 x'", "U2 L' U R' z R2 U R' U' R2 U D", "U' L' U' L F L' U' L U L F' L2 U L"],
        "lib-zbll-pll-15": ["Alg Trainer PLL", "R U R' F' R U R' U' R' F R2 U' R' U'"],
        "lib-zbll-pll-16": ["Alg Trainer PLL", "z D R' U R2 D' R U' D R' U R2 D' R U' z'", "z U R' D R2 U' R D' U R' D R2 U' R D' z'", "R U R' U R U R' F' R U R' U' R' F R2 U' R' U2 R U' R'"],
        "lib-zbll-pll-17": ["Alg Trainer PLL", "z D' R U' R2 D R' U D' R U' R2 D R' U z'", "z U' R D' R2 U R' D U' R D' R2 U R' D z'", "R' U R U' R' F' U' F R U R' F R' F' R U' R", "R' U R U' R' F' U' F R U R' U' R U' f R f'"],
        "lib-zbll-pll-18": ["Alg Trainer PLL", "F R' F R2 U' R' U' R U R' F' R U R' U' F'", "F R U' R' U' R U R' F' R U R' U' R' F R F'"],
        "lib-zbll-pll-19": ["Alg Trainer PLL", "U R' U2 R' d' R' F' R2 U' R' U R' F R U' F", "R' U' F' R U R' U' R' F R2 U' R' U' R U R' U R"],
        "lib-zbll-pll-20": ["Alg Trainer PLL", "R U R' U' R' F R2 U' R' U' R U R' F'"],
        "lib-zbll-pll-21": ["Alg Trainer PLL", "R' U R' d' R' F' R2 U' R' U R' F R F", "U2 L' U L' U' y' R' F' R2 U' R' U R' F R F", "z D' R2 D R2 U R' D' R U' R U R' D R U' z'", "R' U R' U' R D' R' D R' U D' R2 U' R2 D R2", "R' U R U' x' U R U2 R' U' R U' R' U2 R U R' U' x"],
    ]

    static func htm(_ algorithm: String) -> Int {
        AlgorithmParser.parse(algorithm).filter { $0.base != .x && $0.base != .y && $0.base != .z }.count
    }

    static func options(for lesson: CubeLesson) -> [AlgorithmOption] {
        var source = "Curriculum"
        var algorithms: [String] = []
        if let raw = rawOptions[lesson.id], !raw.isEmpty {
            source = raw[0]
            algorithms = Array(raw.dropFirst())
        }
        if !algorithms.contains(lesson.algorithm) { algorithms.append(lesson.algorithm) }
        var seen = Set<String>()
        algorithms = algorithms.filter { seen.insert($0).inserted }
        algorithms.sort { htm($0) < htm($1) || (htm($0) == htm($1) && $0 < $1) }
        return algorithms.enumerated().map { index, algorithm in
            let label = index == 0 ? "Shortest · Easy" : index == 1 ? "Fast Alt" : index == 2 ? "Balanced" : "Alt \(index + 1)"
            return AlgorithmOption(id: "\(lesson.id)-a\(index + 1)", label: label, algorithm: algorithm, source: source)
        }
    }

    static var totalOptions: Int {
        rawOptions.values.reduce(0) { $0 + max(0, $1.count - 1) }
    }
}

extension CubeLesson {
    var completeFingertrickScript: String {
        moves.map { "\($0.notation) · \($0.fingertrick.hand.rawValue) / \($0.fingertrick.finger.rawValue): \($0.fingertrick.summary). \($0.fingertrick.tip)" }.joined(separator: "\n")
    }
}


