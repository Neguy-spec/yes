import Foundation

struct ChessPgnMove: Identifiable, Hashable, Sendable {
    let id: String
    let ply: Int
    let san: String
    let color: String
    let symbol: String
    let tone: String
    let note: String

    var display: String {
        let moveNumber = color == "White" ? (ply + 1) / 2 : ply / 2
        return "\(moveNumber)\(color == "White" ? "." : "...") \(san)"
    }
}

struct ChessPgnGame: Hashable, Sendable {
    let headers: [String: String]
    let moves: [ChessPgnMove]
    let result: String
    let raw: String

    var whiteName: String {
        headers["White"] ?? "White"
    }

    var blackName: String {
        headers["Black"] ?? "Black"
    }

    var eventName: String {
        headers["Event"] ?? "Untitled game"
    }

    var openingLine: String {
        String(moves.prefix(8).map(\.san).joined(separator: " "))
    }
}

struct ChessPgnInsight: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let symbol: String
    let tone: String
    let value: String
    let detail: String
}

enum ChessPgnAnalyzer {
    static func parse(_ pgn: String) -> ChessPgnGame {
        var headers: [String: String] = [:]
        let headerPattern = "\\[([A-Za-z0-9_]+)\\s+\"([^\"]*)\"\\]"
        if let regex = try? NSRegularExpression(pattern: headerPattern, options: []) {
            let range = NSRange(pgn.startIndex..., in: pgn)
            for match in regex.matches(in: pgn, options: [], range: range) {
                guard match.numberOfRanges >= 3,
                      let keyRange = Range(match.range(at: 1), in: pgn),
                      let valueRange = Range(match.range(at: 2), in: pgn) else { continue }
                headers[String(pgn[keyRange])] = String(pgn[valueRange])
            }
        }

        var body = pgn
        if let regex = try? NSRegularExpression(pattern: headerPattern, options: []) {
            let range = NSRange(body.startIndex..., in: body)
            body = regex.stringByReplacingMatches(in: body, options: [], range: range, withTemplate: " ")
        }
        if let regex = try? NSRegularExpression(pattern: "\\{[^}]*\\}", options: [.dotMatchesLineSeparators]) {
            let range = NSRange(body.startIndex..., in: body)
            body = regex.stringByReplacingMatches(in: body, options: [], range: range, withTemplate: " ")
        }
        body = removeVariations(body)
        if let regex = try? NSRegularExpression(pattern: "\\$[0-9]+", options: []) {
            let range = NSRange(body.startIndex..., in: body)
            body = regex.stringByReplacingMatches(in: body, options: [], range: range, withTemplate: " ")
        }
        if let regex = try? NSRegularExpression(pattern: "\\b[0-9]+\\.{1,3}\\s*", options: []) {
            let range = NSRange(body.startIndex..., in: body)
            body = regex.stringByReplacingMatches(in: body, options: [], range: range, withTemplate: " ")
        }

        var result = "*"
        for candidate in ["1/2-1/2", "1-0", "0-1"] {
            if body.contains(candidate) {
                result = candidate
                body = body.replacingOccurrences(of: candidate, with: " ")
                break
            }
        }

        let tokens = body.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        let moves = tokens.enumerated().compactMap { index, token -> ChessPgnMove? in
            guard isSAN(token) else { return nil }
            let ply = index + 1
            let color = ply % 2 == 1 ? "White" : "Black"
            let traits = traits(for: token)
            return ChessPgnMove(
                id: "ply-\(ply)-\(token)",
                ply: ply,
                san: token,
                color: color,
                symbol: traits.0,
                tone: traits.1,
                note: traits.2
            )
        }

        return ChessPgnGame(headers: headers, moves: moves, result: result, raw: pgn)
    }

    static func insights(for game: ChessPgnGame) -> [ChessPgnInsight] {
        let moves = game.moves
        let checks = moves.filter { $0.note.contains("check") || $0.note.contains("mate") }.count
        let captures = moves.filter { $0.note.contains("capture") }.count
        let castles = moves.filter { $0.note.contains("castle") }.count
        let center = moves.filter { $0.note.contains("center") }.count
        let development = moves.filter { $0.note.contains("develop") }.count
        let promotions = moves.filter { $0.note.contains("promotion") }.count
        let spark = min(99, 38 + checks * 8 + captures * 3 + castles * 6 + center * 2 + promotions * 9)

        return [
            ChessPgnInsight(
                id: "spark",
                title: "Spark",
                symbol: "bolt.fill",
                tone: "orange",
                value: "\(spark)",
                detail: "A local excitement score from checks, captures, castles, and center moves. It is a pattern read, not an engine evaluation."
            ),
            ChessPgnInsight(
                id: "king",
                title: "King Safety",
                symbol: "shield.fill",
                tone: "blue",
                value: "\(castles) castles",
                detail: castles == 0
                    ? "Neither side castled in this PGN. Check whether the kings stayed safe in the center."
                    : "Castling happened. Look at the pawn cover in front of each king before judging the attack."
            ),
            ChessPgnInsight(
                id: "center",
                title: "Center",
                symbol: "target",
                tone: "green",
                value: "\(center) pawn hits",
                detail: center >= 2
                    ? "Both sides fought for d4, e4, d5, and e5. That usually means open lines and faster development."
                    : "Few direct center pawn moves. Watch for a flank plan or a delayed break."
            ),
            ChessPgnInsight(
                id: "development",
                title: "Development",
                symbol: "crown",
                tone: "purple",
                value: "\(development) pieces",
                detail: development >= 4
                    ? "Knights and bishops moved early. Compare which side finished development first."
                    : "Few minor-piece moves. Count pawn moves to find who spent time on non-developing moves."
            ),
            ChessPgnInsight(
                id: "sharpness",
                title: "Sharpness",
                symbol: "flame.fill",
                tone: "red",
                value: "\(captures + checks) tactics",
                detail: captures + checks >= 4
                    ? "The position changed often. Recalculate forcing moves before copying a plan from this game."
                    : "The game stayed positional. Plans and pawn structure matter more than tactics here."
            ),
            ChessPgnInsight(
                id: "endgame",
                title: "Endgame",
                symbol: "sun.max.fill",
                tone: "teal",
                value: "\(promotions) promotions",
                detail: promotions == 0
                    ? "No promotion appears in the PGN. If pieces came off, think about king activity and passed pawns."
                    : "A promotion happened. Replay the last ten moves and find the passed pawn that decided the game."
            )
        ]
    }

    static func samplePGN() -> String {
        """
        [Event "Practice Game"]
        [White "You"]
        [Black "Training Partner"]

        1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. c3 Nf6 5. d3 d6 6. O-O O-O 7. Bg5 h6 8. Bh4 g5 9. Nxg5 hxg5 10. Bxg5 1-0
        """
    }

    private static func isSAN(_ token: String) -> Bool {
        if token == "O-O" || token == "O-O-O" || token == "o-o" || token == "o-o-o" { return true }
        guard let first = token.first else { return false }
        if "KQRBN".contains(first) { return true }
        if "abcdefgh".contains(first) { return true }
        return false
    }

    private static func traits(for san: String) -> (String, String, String) {
        if san.contains("O-O-O") || san.contains("o-o-o") {
            return ("figure.stand", "purple", "queenside castle")
        }
        if san.contains("O-O") || san.contains("o-o") {
            return ("figure.stand", "blue", "kingside castle")
        }
        if san.contains("=") {
            return ("arrow.up.circle.fill", "green", "promotion")
        }
        if san.hasSuffix("#") {
            return ("crown.fill", "red", "checkmate")
        }
        if san.hasSuffix("+") {
            return ("exclamationmark.triangle.fill", "orange", "check")
        }
        if san.contains("x") {
            return ("xmark.circle.fill", "red", "capture")
        }
        if ["e4", "e5", "d4", "d5"].contains(san) {
            return ("target", "green", "center pawn")
        }
        if let first = san.first, "NBRQ".contains(first) {
            return ("cube.fill", "purple", "development")
        }
        if let first = san.first, "abcdefgh".contains(first) {
            return ("circle.fill", "blue", "pawn move")
        }
        return ("circle", "gray", "move")
    }

    private static func removeVariations(_ input: String) -> String {
        var output = ""
        var depth = 0
        for character in input {
            if character == "(" {
                depth += 1
                continue
            }
            if character == ")" {
                depth = max(0, depth - 1)
                continue
            }
            if depth == 0 {
                output.append(character)
            } else {
                output.append(" ")
            }
        }
        return output
    }
}


