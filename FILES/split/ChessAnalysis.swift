import SwiftUI
import UIKit

struct ChessAnalysisView: View {
    @EnvironmentObject private var store: ChessSaveStore

    @State private var pgn: String = ChessPgnAnalyzer.samplePGN()
    @State private var game: ChessPgnGame = ChessPgnAnalyzer.parse(ChessPgnAnalyzer.samplePGN())
    @State private var copied: Bool = false
    @State private var showMoveList: Bool = true

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                introCard
                inputCard
                if !game.moves.isEmpty {
                    gameHeader
                    copySummaryButton
                    insightsGrid
                    moveListToggle
                    if showMoveList { moveList }
                } else {
                    emptyCard
                }
            }
            .padding()
        }
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("PGN read", systemImage: "doc.text.magnifyingglass")
                .font(.headline)
                .foregroundColor(RahhStyle.accent)
            Text("Paste a PGN for an offline pattern read plus Brilliant / Best / Mistake / Blunder move tags. No account, no paid board editor. Engine-grade evaluation needs a Stockfish or Maia provider; the tags here are heuristic.")
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(spacing: 10) {
                Label("Pattern scan", systemImage: "eye.fill")
                Label("PGN only", systemImage: "doc.on.doc")
                Label("Offline", systemImage: "wifi.slash")
            }
            .font(.caption2.weight(.semibold))
            .foregroundColor(.blue)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .rahhPanel()
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(RahhStyle.accent)
                .frame(width: 3)
        }
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("PGN")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: { pgn = ChessPgnAnalyzer.samplePGN(); analyze() }) {
                    Label("Sample", systemImage: "sparkles")
                        .font(.caption2.weight(.bold))
                }
                Button(action: { pastePGN() }) {
                    Label("Paste", systemImage: "arrow.down.doc")
                        .font(.caption2.weight(.bold))
                }
                Button(action: { copyPGN() }) {
                    Label(copied ? "Copied" : "Copy PGN", systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc")
                        .font(.caption2.weight(.bold))
                }
                Button(action: { store.addPGN(pgn); copied = true }) {
                    Label("Save", systemImage: "square.and.arrow.down")
                        .font(.caption2.weight(.bold))
                }
            }

            TextEditor(text: $pgn)
                .frame(minHeight: 130)
                .font(.caption.monospaced())
                .padding(8)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(6)

            Button(action: { analyze() }) {
                Label("Analyze PGN", systemImage: "waveform.path.ecg")
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 42)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(6)
            }
        }
        .padding(14)
        .rahhPanel()
        .cornerRadius(6)
    }

    private var gameHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(game.eventName)
                .font(.headline)
            Text("\(game.whiteName) vs \(game.blackName) · \(game.result)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("\(game.moves.count) half-moves · \(game.openingLine)")
                .font(.caption.monospaced())
                .foregroundColor(.accentColor)
                .lineLimit(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var copySummaryButton: some View {
        Button(action: { copySummary() }) {
            HStack {
                Label(copied ? "Scan Copied" : "Copy Flash Scan", systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc.fill")
                    .font(.caption.weight(.bold))
                Spacer()
                Text("free · offline")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 40)
            .padding(.horizontal, 12)
            .background(RahhStyle.accent.opacity(0.10))
            .foregroundColor(copied ? .green : RahhStyle.accent)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }

    private var insightsGrid: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(ChessPgnAnalyzer.insights(for: game)) { insight in
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 11)
                                .fill(color(for: insight.tone).opacity(0.20))
                                .frame(width: 38, height: 38)
                            Image(systemName: insight.symbol)
                                .font(.title3)
                                .foregroundColor(color(for: insight.tone))
                        }
                        Spacer()
                        Text(insight.value)
                            .font(.caption.weight(.bold))
                            .foregroundColor(color(for: insight.tone))
                    }
                    Text(insight.title)
                        .font(.subheadline.weight(.bold))
                    Text(insight.detail)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .rahhPanel()
                .cornerRadius(6)
            }
        }
    }

    private var moveListToggle: some View {
        Button(action: { showMoveList.toggle() }) {
            HStack {
                Label("Move-by-Move Flash Tags", systemImage: "list.bullet.rectangle")
                    .font(.subheadline.weight(.bold))
                Spacer()
                Image(systemName: showMoveList ? "chevron.up" : "chevron.down")
                    .font(.caption.weight(.bold))
            }
            .foregroundColor(.primary)
        }
    }

    private var moveList: some View {
        LazyVStack(spacing: 8) {
            ForEach(game.moves) { move in
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 9)
                            .fill(color(for: move.tone).opacity(0.18))
                            .frame(width: 32, height: 32)
                        Image(systemName: move.symbol)
                            .font(.caption.weight(.bold))
                            .foregroundColor(color(for: move.tone))
                    }
                    Text(move.display)
                        .font(.caption.monospaced().weight(.semibold))
                        .frame(width: 58, alignment: .leading)
                    Text(move.note)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer(minLength: 0)
                    Text(move.grade)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(move.gradeColor)
                    Text(move.color)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(move.color == "White" ? .blue : RahhStyle.accent)
                }
                .padding(10)
                .rahhPanel()
                .cornerRadius(6)
            }
        }
    }

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("No moves found", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.orange)
            Text("Paste a PGN with moves such as 1. e4 e5 2. Nf3 Nc6, then tap Analyze PGN.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.orange.opacity(0.10))
        .cornerRadius(6)
    }

    private func analyze() {
        game = ChessPgnAnalyzer.parse(pgn)
        copied = false
    }

    private func pastePGN() {
        if let pasted = UIPasteboard.general.string, !pasted.isEmpty {
            pgn = pasted
            analyze()
        }
    }

    private func copyPGN() {
        UIPasteboard.general.string = pgn
        copied = true
    }

    private func copySummary() {
        let lines = ChessPgnAnalyzer.insights(for: game).map { "\($0.title): \($0.value) — \($0.detail)" }
        let summary = """
        \(game.eventName)
        \(game.whiteName) vs \(game.blackName) · \(game.result)
        \(game.openingLine)

        \(lines.joined(separator: "\n"))

        PGN:
        \(pgn)
        """
        UIPasteboard.general.string = summary
        copied = true
    }

    private func color(for tone: String) -> Color {
        switch tone {
        case "orange": return .orange
        case "blue": return .blue
        case "green": return .green
        case "purple": return RahhStyle.accent
        case "red": return .red
        case "teal": return .teal
        default: return .gray
        }
    }
}


import SwiftUI

enum ChessMiddleTheme: String, CaseIterable, Identifiable {
    case pawnStructure
    case attack
    case defense
    case piecePlay
    case transition

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pawnStructure: return "Pawn Structure"
        case .attack: return "Attack"
        case .defense: return "Defense"
        case .piecePlay: return "Piece Play"
        case .transition: return "Transition"
        }
    }

    var icon: String {
        switch self {
        case .pawnStructure: return "square.grid.2x2.fill"
        case .attack: return "flame.fill"
        case .defense: return "shield.fill"
        case .piecePlay: return "crown"
        case .transition: return "arrow.right.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .pawnStructure: return .blue
        case .attack: return .red
        case .defense: return .green
        case .piecePlay: return RahhStyle.accent
        case .transition: return .teal
        }
    }

    var focus: String {
        switch self {
        case .pawnStructure: return "Pawn shapes decide which plans exist. Learn the break, the target, and the bad square."
        case .attack: return "Attack only when the center, piece count, and king safety justify it."
        case .defense: return "Defense is a plan, not passive waiting. Trade, relocate, and strike the base."
        case .piecePlay: return "Improve the worst piece first. Outposts, bishop pair, and rook files create plans."
        case .transition: return "Know when to trade down, push a pawn, or change the structure to win."
        }
    }
}

struct ChessMiddlegamePlan: Identifiable, Hashable {
    let id: String
    let title: String
    let theme: ChessMiddleTheme
    let trigger: String
    let shape: String
    let plan: String
    let candidates: [String]
    let drill: String
    let trap: String
}

extension ChessLabData {
    static let openings: [ChessOpening] = coreOpenings + advancedOpenings + chessComExtras
    static let bots: [ChessBotGuide] = coreBots + modernBots

    static let advancedOpenings: [ChessOpening] = [
        ChessOpening(
            id: "four-knights",
            name: "Four Knights Game",
            family: .openGames,
            moves: "1.e4 e5 2.Nf3 Nc6 3.Nc3 Nf6",
            shape: "Symmetrical development with early piece trades available.",
            whitePlan: "Castle, play d4 at the right moment, and use the Bb5 pin before trading.",
            blackPlan: "Develop Bc5 or Bb4, castle, and hit the center with ...d6 or ...d5.",
            followUps: ["Spanish Four Knights: 4.Bb5 Bb4 5.O-O O-O", "Trade carefully; equal pieces do not mean equal pawn structure.", "If White plays d4 early, make it a real central fight."],
            trap: "Do not trade every piece. A symmetrical structure rewards patient piece play."
        ),
        ChessOpening(
            id: "vienna",
            name: "Vienna Game",
            family: .openGames,
            moves: "1.e4 e5 2.Nc3 Nf6 3.f4",
            shape: "Direct fight for e5 and kingside space.",
            whitePlan: "Support f4 with Nf3, castle, and aim for a kingside attack with d3 and Qe1.",
            blackPlan: "Counter with ...exf4, ...d5, and quick development; hit the e4 pawn.",
            followUps: ["Vienna Gambit: 3.f4 exf4 4.Nf3", "If Black takes on f4, recapture with Nf3 and develop.", "The f-pawn moves early, so watch the king diagonal."],
            trap: "Do not push f5 without a development lead. The center can punish it."
        ),
        ChessOpening(
            id: "danish",
            name: "Danish Gambit",
            family: .openGames,
            moves: "1.e4 e5 2.d4 exd4 3.c3",
            shape: "White offers pawns for rapid development and an open center.",
            whitePlan: "Take back with cxd4, develop Bc4 and Nf3, castle, then strike f7.",
            blackPlan: "Return one pawn with ...d5 or ...Nf6, develop, and castle out of the center.",
            followUps: ["Accept: 3...dxc3 4.Bc4 cxb2 5.Bxb2", "Decline with 3...d5 to keep a solid center.", "Development is the compensation; trade queens only if it helps you."],
            trap: "Grabbing pawns with Black is dangerous if it delays castling."
        ),
        ChessOpening(
            id: "philidor",
            name: "Philidor Defense",
            family: .openGames,
            moves: "1.e4 e5 2.Nf3 d6",
            shape: "Solid but passive; Black prepares ...Nbd7 and ...f5.",
            whitePlan: "Take the center with d4, develop Bc4 and O-O, then press the d6 pawn.",
            blackPlan: "Develop ...Nbd7, ...Be7, castle, and only then play ...f5.",
            followUps: ["Main line: 3.d4 exd4 4.Nxd4 Nf6 5.Nc3 Be7", "If Black plays ...f5 too early, the king stays exposed.", "White should not overextend if Black castles solidly."],
            trap: "...f5 before development can leave the e6 square and king weak."
        ),
        ChessOpening(
            id: "sicilian-classical",
            name: "Sicilian Classical",
            family: .semiOpen,
            moves: "1.e4 c5 2.Nf3 d6 3.d4 cxd4 4.Nxd4 Nf6 5.Nc3 Nc6",
            shape: "Solid Sicilian development with ...e6 or ...g6 to follow.",
            whitePlan: "Be3, f3, Qd2, castle long in the Classical, then pawn storm.",
            blackPlan: "Play ...e6 and ...Be7, castle, and prepare ...d5 or ...b5.",
            followUps: ["Classical main line: 6.Be3 e6 7.Be2 Be7 8.O-O O-O", "Against long castling, push ...b5 quickly.", "If White plays Be2 and short castles, equalize with ...d5."],
            trap: "Do not hurry ...a6 if White has not shown the attacking setup."
        ),
        ChessOpening(
            id: "sicilian-taimanov",
            name: "Sicilian Taimanov",
            family: .semiOpen,
            moves: "1.e4 c5 2.Nf3 e6 3.d4 cxd4 4.Nxd4 Nc6",
            shape: "Flexible ...e6 Sicilian with queenside counterplay.",
            whitePlan: "Nc3, Be3 or Be2, short castle, then f4 or e5 depending on Black's setup.",
            blackPlan: "Develop ...Nge7, ...a6, ...b5, and castle once the center is stable.",
            followUps: ["Taimanov main line: 5.Nc3 a6 6.Be3 Nf6", "If White castles long, answer with ...b5 and ...Qa5.", "Be ready for the endgame after queen trades."],
            trap: "...Nf6 can invite e5; know where the knight goes after the pawn push."
        ),
        ChessOpening(
            id: "sicilian-kan",
            name: "Sicilian Kan",
            family: .semiOpen,
            moves: "1.e4 c5 2.Nf3 e6 3.d4 cxd4 4.Nxd4 a6",
            shape: "Early ...a6 keeps b5 available and avoids some Sicilian tactics.",
            whitePlan: "Nc3, Be3, Bd3, short castle, then f4 or Qf3.",
            blackPlan: "Play ...Nf6, ...Qc7, ...b5, and develop the bishop to b7.",
            followUps: ["Kan main line: 5.Nc3 Qc7 6.Bd3 Nf6", "The ...b5 push is the main source of counterplay.", "Avoid wasting time on ...h6 unless it stops a real pin."],
            trap: "A early ...a6 is useful only if you follow with ...b5 or ...Qc7."
        ),
        ChessOpening(
            id: "accelerated-dragon",
            name: "Accelerated Dragon",
            family: .semiOpen,
            moves: "1.e4 c5 2.Nf3 Nc6 3.d4 cxd4 4.Nxd4 g6",
            shape: "Dragon setup without committing to ...d6 yet.",
            whitePlan: "Nc3, Be3, Qd2, and choose between long castling and the Maroczy Bind with c4.",
            blackPlan: "...Bg7, ...Nf6, O-O, and prepare ...d5 when the center allows it.",
            followUps: ["Maroczy Bind: 5.c4 Nf6 6.Nc3 Bg7", "If White skips c4, aim for ...d5 and open the center.", "Against long castling, use ...b5 and ...Rb8."],
            trap: "Do not play ...d5 if it loses a pawn and leaves the queenside weak."
        ),
        ChessOpening(
            id: "modern-defense",
            name: "Modern Defense",
            family: .semiOpen,
            moves: "1.e4 g6 2.d4 Bg7 3.Nf3 d6",
            shape: "Fianchetto structure with flexible central breaks.",
            whitePlan: "Build a broad center, castle, and choose c4 or Be3 depending on Black's break.",
            blackPlan: "...Nf6, O-O, ...c6 or ...c5, and strike the center from the flank.",
            followUps: ["Avoid transposing blindly into a bad King's Indian.", "If White plays c4, prepare ...c5 or ...e5.", "The bishop on g7 is strong only when the center opens."],
            trap: "Do not fianchetto and then never challenge the center."
        ),
        ChessOpening(
            id: "smith-morra",
            name: "Smith-Morra Gambit",
            family: .semiOpen,
            moves: "1.e4 c5 2.Nf3 Nc6 3.d4 cxd4 4.c3",
            shape: "White gives a pawn for fast development against the Sicilian.",
            whitePlan: "Recapture with cxd4, develop Bc4 and Nf3, castle, and use the open c-file.",
            blackPlan: "Accept with ...dxc3, develop quickly, and return the pawn at the right moment.",
            followUps: ["Accepted: 4...dxc3 5.Nxc3 d6 6.Bc4", "Decline with 4...d5 to keep structure.", "If you accept, do not spend three moves guarding the extra pawn."],
            trap: "Black's extra c-pawn is dangerous only if Black develops around it."
        ),
        ChessOpening(
            id: "semi-slav",
            name: "Semi-Slav Defense",
            family: .closedGames,
            moves: "1.d4 d5 2.c4 e6 3.Nc3 c6 4.Nf3 Nf6 5.e3",
            shape: "Solid Slav plus e6; rich middlegames and sharp gambits.",
            whitePlan: "Bd3, O-O, Re1, and prepare e4 or a minority attack on the queenside.",
            blackPlan: "...dxc4, ...b5, and hold the queenside; prepare ...c5 at the right time.",
            followUps: ["Moscow Gambit: 5.Bg5 h6 6.Bh4", "Anti-Moscow: 5.Bg5 h6 6.Bxf6", "If White plays e3, the main break is ...c5 or ...dxc4."],
            trap: "Taking on c4 commits you to defending b5. Know the follow-up first."
        ),
        ChessOpening(
            id: "benoni",
            name: "Benoni Defense",
            family: .closedGames,
            moves: "1.d4 Nf6 2.c4 e6 3.Nf3 c5 4.d5",
            shape: "Asymmetric pawn race after Black invites d5.",
            whitePlan: "Take space with e4 and f4, castle, and target the d6 pawn.",
            blackPlan: "...exd5, ...g6, ...Bg7, O-O, and prepare ...b5 or ...f5.",
            followUps: ["Modern Benoni: 4...exd5 5.cxd5 d6 6.e4 g6", "White can also play the Taimanov with e4 and f4.", "Black's main break is ...b5; do not forget ...Nbd7."],
            trap: "Do not play ...e6 and ...c5 if you are not ready for d5."
        ),
        ChessOpening(
            id: "benko",
            name: "Benko Gambit",
            family: .closedGames,
            moves: "1.d4 Nf6 2.c4 c5 3.d5 b5",
            shape: "Black gives a wing pawn for long-term a-file pressure.",
            whitePlan: "Accept with cxb5, develop normally, and challenge the a-file with a4 or Rb1.",
            blackPlan: "...g6, ...Bg7, O-O, ...a6, and use the a- and b-files.",
            followUps: ["Accepted: 4.cxb5 a6 5.bxa6 Bxa6", "If White declines with Nf3, play ...a6 and keep the tension.", "The compensation is positional; do not rush to win the pawn back."],
            trap: "Trading too many pieces can kill the gambit compensation."
        ),
        ChessOpening(
            id: "dutch",
            name: "Dutch Defense",
            family: .closedGames,
            moves: "1.d4 f5",
            shape: "Black fights for e4 and creates an immediate kingside target.",
            whitePlan: "Play g3 and Bg2, challenge e4, and target the weakened e6 square.",
            blackPlan: "...Nf6, ...e6, ...Be7, O-O, and prepare ...d6 or ...d5.",
            followUps: ["Classical Dutch: 2.g3 Nf6 3.Bg2 e6", "Stonewall: ...d5, ...e6, ...c6 and a solid center.", "Against the Stonewall, target e6 with c4 and Nc3."],
            trap: "The f5 pawn creates attacking chances and a king weakness at the same time."
        ),
        ChessOpening(
            id: "bogo-indian",
            name: "Bogo-Indian Defense",
            family: .indian,
            moves: "1.d4 Nf6 2.c4 e6 3.Nf3 Bb4+",
            shape: "Early bishop check forces a structural decision.",
            whitePlan: "Choose Nbd2 or Bd2, keep c4 strong, and build with e3 and O-O.",
            blackPlan: "Trade the bishop if it helps, then play ...b6 or ...c5 and fight the center.",
            followUps: ["3...Bb4+ 4.Nbd2 O-O", "If White plays Bd2, the trade eases Black's development.", "Black should still prepare ...d5 or ...c5."],
            trap: "Checking is not a plan. Do not trade the bishop and then leave the center to White."
        ),
        ChessOpening(
            id: "old-indian",
            name: "Old Indian Defense",
            family: .indian,
            moves: "1.d4 Nf6 2.c4 d6",
            shape: "Solid setup with ...e5 or ...c5 coming later.",
            whitePlan: "Nf3, Nc3, e4, and use the extra space for a queenside or kingside plan.",
            blackPlan: "...Nbd7, ...e5, ...Be7, O-O, and challenge d4 with ...exd4.",
            followUps: ["Main line: 3.Nf3 Nbd7 4.Nc3 e5", "If White closes the center, prepare ...c6 and ...b5.", "The bishop on c8 belongs on b7 or g4."],
            trap: "Playing ...d6 without a follow-up gives White a free center."
        ),
        ChessOpening(
            id: "trompowsky",
            name: "Trompowsky Attack",
            family: .closedGames,
            moves: "1.d4 Nf6 2.Bg5",
            shape: "White pins the knight and accepts unusual structures.",
            whitePlan: "Take on f6 if it damages Black, then build with e3, c4, Nc3, and Qd3.",
            blackPlan: "...e6, ...d5, ...Be7, and challenge the bishop with ...h6 or ...Ne4.",
            followUps: ["2...e6 3.e3 c5 4.c3", "If Black plays ...Ne4, hit it with f3 or Qd3.", "The bishop pair is useful only if pawns open lines."],
            trap: "Do not trade Bg5 for a knight without a structural gain."
        ),
        ChessOpening(
            id: "jobava-london",
            name: "Jobava London",
            family: .closedGames,
            moves: "1.d4 d5 2.Nc3 Nf6 3.Bf4",
            shape: "London-style development with an early knight on c3.",
            whitePlan: "Qd2, O-O-O or O-O, f3, e4, and a direct attack if Black castles long.",
            blackPlan: "...e6, ...c5, ...Nc6, and hit the center before White's attack arrives.",
            followUps: ["If Black plays ...Bf5, challenge it with f3 and g4.", "Against ...g6, prepare h4 and Qd2.", "...c5 is the main central break."],
            trap: "Do not attack on the wing while the center is still unchallenged."
        )
    ]

    static let modernBots: [ChessBotGuide] = [
        ChessBotGuide(
            id: "maia3",
            name: "Maia-3 Chessformer",
            role: "Newest human-like model · 2026",
            settings: "Skill range 600–2600 · checkpoints 5M / 23M / 79M · run with maia3-uci.",
            use: "Use Maia-3 as the main sparring partner. It predicts the human move 57.1% of the time on the standard test set.",
            warning: "It predicts human moves, not objectively best moves. The 79M model is strongest but needs more compute.",
            color: RahhStyle.accent
        ),
        ChessBotGuide(
            id: "maia3-5m",
            name: "Maia-3 5M",
            role: "Everyday UCI human model",
            settings: "Default checkpoint · runs on ordinary hardware · first run downloads and caches weights.",
            use: "Start here. It is the fastest way to practice against modern human-style play in a GUI.",
            warning: "Lower compute does not mean easier; the skill target still controls the style.",
            color: RahhStyle.accent
        ),
        ChessBotGuide(
            id: "maia3-23m",
            name: "Maia-3 23M",
            role: "Stronger human model",
            settings: "Middle checkpoint · use when 5M feels too predictable.",
            use: "Play one game at 5M and one at 23M with the same target rating. Compare which mistakes punish you.",
            warning: "More accurate human prediction can feel harsher without being objectively stronger.",
            color: .indigo
        ),
        ChessBotGuide(
            id: "maia3-79m",
            name: "Maia-3 79M",
            role: "Highest-accuracy human model",
            settings: "Largest checkpoint · UofTCSSLab/Maia3-79M · AGPL-3.0.",
            use: "Use for serious review of human patterns after you understand the smaller models.",
            warning: "Heavy model. Check hardware before choosing it for long sessions.",
            color: .pink
        ),
        ChessBotGuide(
            id: "maia2",
            name: "Maia-2",
            role: "Legacy unified human model",
            settings: "MIT · NeurIPS 2024 · unified skill-aware model · bundled CoreML rapid weights.",
            use: "Bundled offline for human-style bot moves. Optional online endpoint and original checkpoint downloads are available in Engines.",
            warning: "Maia-2 predicts human choices, not best moves. Use Stockfish grading for objective checks.",
            color: .blue
        ),
        ChessBotGuide(
            id: "maia1-bots",
            name: "Maia-1 Bots",
            role: "Classic human-rating bots",
            settings: "maia1 ≈ 1100 · maia5 ≈ 1500 · maia9 ≈ 1900 on Lichess.",
            use: "Use the bot nearest your rating. These are the classic human-mistake opponents.",
            warning: "Maia-1 bots use opening books and can repeat the same line. Variety is limited.",
            color: .orange
        ),
        ChessBotGuide(
            id: "maia-mystery",
            name: "MaiaMystery",
            role: "Experimental Lichess bot",
            settings: "Lichess testing bot for new Maia versions.",
            use: "Play it occasionally to see new behavior before it appears in a numbered release.",
            warning: "It is a test bot. Do not build a repertoire around its exact choices.",
            color: .teal
        ),
        ChessBotGuide(
            id: "stockfish19",
            name: "Stockfish 19",
            role: "Objective microscope",
            settings: "Small network about 1.2 MB · depth 18 in roughly 3.1 seconds on desktop.",
            use: "Check your own analysis first, then ask Stockfish what you missed. Focus on one turning point.",
            warning: "Best play is not the same as useful teaching. Explain the move before you copy it.",
            color: .green
        ),
        ChessBotGuide(
            id: "maia-platform",
            name: "Maia Platform Analysis",
            role: "Human + engine review",
            settings: "Insight Panel · Moves by Rating · Blunder Meter · Maia-3 with Stockfish.",
            use: "Use Moves by Rating to see what players at your level would choose, then use the Blunder Meter to find hard positions.",
            warning: "A common human move can still be a mistake. Let the engine check tactics.",
            color: .red
        )
    ]

    static let middlegamePlans: [ChessMiddlegamePlan] = [
        ChessMiddlegamePlan(
            id: "iqp",
            title: "Isolated Queen Pawn",
            theme: .pawnStructure,
            trigger: "You have a lone d-pawn or c-pawn and open files around it.",
            shape: "The isolated pawn gives space and attack chances, but it is a long-term target.",
            plan: "Use the extra space for an attack. Put a knight on the outpost in front, activate rooks on open files, and trade pieces only when the pawn is not the last target.",
            candidates: ["Nf5 or Nxd5 into the outpost", "Rd1 to support the pawn", "Qd3 and an eventual kingside push", "Trade queens if you gain a healthy structure"],
            drill: "Play ten positions with an IQP and score each game by whether you used the attack before the pawn fell.",
            trap: "Trading pieces automatically can leave you defending a weak pawn with no compensation."
        ),
        ChessMiddlegamePlan(
            id: "hanging-pawns",
            title: "Hanging Pawns",
            theme: .pawnStructure,
            trigger: "You own adjacent c- and d-pawns with no pawn support.",
            shape: "Dynamic pawns that can advance, but they become targets if the position simplifies.",
            plan: "Keep pieces on the board, advance one pawn at the right moment, and use the open files for rook activity.",
            candidates: ["d5 to create a passed pawn", "c5 to gain space", "Rfd1 or Rac1", "Prevent the opponent's blockade"],
            drill: "From each position, write down which pawn you want to push and why before moving.",
            trap: "Do not push both pawns at once. One break should be supported by pieces."
        ),
        ChessMiddlegamePlan(
            id: "minority-attack",
            title: "Minority Attack",
            theme: .pawnStructure,
            trigger: "You have fewer queenside pawns but more central space, often in the Caro or Slav.",
            shape: "Push a smaller pawn group to create a target in the opponent's majority.",
            plan: "Play b4-b5, trade a pawn, and leave the opponent with a weak c6 pawn. Keep the center stable before advancing.",
            candidates: ["b4 then b5", "Rc1 and Qd3", "a4 to fix the queenside", "Nf3-e5 if the center allows"],
            drill: "Set up the Slav structure and practice the b4-b5 break for both sides.",
            trap: "Launching the attack while the center is unstable gives the opponent counterplay."
        ),
        ChessMiddlegamePlan(
            id: "doubled-pawns",
            title: "Doubled Pawns",
            theme: .pawnStructure,
            trigger: "Your pawns are doubled on a file after a capture.",
            shape: "One file is static; the adjacent files often become your communication lines.",
            plan: "Use the half-open neighbor files, trade into a favorable ending if the doubled pawn is not weak, and avoid defending it passively forever.",
            candidates: ["Rf1 or Rc1 on the open file", "Advance the front pawn to remove the target", "Trade one pair of pieces", "Target the opponent's base pawn"],
            drill: "Review ten games where a doubled pawn won or lost; name the exact trade that changed its value.",
            trap: "Doubled pawns are not always bad. They are bad when they cannot move and cannot be defended."
        ),
        ChessMiddlegamePlan(
            id: "backward-pawn",
            title: "Backward Pawn",
            theme: .pawnStructure,
            trigger: "A pawn sits behind its neighbors on an open file.",
            shape: "It cannot advance safely and becomes a permanent target.",
            plan: "Defend it once, then create counterplay elsewhere. If you are the attacker, blockade it and double on the file.",
            candidates: ["Rd1 or Rf1", "Knight on the blockading square", "Push the neighboring pawn to change the structure", "Trade off the defender"],
            drill: "Play both sides of a backward-pawn position and note which plan wins more often.",
            trap: "Over-defending a weak pawn wastes pieces. Counterplay is often better."
        ),
        ChessMiddlegamePlan(
            id: "opposite-side-castling",
            title: "Opposite-Side Castling Attack",
            theme: .attack,
            trigger: "Kings are on opposite wings and pawn storms are available.",
            shape: "The side with the faster, safer pawn break usually wins the race.",
            plan: "Count tempo before pushing. Use your pawns as shields first, then break with g4/h4 or b4/c4 when your king is covered.",
            candidates: ["h4-h5 or g4-g5", "b4-b5 or c4-c5", "Bring the queen to the attack", "Rook lift along the second rank"],
            drill: "For each position, count pawn moves to the king and piece attackers before choosing a wing.",
            trap: "Pushing pawns in front of your own king without a concrete break is a gift to the opponent."
        ),
        ChessMiddlegamePlan(
            id: "king-in-center",
            title: "King in the Center",
            theme: .attack,
            trigger: "The opponent's king has not castled or cannot castle.",
            shape: "Open lines matter more than a slow pawn storm.",
            plan: "Open the center with a pawn break, bring the queen and rooks, and avoid spending time on harmless wing moves.",
            candidates: ["d4-d5 or e4-e5 break", "Qb3 or Qd4", "Rd1 and Rc1", "Check first, then bring another piece"],
            drill: "Practice finding the fastest central break in ten positions with an exposed king.",
            trap: "Do not launch a wing attack while the king is still in the center. Open lines first."
        ),
        ChessMiddlegamePlan(
            id: "kingside-pawn-storm",
            title: "Kingside Pawn Storm",
            theme: .attack,
            trigger: "You have a space advantage and a stable center, and the opponent castled kingside.",
            shape: "Pawns strip the king cover while pieces support the advance.",
            plan: "Advance h4-h5 or g4-g5 only after placing pieces on good squares. Keep at least one pawn as a shield for your own king.",
            candidates: ["h4 then h5", "g4 with Nf3-h4", "Qd3 and O-O-O", "Sacrifice on h5 if lines open"],
            drill: "Play the attack, then replay and mark the move where the center became safe enough to push.",
            trap: "A pawn storm without central control usually loses to a counterattack in the center."
        ),
        ChessMiddlegamePlan(
            id: "rook-lift",
            title: "Rook Lift",
            theme: .attack,
            trigger: "A rook can reach the third rank and join a kingside or queenside attack.",
            shape: "The rook becomes an attacker without abandoning its defensive job.",
            plan: "Use Rh3 or Rb3 after castling, then double or swing the second rook. Bring the queen last so the attack has pieces behind it.",
            candidates: ["Rh3 or Rb3", "Rg3 or Rc3", "Doubling on the file", "Qh5 or Qb3 after the rook arrives"],
            drill: "Find the best square for the last piece to join the attack in ten positions.",
            trap: "A rook lift that ignores the opponent's counterattack in the center loses time."
        ),
        ChessMiddlegamePlan(
            id: "defend-under-attack",
            title: "Defend Under Attack",
            theme: .defense,
            trigger: "The opponent has a pawn storm or piece attack against your king.",
            shape: "Defense means reducing attackers, not just moving the king.",
            plan: "Trade the attacking pieces, meet the pawn push with a central break, and keep a safe square for the king.",
            candidates: ["Trade queens or the key attacking knight", "Counter in the center", "h3 or a3 to stop the pawn", "King step to a safe square"],
            drill: "Take ten attacked positions and find the trade that lowers the number of enemy attackers.",
            trap: "Running with the king before opening lines is better than blocking with pawns that can be pushed again."
        ),
        ChessMiddlegamePlan(
            id: "bad-bishop",
            title: "Fix the Bad Bishop",
            theme: .defense,
            trigger: "Your bishop is blocked by your own pawns on the same color.",
            shape: "A passive bishop makes the whole position hard to play.",
            plan: "Change the pawn color complex, trade the bishop for a knight, or reroute it through a long diagonal.",
            candidates: ["Advance the blocking pawn", "Bf1-e2-f3", "Trade bishop for knight", "Play ...b6 and ...Bb7 for Black"],
            drill: "Find your worst piece in ten positions before choosing a move.",
            trap: "Do not spend four moves saving a bishop when a pawn break would free it in one."
        ),
        ChessMiddlegamePlan(
            id: "cramped-position",
            title: "Uncramp a Position",
            theme: .defense,
            trigger: "Your pieces have no good squares and the opponent has more space.",
            shape: "Space isolates your pieces and makes defense difficult.",
            plan: "Aim for one freeing pawn break, trade a pair of pieces, and improve the worst piece first.",
            candidates: ["...c5 or ...d5 break", "Trade queens", "Nf6-e8-d6 or Nd7-b6", "Rook to an open file"],
            drill: "Practice choosing the freeing break rather than making waiting moves.",
            trap: "Passive waiting moves in a cramped position slowly lose. The break must come."
        ),
        ChessMiddlegamePlan(
            id: "worst-piece",
            title: "Improve the Worst Piece",
            theme: .piecePlay,
            trigger: "No tactic is available and you need a planning move.",
            shape: "The weakest piece usually limits the whole position.",
            plan: "Find the piece with the fewest useful squares. Give it a file, diagonal, or outpost, then check whether the opponent's worst piece is worse.",
            candidates: ["Rook to the open file", "Knight to an outpost", "Bishop to the long diagonal", "Queen off the back rank"],
            drill: "Name your worst piece on every quiet move for ten games.",
            trap: "Improving a piece that is already good is usually a wasted tempo."
        ),
        ChessMiddlegamePlan(
            id: "knight-outpost",
            title: "Knight Outpost",
            theme: .piecePlay,
            trigger: "A defended square on the fourth or fifth rank cannot be attacked by a pawn.",
            shape: "A strong knight dominates squares that the opponent cannot challenge with pawns.",
            plan: "Put the knight there, support it with a pawn, and use its pressure to win another square or force a favorable trade.",
            candidates: ["Nf5 or Nd5", "Support with e4 or g4", "Trade the bishop that can remove it", "Target nearby pawns"],
            drill: "Find all pawn-proof outposts in ten positions and rank them by influence.",
            trap: "An outpost that can be captured immediately is not an outpost. Check defenders first."
        ),
        ChessMiddlegamePlan(
            id: "bishop-pair",
            title: "Use the Bishop Pair",
            theme: .piecePlay,
            trigger: "You own both bishops while the opponent has one or none.",
            shape: "Two bishops favor open positions and long-term pressure on both color complexes.",
            plan: "Open lines, avoid unnecessary trades, and place the bishops on different diagonals that attack the same target.",
            candidates: ["Play d4 or e4 to open lines", "Bishops on g2 and b7", "Trade one bishop only for a clear gain", "Target weak pawns on both colors"],
            drill: "Compare your bishop activity before and after each pawn break in ten games.",
            trap: "Keeping bishops in a closed position does nothing. Open the board first."
        ),
        ChessMiddlegamePlan(
            id: "trade-into-ending",
            title: "Trade Into a Won Ending",
            theme: .transition,
            trigger: "You are up material or own a clearly better pawn structure.",
            shape: "Simplification converts an advantage into a manageable ending.",
            plan: "Trade pieces, not pawns. Keep the opponent's weaknesses and activate the king before the final capture.",
            candidates: ["Trade queens", "Trade the opponent's most active piece", "Keep your passed pawn", "King to the center"],
            drill: "From ten middlegame positions, list which piece you would trade and which pawn you must keep.",
            trap: "Trading pawns can remove your winning edge even while pieces come off."
        ),
        ChessMiddlegamePlan(
            id: "passed-pawn-race",
            title: "Passed Pawn Race",
            theme: .transition,
            trigger: "Both sides have advanced passers and kings are far away.",
            shape: "Calculation matters more than general principles.",
            plan: "Count the race, check king support, and look for a check that gains a tempo without stopping your own pawn.",
            candidates: ["Push the unprotected passer", "Use a rook behind the pawn", "King toward the pawn", "Check to gain a move"],
            drill: "Solve ten pawn-race positions by writing the move count before and after each check.",
            trap: "Pushing the same pawn automatically can lose if the opponent's pawn queens with check."
        ),
        ChessMiddlegamePlan(
            id: "material-conversion",
            title: "Convert Extra Material",
            theme: .transition,
            trigger: "You are up a piece or pawn but the opponent has activity.",
            shape: "The winning plan is to neutralize activity, then simplify.",
            plan: "Return material only if it removes a dangerous attack. Trade pieces, keep pawns, and use the extra material to create a second threat.",
            candidates: ["Trade the active rook or queen", "Block with the extra piece", "Push a healthy pawn", "Create two passed pawns"],
            drill: "Review ten conversion games and mark the move where activity was neutralized.",
            trap: "Holding extra material forever can lose to perpetual threats. Sometimes returning it wins."
        ),
        ChessMiddlegamePlan(
            id: "central-tension",
            title: "Keep the Center in Tension",
            theme: .pawnStructure,
            trigger: "Your pawns face enemy pawns and neither side has committed.",
            shape: "Tension gives you a choice of breaks and gives the opponent something to fear.",
            plan: "Do not release the tension just to look active. Improve a piece first, then choose the break that helps your worst piece.",
            candidates: ["d4 or d5 at the right moment", "Develop a rook to the file that opens", "Nf3-e5 or ...Nf6-e4", "Trade only if the resulting structure favors you"],
            drill: "In ten positions, write down what changes if you capture now versus if you improve a piece first.",
            trap: "Capturing in the center early can give the opponent a free development tempo."
        ),
        ChessMiddlegamePlan(
            id: "pawn-chain-base",
            title: "Attack the Pawn-Chain Base",
            theme: .pawnStructure,
            trigger: "A diagonal pawn chain such as e4-d5 or e5-d4 blocks the position.",
            shape: "The base pawn holds the whole chain; attacking the head usually fails.",
            plan: "Target the base with a pawn break and piece pressure. If the base falls, the whole chain collapses.",
            candidates: ["...c5 against d5", "c4 against d5", "Nf3 pressure on d5", "Rook behind the attacking pawn"],
            drill: "Mark the base of every pawn chain in five games and name the break that attacks it.",
            trap: "Hitting the head of the chain with a piece is usually a waste of time."
        ),
        ChessMiddlegamePlan(
            id: "queenside-majority",
            title: "Use a Queenside Majority",
            theme: .pawnStructure,
            trigger: "You have more queenside pawns and the center is stable.",
            shape: "A protected passed pawn can be created by a well-timed break.",
            plan: "Push a4-a5 or b4-b5 to fix the enemy pawns, create a passed pawn, and pull enemy pieces away from the king.",
            candidates: ["a4-a5 to fix", "b4-b5 to break", "Rc1 and Qb3", "Trade pieces once the passer is supported"],
            drill: "Play five positions where your only winning plan is a queenside pawn break.",
            trap: "Pushing every queenside pawn at once leaves weak squares behind."
        ),
        ChessMiddlegamePlan(
            id: "kingside-majority",
            title: "Use a Kingside Majority",
            theme: .pawnStructure,
            trigger: "You own more kingside pawns and opposite-side castling is unlikely.",
            shape: "The majority can create a passer or open a file for the rooks.",
            plan: "Advance one pawn to fix, then break with f4-f5 or g4-g5 when supported. Convert by trading into a winning pawn ending.",
            candidates: ["f4-f5", "g4-g5", "h4-h5 to fix", "Rf1 behind the f-pawn"],
            drill: "Practice converting a kingside pawn majority into a passed pawn within ten moves.",
            trap: "A kingside majority is useless if your own king becomes exposed first."
        ),
        ChessMiddlegamePlan(
            id: "overloaded-defender",
            title: "Find the Overloaded Defender",
            theme: .attack,
            trigger: "One piece seems to hold two or more important squares.",
            shape: "The defender is doing too much; one well-chosen capture breaks it.",
            plan: "List what each defender protects, then remove it or force it to choose. Look for captures that create a second threat.",
            candidates: ["Capture the defended piece", "Deflect with a check", "Pin the defender", "Threaten a more valuable target"],
            drill: "In ten positions, name the overloaded piece before looking for a move.",
            trap: "A piece is not overloaded just because it looks busy. Prove both jobs are real."
        ),
        ChessMiddlegamePlan(
            id: "x-ray-pressure",
            title: "Build X-Ray Pressure",
            theme: .attack,
            trigger: "A rook, bishop, or queen lines up through an enemy piece.",
            shape: "Pressure behind a piece becomes real once the front piece moves or is captured.",
            plan: "Double on the file or diagonal, force a trade on the square in front, then take the behind piece.",
            candidates: ["Rd1 and Rd2", "Bishop on the long diagonal", "Trade the front defender", "Pin then capture"],
            drill: "Find every x-ray in ten positions and write the capture sequence that releases it.",
            trap: "If the opponent can block with a pawn, the x-ray may be harmless."
        ),
        ChessMiddlegamePlan(
            id: "exchange-sacrifice",
            title: "Exchange Sacrifice for Structure",
            theme: .attack,
            trigger: "Your rook can take a knight or bishop that guards key squares.",
            shape: "You give the exchange for a lasting structural or positional gain.",
            plan: "Only sacrifice when you get a pawnstructure target, an outpost, or a attack that lasts. Follow with a forcing plan, not vague pressure.",
            candidates: ["Rxe6 or Rxc3", "Knight outpost after the trade", "Pawn majority created by the capture", "Open file for the other rook"],
            drill: "Study five exchange sacrifices and write the concrete compensation in one sentence each.",
            trap: "Giving the exchange without a permanent target is usually just losing material."
        ),
        ChessMiddlegamePlan(
            id: "dark-square-control",
            title: "Control the Dark Squares",
            theme: .piecePlay,
            trigger: "The opponent has weak dark squares around the king or center.",
            shape: "One color complex can collapse even when material is equal.",
            plan: "Place a bishop or knight on the dark-square outpost, trade the defender of that color, and bring the queen to the same complex.",
            candidates: ["Nd5 or Nf5", "Dark-squared bishop on g5 or h6", "Queen to d4 or h6", "Trade their light-squared defender"],
            drill: "Mark every weak square of one color in five games before you choose a plan.",
            trap: "Do not attack a color complex that the opponent can easily defend with pawns."
        ),
        ChessMiddlegamePlan(
            id: "light-square-control",
            title: "Control the Light Squares",
            theme: .piecePlay,
            trigger: "The opponent's pawns sit on dark squares and leave light-square holes.",
            shape: "Light-square outposts become entry points for bishops, knights, and the queen.",
            plan: "Occupy the light outpost, trade their light-squared bishop, then use the outpost to invade the seventh rank or attack the king.",
            candidates: ["Bf4 or Bb5", "Ne5 or Nd5", "Queen to e4 or b3", "Rook to the file that opens"],
            drill: "From five structures, list the light-square outpost and the piece that should occupy it.",
            trap: "A light-square outpost that can be kicked by a pawn is not stable."
        ),
        ChessMiddlegamePlan(
            id: "rook-seventh",
            title: "Invade the Seventh Rank",
            theme: .piecePlay,
            trigger: "An open file or a weak back rank lets a rook reach the seventh.",
            shape: "A rook on the seventh cuts off the king and attacks pawns from behind.",
            plan: "Trade the defender of the entry square, double rooks if needed, and invade only when the rook cannot be trapped.",
            candidates: ["Rd7 or Rc7", "Double on the open file", "Trade queens to remove checks", "Attack b7 or f7 from behind"],
            drill: "Review ten games and mark the move that allowed a rook to reach the seventh.",
            trap: "A lone rook on the seventh can be trapped by the king and a bishop."
        ),
        ChessMiddlegamePlan(
            id: "blockade",
            title: "Blockade the Passed Pawn",
            theme: .defense,
            trigger: "The opponent has an advanced passed pawn with support.",
            shape: "Stop the pawn before it reaches a square where it controls the board.",
            plan: "Put a knight or king directly in front, attack the pawn's base, and trade the piece that supports the advance.",
            candidates: ["Nd6 or Nxd6", "King to the square in front", "Rook behind the blockade", "Trade the supporting bishop"],
            drill: "Practice blockading ten passed pawns without giving the opponent a free king attack.",
            trap: "Blocking with a piece that can be driven away only delays the pawn."
        ),
        ChessMiddlegamePlan(
            id: "defend-by-counterattack",
            title: "Defend by Counterattack",
            theme: .defense,
            trigger: "You are under attack but have a target on the other wing.",
            shape: "Pure defense often loses; a counterattack makes the opponent spend tempo.",
            plan: "Identify the opponent's weakest pawn or square, create a threat of equal or greater value, then return to defense if needed.",
            candidates: ["...c5 or ...b5 counterbreak", "Rook to an open file", "Queen invasion", "Trade their most dangerous attacker"],
            drill: "In ten attacked positions, find the strongest counter-threat before choosing a defensive move.",
            trap: "A slow counterattack loses if the opponent's attack lands first."
        ),
        ChessMiddlegamePlan(
            id: "queen-activity",
            title: "Activate the Queen",
            theme: .piecePlay,
            trigger: "Your queen is stuck on the back rank while the opponent's is active.",
            shape: "An active queen creates threats and forces the opponent to defend passively.",
            plan: "Bring the queen to a square where it attacks a weak pawn or supports a break, but keep it safe from tempo moves.",
            candidates: ["Qb3 or Qd3", "Qe2 after castling", "Qa4 or Qh5 when justified", "Queen behind a rook on an open file"],
            drill: "Compare your queen's safe squares before and after each move in five games.",
            trap: "An early queen sortie that can be kicked by a knight loses the initiative."
        ),
        ChessMiddlegamePlan(
            id: "prophylaxis-opponent-plan",
            title: "Stop the Opponent's Plan",
            theme: .defense,
            trigger: "You can see a clean plan the opponent wants to play.",
            shape: "A quiet move that removes the plan can be stronger than an attacking move.",
            plan: "Ask what you would play if it were your turn. Then take away that square, pawn break, or open file before improving your own position.",
            candidates: ["h3 to stop ...Bg4", "a4 to stop ...b5", "Nf3 to cover an invasion square", "Rc1 to contest the open file"],
            drill: "Before every move, write the opponent's most natural plan and whether you stopped it.",
            trap: "Over-prophylaxis wastes time when the opponent has no real threat."
        ),
        ChessMiddlegamePlan(
            id: "transition-pawn-endgame",
            title: "Force a Pawn Endgame",
            theme: .transition,
            trigger: "You have a king closer to the center or a protected passer.",
            shape: "Pawn endings reward calculation and king activity more than piece play.",
            plan: "Trade pieces while keeping the pawn that matters, activate the king first, and calculate the opposition before committing.",
            candidates: ["Trade queens and minor pieces", "Keep the outside passed pawn", "King to the center", "Push the passer only after checking king squares"],
            drill: "Solve ten pawn-endgame entries before allowing the queen trade in a real game.",
            trap: "Trading every pawn along with the pieces can turn a win into a draw."
        )
    ]
}


