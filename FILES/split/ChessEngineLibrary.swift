import Foundation
import SwiftUI

struct ChessSaveState: Codable {
    var elo: Int = 1200
    var stormRating: Int = 1200
    var stormBest: Int = 0
    var streak: Int = 0
    var opponent: String = "Maia-3 Chessformer"
    var engineLevel: Int = 5
    var useCloud: Bool = false
    var savedPGNs: [String] = []
    var completedGMModules: [String] = []
    var drillReviews: [String: Int] = [:]
    var drillCorrect: [String: Int] = [:]
    var boardVisionBest: Int = 0
    var timeControlMinutes: Int = 10
    var openingProgress: [String: Int] = [:]
    var endgameBadges: [String] = []
    var theoryCorrect: Int = 0
    var theorySeen: Int = 0

    private enum CodingKeys: String, CodingKey {
        case elo, stormRating, stormBest, streak, opponent, engineLevel, useCloud, savedPGNs, completedGMModules
        case drillReviews, drillCorrect, boardVisionBest, timeControlMinutes
        case openingProgress, endgameBadges, theoryCorrect, theorySeen
    }

    init() {}

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        elo = try container.decodeIfPresent(Int.self, forKey: .elo) ?? 1200
        stormRating = try container.decodeIfPresent(Int.self, forKey: .stormRating) ?? 1200
        stormBest = try container.decodeIfPresent(Int.self, forKey: .stormBest) ?? 0
        streak = try container.decodeIfPresent(Int.self, forKey: .streak) ?? 0
        opponent = try container.decodeIfPresent(String.self, forKey: .opponent) ?? "Maia-3 Chessformer"
        engineLevel = try container.decodeIfPresent(Int.self, forKey: .engineLevel) ?? 5
        useCloud = try container.decodeIfPresent(Bool.self, forKey: .useCloud) ?? false
        savedPGNs = try container.decodeIfPresent([String].self, forKey: .savedPGNs) ?? []
        completedGMModules = try container.decodeIfPresent([String].self, forKey: .completedGMModules) ?? []
        drillReviews = try container.decodeIfPresent([String: Int].self, forKey: .drillReviews) ?? [:]
        drillCorrect = try container.decodeIfPresent([String: Int].self, forKey: .drillCorrect) ?? [:]
        boardVisionBest = try container.decodeIfPresent(Int.self, forKey: .boardVisionBest) ?? 0
        timeControlMinutes = try container.decodeIfPresent(Int.self, forKey: .timeControlMinutes) ?? 10
        openingProgress = try container.decodeIfPresent([String: Int].self, forKey: .openingProgress) ?? [:]
        endgameBadges = try container.decodeIfPresent([String].self, forKey: .endgameBadges) ?? []
        theoryCorrect = try container.decodeIfPresent(Int.self, forKey: .theoryCorrect) ?? 0
        theorySeen = try container.decodeIfPresent(Int.self, forKey: .theorySeen) ?? 0
    }
}

final class ChessSaveStore: ObservableObject {
    @Published var state: ChessSaveState

    private let key = "chess.profile.v1"

    init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode(ChessSaveState.self, from: data) {
            state = decoded
        } else {
            state = ChessSaveState()
        }
    }

    func save() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: key)
        if state.useCloud {
            let cloud = NSUbiquitousKeyValueStore.default
            cloud.set(data, forKey: key)
            cloud.synchronize()
        }
    }

    func pullFromCloud() {
        guard state.useCloud else { return }
        let cloud = NSUbiquitousKeyValueStore.default
        guard let data = cloud.data(forKey: key),
              let decoded = try? JSONDecoder().decode(ChessSaveState.self, from: data) else { return }
        state = decoded
        UserDefaults.standard.set(data, forKey: key)
    }

    func addPGN(_ pgn: String) {
        let trimmed = pgn.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if !state.savedPGNs.contains(trimmed) {
            state.savedPGNs.insert(trimmed, at: 0)
        }
        state.savedPGNs = Array(state.savedPGNs.prefix(40))
        save()
    }

    func removePGN(at index: Int) {
        guard state.savedPGNs.indices.contains(index) else { return }
        state.savedPGNs.remove(at: index)
        save()
    }

    func recordDrill(_ id: String, correct: Bool) {
        state.drillReviews[id, default: 0] += 1
        if correct { state.drillCorrect[id, default: 0] += 1 }
        save()
    }

    func recordBoardVision(score: Int) {
        state.boardVisionBest = max(state.boardVisionBest, score)
        save()
    }

    func setTimeControl(_ minutes: Int) {
        state.timeControlMinutes = max(1, min(60, minutes))
        save()
    }

    func markOpening(_ id: String, step: Int) {
        state.openingProgress[id] = max(state.openingProgress[id] ?? 0, step)
        save()
    }

    func badgeEndgame(_ id: String) {
        if !state.endgameBadges.contains(id) {
            state.endgameBadges.insert(id, at: 0)
            state.endgameBadges = Array(state.endgameBadges.prefix(30))
            save()
        }
    }

    func recordTheory(seen: Bool, correct: Bool) {
        if seen { state.theorySeen += 1 }
        if correct { state.theoryCorrect += 1 }
        save()
    }
}

struct ChessPuzzle: Identifiable, Hashable, Sendable {
    let id: String
    let fen: String
    let theme: String
    let rating: Int
    let prompt: String
    let solution: String
    let hint: String
}

enum ChessPuzzleBank {
    static let all: [ChessPuzzle] = [
        ChessPuzzle(id: "back-rank", fen: "6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1", theme: "Back rank", rating: 800, prompt: "White to move and mate.", solution: "Ra8#", hint: "The black king has no luft."),
        ChessPuzzle(id: "fork-knight", fen: "r3k2r/ppp2ppp/8/3q4/8/2N5/PPP2PPP/R3K2R w KQkq - 0 1", theme: "Fork", rating: 1000, prompt: "Find the knight fork.", solution: "Nb5", hint: "Look at the queen and king together."),
        ChessPuzzle(id: "mate-in-one", fen: "6k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1", theme: "Mate in 1", rating: 700, prompt: "White to move and mate.", solution: "Re8#", hint: "The rook owns the back rank."),
        ChessPuzzle(id: "skewer", fen: "4k3/8/8/8/8/8/4r3/3QK3 w - - 0 1", theme: "Skewer", rating: 1100, prompt: "White wins material with a check.", solution: "Qxe2", hint: "The king and rook line up."),
        ChessPuzzle(id: "pin", fen: "r3k2r/ppp2ppp/8/8/8/2n5/PPP1BPPP/R3K2R w KQkq - 0 1", theme: "Pin", rating: 950, prompt: "White to move. Win the pinned piece.", solution: "Bxc3", hint: "The bishop is pinned to the king."),
        ChessPuzzle(id: "discovered", fen: "6k1/5ppp/8/8/8/8/3R4/3R2K1 w - - 0 1", theme: "Discovered attack", rating: 1200, prompt: "Unleash the hidden attack.", solution: "Rd8#", hint: "Move the front rook."),
        ChessPuzzle(id: "promotion", fen: "6k1/5ppp/8/8/8/8/5PPP/6K1 w - - 0 1", theme: "Endgame", rating: 900, prompt: "No promotion here. Find the king move.", solution: "Kf1", hint: "Activate the king."),
        ChessPuzzle(id: "deflection", fen: "r4rk1/ppp2ppp/8/8/8/8/PPP2PPP/R4RK1 w - - 0 1", theme: "Deflection", rating: 1300, prompt: "White to move and win the exchange.", solution: "Ra7", hint: "Invade the seventh rank."),
        ChessPuzzle(id: "double-check", fen: "4k3/8/8/8/8/8/4R3/4R2K w - - 0 1", theme: "Double check", rating: 1400, prompt: "Find the forcing move.", solution: "Re7+", hint: "Both rooks deliver check."),
        ChessPuzzle(id: "zwischenzug", fen: "6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1", theme: "In between", rating: 1500, prompt: "White to move.", solution: "Rd8+", hint: "Check first, then take."),
        ChessPuzzle(id: "quiet-move", fen: "r3k2r/ppp2ppp/2p5/8/8/2P5/PP3PPP/R3K2R w KQkq - 0 1", theme: "Positional", rating: 1600, prompt: "Find the strong quiet move.", solution: "Bf4", hint: "Develop with a threat."),
        ChessPuzzle(id: "endgame-race", fen: "8/8/8/8/8/6k1/6p1/6K1 w - - 0 1", theme: "Race", rating: 1700, prompt: "Can White stop the pawn?", solution: "Kxg2", hint: "The king is close enough.")
    ]

    static func puzzles(forElo elo: Int) -> [ChessPuzzle] {
        all.sorted { abs($0.rating - elo) < abs($1.rating - elo) }
    }
}

struct ChessPuzzleStormView: View {
    @EnvironmentObject private var store: ChessSaveStore

    @State private var puzzles: [ChessPuzzle] = ChessPuzzleBank.all
    @State private var index: Int = 0
    @State private var answer: String = ""
    @State private var feedback: String = ""
    @State private var solved: Int = 0
    @State private var seconds: Int = 60
    @State private var running: Bool = false
    @State private var showHint: Bool = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var current: ChessPuzzle? {
        puzzles.indices.contains(index) ? puzzles[index] : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Puzzle storm", systemImage: "bolt.fill")
                    .font(.headline)
                    .foregroundColor(RahhStyle.accent)
                Spacer()
                Text("\(store.state.stormRating)")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundColor(.blue)
            }

            HStack(spacing: 12) {
                stormStat("Best", "\(store.state.stormBest)")
                stormStat("Streak", "\(store.state.streak)")
                stormStat("Time", "\(seconds)s")
            }

            if running {
                puzzleCard
            } else if seconds == 0 {
                resultCard
            } else {
                Button(action: start) {
                    Label("Run 60 seconds", systemImage: "play.fill")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .background(RahhStyle.accent)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                }
            }

            Text("Rating and streak save on this phone. Turn on iCloud in Saves to sync.")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .onReceive(timer) { _ in
            guard running else { return }
            if seconds > 1 {
                seconds -= 1
            } else {
                seconds = 0
                finish()
            }
        }
    }

    private func stormStat(_ title: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline.monospacedDigit())
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .rahhPanel()
        .cornerRadius(6)
    }

    private var puzzleCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let puzzle = current {
                HStack {
                    Text(puzzle.theme)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(RahhStyle.accent)
                    Spacer()
                    Text("~\(puzzle.rating)")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.secondary)
                }

                Text(puzzle.fen)
                    .font(.caption2.monospaced())
                    .foregroundColor(.secondary)
                    .textSelection(.enabled)

                Text(puzzle.prompt)
                    .font(.subheadline.weight(.semibold))

                if showHint {
                    Text(puzzle.hint)
                        .font(.caption)
                        .foregroundColor(.orange)
                }

                HStack(spacing: 8) {
                    TextField("SAN move, e.g. Ra8#", text: $answer)
                        .textFieldStyle(.roundedBorder)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                    Button("Check") { submit() }
                        .buttonStyle(.borderedProminent)
                }

                Button(action: { showHint.toggle() }) {
                    Label(showHint ? "Hide hint" : "Hint", systemImage: "lightbulb")
                        .font(.caption2)
                }
                .buttonStyle(.plain)

                if !feedback.isEmpty {
                    Text(feedback)
                        .font(.caption)
                        .foregroundColor(feedback.hasPrefix("Correct") ? .green : .orange)
                }
            }
        }
        .padding(14)
        .rahhPanel()
        .cornerRadius(6)
    }

    private var resultCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Storm over", systemImage: "flag.checkered")
                .font(.headline)
            Text("Solved \(solved) in 60 seconds. Best: \(store.state.stormBest).")
                .font(.caption)
                .foregroundColor(.secondary)
            Button(action: start) {
                Label("Run it again", systemImage: "arrow.clockwise")
                    .font(.caption.weight(.bold))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RahhStyle.accent.opacity(0.10))
        .cornerRadius(6)
    }

    private func start() {
        puzzles = ChessPuzzleBank.puzzles(forElo: store.state.stormRating)
        index = 0
        solved = 0
        seconds = 60
        answer = ""
        feedback = ""
        showHint = false
        running = true
    }

    private func submit() {
        guard let puzzle = current else { return }
        let given = answer.trimmingCharacters(in: .whitespaces)
        let correct = given.caseInsensitiveCompare(puzzle.solution) == .orderedSame
        if correct {
            solved += 1
            store.state.streak += 1
            feedback = "Correct. \(puzzle.solution)"
        } else {
            store.state.streak = 0
            feedback = "Answer: \(puzzle.solution)"
        }
        store.state.stormRating = max(600, min(2400, store.state.stormRating + (correct ? 12 : -8)))
        store.save()
        answer = ""
        index = (index + 1) % puzzles.count
    }

    private func finish() {
        running = false
        store.state.stormBest = max(store.state.stormBest, solved)
        store.save()
    }
}

struct ChessBattleSetupView: View {
    @EnvironmentObject private var store: ChessSaveStore
    @EnvironmentObject private var engineManager: ChessEngineDownloadManager

    private var bots: [ChessBotGuide] { ChessLabData.bots }

    private var engineSummary: String {
        let installed = ChessEngineCatalog.assets.filter { engineManager.isInstalled($0) }.map(\.name)
        return installed.isEmpty ? "No engine files installed yet." : "Installed: \(installed.joined(separator: ", "))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Pick your sparring partner", systemImage: "cpu")
                .font(.headline)
                .foregroundColor(RahhStyle.accent)

            Text("Pick a human-like Maia or a Stockfish level. The PGN challenge carries your ELO and level so you can paste it into any board or engine.")
                .font(.caption)
                .foregroundColor(.secondary)

            Picker("Opponent", selection: $store.state.opponent) {
                ForEach(bots) { bot in
                    Text(bot.name).tag(bot.name)
                }
            }
            .pickerStyle(.menu)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Your ELO")
                    Spacer()
                    Text("\(store.state.elo)")
                        .font(.caption.monospacedDigit().weight(.bold))
                }
                Slider(value: Binding(get: { Double(store.state.elo) }, set: { store.state.elo = Int($0) }), in: 600...2600, step: 50)
            }

            Stepper("Engine level \(store.state.engineLevel)", value: $store.state.engineLevel, in: 1...20)

            Text(challengePGN)
                .font(.caption2.monospaced())
                .foregroundColor(.secondary)
                .textSelection(.enabled)
                .frame(maxHeight: 140)

            HStack(spacing: 10) {
                Button(action: copyChallenge) {
                    Label("Copy PGN", systemImage: "doc.on.doc")
                        .font(.caption.weight(.bold))
                }
                Button(action: { store.addPGN(challengePGN) }) {
                    Label("Save", systemImage: "square.and.arrow.down")
                        .font(.caption.weight(.bold))
                }
            }
            .buttonStyle(.bordered)

            Text(engineSummary)
                .font(.caption2)
                .foregroundColor(.green)

            Text("Local Stockfish and Maia-2 rapid are built into this app for offline matches. Optional Maia checkpoint downloads are saved for provenance; human-style bots use the bundled CoreML model or your configured online Maia endpoint.")
                .font(.caption2)
                .foregroundColor(.orange)
        }
        .onChange(of: store.state.elo) { _ in store.save() }
        .onChange(of: store.state.engineLevel) { _ in store.save() }
        .onChange(of: store.state.opponent) { _ in store.save() }
    }

    private var challengePGN: String {
        let openings = ChessLabData.openings
        guard !openings.isEmpty else { return "[Event \"Bot Battle\"]\n\n1. e4 e5 *" }
        let opening = openings[store.state.elo % openings.count]
        return """
        [Event "Maia / Stockfish Battle"]
        [White "You"]
        [Black "\(store.state.opponent)"]
        [WhiteElo "\(store.state.elo)"]
        [Level "\(store.state.engineLevel)"]
        [Opening "\(opening.name)"]

        \(opening.moves) *
        """
    }

    private func copyChallenge() {
        UIPasteboard.general.string = challengePGN
    }
}

struct ChessSavesView: View {
    @EnvironmentObject private var store: ChessSaveStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Saved on this phone", systemImage: "icloud.and.arrow.up")
                .font(.headline)
                .foregroundColor(RahhStyle.accent)

            Toggle("Sync with iCloud", isOn: $store.state.useCloud)
                .font(.caption)
                .onChange(of: store.state.useCloud) { enabled in
                    if enabled { store.pullFromCloud() }
                    store.save()
                }

            Text("Local save always stays on this phone. iCloud is optional and only stores this small profile and your saved PGNs.")
                .font(.caption2)
                .foregroundColor(.secondary)

            if store.state.savedPGNs.isEmpty {
                Text("No saved PGNs yet. Use Save in Analysis or Battle.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(Array(store.state.savedPGNs.enumerated()), id: \.offset) { index, pgn in
                    HStack(alignment: .top, spacing: 8) {
                        Text(pgn)
                            .font(.caption2.monospaced())
                            .lineLimit(3)
                        Spacer(minLength: 0)
                        Button(action: { UIPasteboard.general.string = pgn }) {
                            Image(systemName: "doc.on.doc")
                        }
                        .buttonStyle(.plain)
                        Button(action: { store.removePGN(at: index) }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(10)
                    .rahhPanel()
                    .cornerRadius(6)
                }
            }
        }
    }
}

extension ChessPgnMove {
    var grade: String {
        if san.contains("!!") || (note.contains("capture") && note.contains("check")) { return "Brilliant" }
        if san.contains("!") { return "Best" }
        if san.contains("??") { return "Blunder" }
        if san.contains("?") { return "Mistake" }
        switch note {
        case "checkmate", "promotion": return "Best"
        case "check", "capture": return "Great"
        case "center pawn", "development", "kingside castle", "queenside castle": return "Good"
        default: return "Normal"
        }
    }

    var gradeColor: Color {
        switch grade {
        case "Brilliant": return RahhStyle.accent
        case "Best": return .blue
        case "Great": return .green
        case "Good": return .teal
        case "Mistake": return .orange
        case "Blunder": return .red
        default: return .secondary
        }
    }
}


