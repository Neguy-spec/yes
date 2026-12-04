import Foundation
import SwiftUI
import UIKit

enum WorkshopAccent: String, CaseIterable, Identifiable {
    case ember
    case mint
    case ink
    case paper

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ember: return "Ember"
        case .mint: return "Mint"
        case .ink: return "Ink"
        case .paper: return "Paper"
        }
    }

    var color: Color {
        switch self {
        case .ember: return Color(red: 0.92, green: 0.38, blue: 0.16)
        case .mint: return Color(red: 0.18, green: 0.62, blue: 0.52)
        case .ink: return Color(red: 0.08, green: 0.09, blue: 0.11)
        case .paper: return Color(red: 0.78, green: 0.72, blue: 0.58)
        }
    }
}

enum WorkshopStore {
    static func load<T: Decodable>(_ key: String, _ fallback: T) -> T {
        guard let raw = UserDefaults.standard.string(forKey: key),
              let data = raw.data(using: .utf8),
              let value = try? JSONDecoder().decode(T.self, from: data) else { return fallback }
        return value
    }

    static func save<T: Encodable>(_ value: T, _ key: String) {
        guard let data = try? JSONEncoder().encode(value),
              let raw = String(data: data, encoding: .utf8) else { return }
        UserDefaults.standard.set(raw, forKey: key)
    }

    static func remove(_ keys: [String]) {
        for key in keys { UserDefaults.standard.removeObject(forKey: key) }
    }
}

struct WorkshopRepertoireLine: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let moves: String
    let note: String
    let created: Date
}

struct WorkshopReviewCard: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let prompt: String
    let answer: String
    let due: Date
    let stage: Int
}

struct WorkshopSession: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let date: Date
    let minutes: Int
    let focus: String
    let note: String
}

struct RahhWorkshopView: View {
    @StateObject private var engineManager = ChessEngineDownloadManager()
    @AppStorage("workshopAccent") private var accentRaw: String = WorkshopAccent.ember.rawValue

    private var accent: Color {
        WorkshopAccent(rawValue: accentRaw)?.color ?? RahhStyle.accent
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    WorkshopDashboardView()

                    WorkshopSectionHeader(
                        kicker: "CHESS",
                        title: "Board work",
                        detail: "Drills, game notes, and PGN cleanup in one place."
                    )
                    VStack(spacing: 10) {
                        WorkshopMenuCard(
                            kicker: "QUEUE",
                            title: "Drill queue",
                            subtitle: "Pull cards from the offline library and track misses.",
                            systemImage: "scope",
                            color: accent,
                            destination: WorkshopDrillQueueView()
                        )
                        WorkshopMenuCard(
                            kicker: "GAMES",
                            title: "Game journal",
                            subtitle: "Save PGN, opponent, result, and the one lesson that mattered.",
                            systemImage: "book.closed.fill",
                            color: .blue,
                            destination: WorkshopChessJournalView()
                        )
                        WorkshopMenuCard(
                            kicker: "PGN",
                            title: "Move reader",
                            subtitle: "Break a PGN into move pairs without a board.",
                            systemImage: "text.book.closed.fill",
                            color: .purple,
                            destination: WorkshopPGNReaderView()
                        )
                        WorkshopMenuCard(
                            kicker: "IMPORT",
                            title: "Game import",
                            subtitle: "Search Chess.com or Lichess, pick a game, and use its PGN ELO.",
                            systemImage: "square.and.arrow.down.fill",
                            color: .blue,
                            destination: ChessGameImportView()
                        )
                        WorkshopMenuCard(
                            kicker: "ANALYSIS",
                            title: "Live analysis",
                            subtitle: "Play Maia or Engine bots and see Brilliant, Best, Great, Book, and Mistake grades.",
                            systemImage: "waveform.path.ecg",
                            color: .green,
                            destination: WorkshopLiveAnalysisView()
                        )
                        WorkshopMenuCard(
                            kicker: "LESSONS",
                            title: "Bot lessons",
                            subtitle: "Read Maia's saved post-game drills and highest grade from every bot match.",
                            systemImage: "books.vertical",
                            color: .purple,
                            destination: WorkshopChessLessonListView()
                        )
                    }

                    WorkshopSectionHeader(
                        kicker: "CUBE",
                        title: "Hands and cues",
                        detail: "Recognition, timing, case matrices, and solve notes."
                    )
                    VStack(spacing: 10) {
                        WorkshopMenuCard(
                            kicker: "CASE",
                            title: "Recognition sprint",
                            subtitle: "Name the case before the answer appears.",
                            systemImage: "cube.fill",
                            color: .teal,
                            destination: CubeRecognitionSprintView()
                        )
                        WorkshopMenuCard(
                            kicker: "MATRIX",
                            title: "Case matrix",
                            subtitle: "Browse the full method-season case grid.",
                            systemImage: "grid.rectangle.fill",
                            color: .orange,
                            destination: WorkshopCaseMatrixView()
                        )
                        WorkshopMenuCard(
                            kicker: "TIMER",
                            title: "Finger chords",
                            subtitle: "Short reps with the hand plan visible.",
                            systemImage: "hand.point.up.left.fill",
                            color: .green,
                            destination: CubeFingerChordView()
                        )
                        WorkshopMenuCard(
                            kicker: "SOLVES",
                            title: "Solve log",
                            subtitle: "Times, scrambles, and the mistakes worth keeping.",
                            systemImage: "stopwatch.fill",
                            color: .red,
                            destination: WorkshopCubeSolveLogView()
                        )
                    }

                    WorkshopSectionHeader(
                        kicker: "ENGINES",
                        title: "Machine room",
                        detail: "Install binaries, line up comparisons, and write down the verdict."
                    )
                    VStack(spacing: 10) {
                        WorkshopMenuCard(
                            kicker: "FILES",
                            title: "Engine match setup",
                            subtitle: "Paste URLs and watch the download progress.",
                            systemImage: "server.rack",
                            color: .indigo,
                            destination: EngineMatchSetupView()
                        )
                        WorkshopMenuCard(
                            kicker: "NOTES",
                            title: "Engine runs",
                            subtitle: "A plain record of what each engine did and why it mattered.",
                            systemImage: "waveform.path.ecg",
                            color: .pink,
                            destination: WorkshopEngineRunListView()
                        )
                    }

                    WorkshopSectionHeader(
                        kicker: "YOUR WORK",
                        title: "Keep the habit",
                        detail: "Goals, notes, badges, and the bigger offline reference shelves."
                    )
                    VStack(spacing: 10) {
                        WorkshopMenuCard(
                            kicker: "PLAN",
                            title: "Goals",
                            subtitle: "A few small targets you can actually finish.",
                            systemImage: "target",
                            color: .yellow,
                            destination: WorkshopGoalsView()
                        )
                        WorkshopMenuCard(
                            kicker: "MEMO",
                            title: "Scratchpad",
                            subtitle: "Fast notes that stay on this device.",
                            systemImage: "square.and.pencil",
                            color: .mint,
                            destination: WorkshopScratchpadView()
                        )
                        WorkshopMenuCard(
                            kicker: "LOG",
                            title: "Training log",
                            subtitle: "Minutes by focus, with a tiny bar chart.",
                            systemImage: "chart.bar.fill",
                            color: RahhStyle.mint,
                            destination: WorkshopLogView()
                        )
                        WorkshopMenuCard(
                            kicker: "LIBRARY",
                            title: "Deep reference",
                            subtitle: "Search the larger offline note shelves.",
                            systemImage: "books.vertical.fill",
                            color: .brown,
                            destination: WorkshopLibraryIndexView()
                        )
                        WorkshopMenuCard(
                            kicker: "BADGES",
                            title: "Badge shelf",
                            subtitle: "Small rewards for reps you actually did.",
                            systemImage: "rosette",
                            color: .purple,
                            destination: WorkshopBadgeGalleryView()
                        )
                        WorkshopMenuCard(
                            kicker: "RATING",
                            title: "Rating lab",
                            subtitle: "Track ELO from game results and set your analysis band.",
                            systemImage: "number.circle.fill",
                            color: .green,
                            destination: WorkshopRatingLabView()
                        )
                        WorkshopMenuCard(
                            kicker: "SETTINGS",
                            title: "Workshop settings",
                            subtitle: "Accent, summary copy, and local data reset.",
                            systemImage: "gearshape.fill",
                            color: .gray,
                            destination: WorkshopSettingsView()
                        )
                    }

                    Text("Everything here is stored on this phone. Nothing is sent anywhere.")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 4)
                }
                .padding(16)
            }
            .navigationTitle("Workshop")
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
        .environmentObject(engineManager)
        .accentColor(accent)
    }
}

struct WorkshopDashboardView: View {
    @AppStorage("workshopCubeReps") private var reps = 0
    @AppStorage("workshopChordReps") private var chords = 0
    @AppStorage("workshopDrillHits") private var drillHits = 0
    private let lines = WorkshopStore.load("workshopRepertoire", [WorkshopRepertoireLine]())
    private let cards = WorkshopStore.load("workshopReviews", [WorkshopReviewCard]())
    private let sessions = WorkshopStore.load("workshopSessions", [WorkshopSession]())
    private let games = WorkshopStore.load("workshopGames", [WorkshopGame]())
    private let solves = WorkshopStore.load("workshopSolves", [WorkshopSolve]())

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("WORKSHOP / TODAY")
                        .font(.caption2.weight(.bold))
                        .kerning(1.1)
                        .foregroundColor(RahhStyle.accent)
                    Text("Keep it plain. Keep it useful.")
                        .font(.title3.weight(.semibold))
                }
                Spacer()
                Image(systemName: "hammer.fill")
                    .font(.title2)
                    .foregroundColor(RahhStyle.accent.opacity(0.75))
            }

            HStack(spacing: 8) {
                WorkshopStatBadge(value: "\(lines.count + games.count)", label: "lines + games")
                WorkshopStatBadge(value: "\(cards.count + drillHits)", label: "reps + drill hits")
                WorkshopStatBadge(value: "\(reps + chords + solves.count)", label: "cube reps")
            }

            Text("\(sessions.count) logged sessions. Add one note you will want next week.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(RahhStyle.accent.opacity(0.22), lineWidth: 1)
        )
    }
}

struct WorkshopStatBadge: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 21, weight: .semibold, design: .rounded))
                .monospacedDigit()
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.tertiarySystemBackground))
        )
    }
}

struct WorkshopSectionHeader: View {
    let kicker: String
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(kicker)
                .font(.caption2.weight(.bold))
                .kerning(1.4)
                .foregroundColor(RahhStyle.accent)
            Text(title)
                .font(.headline)
            Text(detail)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }
}

struct WorkshopMultilineField: View {
    let title: String
    @Binding var text: String
    var monospaced = false
    var lines = 4

    private var editorFont: Font {
        monospaced ? .system(.caption, design: .monospaced) : .caption
    }

    private var placeholderFont: Font {
        monospaced ? .system(.body, design: .monospaced) : .body
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $text)
                .font(editorFont)
                .frame(minHeight: CGFloat(max(56, lines * 17)))
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(.separator), lineWidth: 0.5)
                )

            if text.isEmpty {
                Text(title)
                    .font(placeholderFont)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.top, 10)
                    .allowsHitTesting(false)
            }
        }
    }
}

struct WorkshopMenuCard<Destination: View>: View {
    let kicker: String
    let title: String
    let subtitle: String
    let systemImage: String
    let color: Color
    let destination: Destination

    var body: some View {
        NavigationLink(destination: destination) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(color.opacity(0.16))
                    Image(systemName: systemImage)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(color)
                }
                .frame(width: 42, height: 42)

                VStack(alignment: .leading, spacing: 4) {
                    Text(kicker)
                        .font(.caption2.weight(.bold))
                        .kerning(1.1)
                        .foregroundColor(color)
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 2)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
            .padding(13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 11)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11)
                    .stroke(Color(.separator).opacity(0.45), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct WorkshopRepertoireView: View {
    @State private var lines: [WorkshopRepertoireLine] = WorkshopStore.load("workshopRepertoire", [WorkshopRepertoireLine]())
    @State private var name = ""
    @State private var moves = ""
    @State private var note = ""

    var body: some View {
        List {
            Section(header: Text("New line")) {
                TextField("Line name", text: $name)
                TextField("Moves in SAN", text: $moves)
                    .font(.body.monospaced())
                TextField("What you remember", text: $note)
                Button("Save line", action: save)
                    .disabled(name.isEmpty || moves.isEmpty)
            }

            Section(header: Text("Saved lines")) {
                if lines.isEmpty {
                    Text("No lines yet. Add one move sequence you keep forgetting.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(lines) { line in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(line.name)
                                    .font(.headline)
                                Spacer()
                                Text("\(line.moves.split(separator: " ").count) moves")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Text(line.moves)
                                .font(.caption.monospaced())
                            Text(line.note)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 3)
                    }
                    .onDelete(perform: remove)
                }
            }
        }
        .navigationTitle("Repertoire")
    }

    private func save() {
        let item = WorkshopRepertoireLine(
            id: UUID().uuidString,
            name: name.trimmingCharacters(in: .whitespaces),
            moves: moves.trimmingCharacters(in: .whitespaces),
            note: note.trimmingCharacters(in: .whitespaces),
            created: Date()
        )
        lines.insert(item, at: 0)
        WorkshopStore.save(lines, "workshopRepertoire")
        name = ""
        moves = ""
        note = ""
    }

    private func remove(at offsets: IndexSet) {
        lines.remove(atOffsets: offsets)
        WorkshopStore.save(lines, "workshopRepertoire")
    }
}

struct WorkshopReviewView: View {
    private static let gaps: [TimeInterval] = [86_400, 259_200, 604_800, 1_209_600]
    @State private var cards: [WorkshopReviewCard] = WorkshopStore.load("workshopReviews", [WorkshopReviewCard]())
    @State private var prompt = ""
    @State private var answer = ""

    private var dueCards: [WorkshopReviewCard] { cards.filter { $0.due <= Date() } }
    private var waitingCards: [WorkshopReviewCard] { cards.filter { $0.due > Date() } }

    var body: some View {
        List {
            Section(header: Text("Add a miss")) {
                TextField("Position or question", text: $prompt)
                TextField("Move or idea", text: $answer)
                Button("Add to review", action: add)
                    .disabled(prompt.isEmpty || answer.isEmpty)
            }

            Section(header: Text("Due now")) {
                if dueCards.isEmpty {
                    Text("Nothing due. Add a tactic you missed.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(dueCards) { card in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(card.prompt)
                                .font(.headline)
                            Text(card.answer)
                                .font(.caption.monospaced())
                            Button("Mark reviewed") { reviewed(card) }
                                .font(.caption)
                        }
                    }
                }
            }

            Section(header: Text("Waiting")) {
                ForEach(waitingCards) { card in
                    HStack {
                        Text(card.prompt)
                        Spacer()
                        Text("step \(card.stage + 1)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Missed tactics")
    }

    private func add() {
        let card = WorkshopReviewCard(
            id: UUID().uuidString,
            prompt: prompt.trimmingCharacters(in: .whitespaces),
            answer: answer.trimmingCharacters(in: .whitespaces),
            due: Date(),
            stage: 0
        )
        cards.insert(card, at: 0)
        persist()
        prompt = ""
        answer = ""
    }

    private func reviewed(_ card: WorkshopReviewCard) {
        guard let idx = cards.firstIndex(where: { $0.id == card.id }) else { return }
        let next = min(card.stage + 1, Self.gaps.count - 1)
        cards[idx] = WorkshopReviewCard(
            id: card.id,
            prompt: card.prompt,
            answer: card.answer,
            due: Date().addingTimeInterval(Self.gaps[next]),
            stage: next
        )
        persist()
    }

    private func persist() {
        WorkshopStore.save(cards, "workshopReviews")
    }
}

struct CubeRecognitionSprintView: View {
    @State private var method: CubeMethod = .cfop
    @State private var season: CubeSeason = .standard
    @State private var items: [CubeMethodCase] = []
    @State private var index = 0
    @State private var showAnswer = false
    @AppStorage("workshopCubeReps") private var reps = 0

    private var current: CubeMethodCase? {
        guard !items.isEmpty else { return nil }
        return items[index % items.count]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Method", selection: $method) {
                ForEach(CubeMethod.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.menu)
            .onChange(of: method) { _ in rebuild() }

            Picker("Mode", selection: $season) {
                ForEach(CubeSeason.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .onChange(of: season) { _ in rebuild() }

            if items.isEmpty {
                Text("No cases for this pair.")
                    .foregroundColor(.secondary)
            } else if let item = current {
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.title)
                        .font(.title3.weight(.semibold))
                    Text(item.recognition)
                        .font(.body)
                    if showAnswer {
                        Text(item.algorithm)
                            .font(.title2.monospaced())
                        Text(item.fingertrick)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Text("Name the case before you see the algorithm.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(14)
                .rahhPanel()

                HStack {
                    Button(showAnswer ? "Hide answer" : "Show answer") {
                        showAnswer.toggle()
                    }
                    Spacer()
                    Button("Next") {
                        showAnswer = false
                        index += 1
                        reps += 1
                    }
                }
            }
            Spacer()
        }
        .padding()
        .navigationTitle("Recognition")
        .onAppear {
            if items.isEmpty { rebuild() }
        }
    }

    private func rebuild() {
        items = Array(CubeMethodData.cases(method: method, season: season).prefix(80))
        index = 0
        showAnswer = false
    }
}

struct CubeFingerChordView: View {
    @State private var items: [CubeMethodCase] = Array(CubeMethodData.allCases.shuffled().prefix(60))
    @State private var index = 0
    @State private var elapsed = 0
    @State private var running = false
    @AppStorage("workshopChordReps") private var reps = 0
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let item = items.first {
                Text(item.algorithm)
                    .font(.title2.monospaced())
                    .minimumScaleFactor(0.6)
                Text(item.fingertrick)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(AlgorithmParser.parse(item.algorithm).count) moves")
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(.secondary)
            }

            Text(String(format: "%02d:%02d", elapsed / 60, elapsed % 60))
                .font(.system(size: 44, weight: .light, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .center)

            HStack {
                Button(running ? "Stop" : "Start") { running.toggle() }
                Spacer()
                Button("Next chord") {
                    index += 1
                    reps += 1
                    elapsed = 0
                    running = false
                }
            }
            Spacer()
        }
        .padding()
        .navigationTitle("Finger chords")
        .onReceive(timer) { _ in
            if running { elapsed += 1 }
        }
    }
}

struct EngineMatchSetupView: View {
    @EnvironmentObject private var manager: ChessEngineDownloadManager
    @AppStorage("workshopEngineA") private var engineA: String = "stockfish"
    @AppStorage("workshopEngineB") private var engineB: String = "maia3-79m"
    @AppStorage("workshopMatchNote") private var note: String = ""
    @State private var urls: [String: String] = Dictionary(
        uniqueKeysWithValues: ChessEngineCatalog.assets.map { ($0.id, $0.configuredURL) }
    )

    private func asset(_ id: String) -> ChessEngineAsset {
        ChessEngineCatalog.assets.first(where: { $0.id == id }) ?? ChessEngineCatalog.assets[0]
    }

    var body: some View {
        List {
            Section(header: Text("Pairing")) {
                Picker("White", selection: $engineA) {
                    ForEach(ChessEngineCatalog.assets) { Text($0.name).tag($0.id) }
                }
                Picker("Black", selection: $engineB) {
                    ForEach(ChessEngineCatalog.assets) { Text($0.name).tag($0.id) }
                }
                Text("Match note")
                TextField("What are you testing?", text: $note)
            }

            Section(header: Text("Engine files")) {
                ForEach(ChessEngineCatalog.assets) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text(manager.isInstalled(item) ? "installed" : "missing")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        TextField("Direct download URL", text: binding(for: item.id))
                            .font(.caption)
                        if let value = manager.progress[item.id], value > 0 && value < 1 {
                            ProgressView(value: value)
                        }
                        HStack {
                            Button("Install") {
                                manager.download(item, urlString: urls[item.id] ?? item.configuredURL)
                            }
                            .disabled((urls[item.id] ?? item.configuredURL).isEmpty)
                            if let message = manager.message[item.id] {
                                Text(message)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Engine match")
    }

    private func binding(for id: String) -> Binding<String> {
        Binding(
            get: { urls[id] ?? asset(id).configuredURL },
            set: { urls[id] = $0 }
        )
    }
}

struct WorkshopLogView: View {
    @State private var sessions: [WorkshopSession] = WorkshopStore.load("workshopSessions", [WorkshopSession]())
    @State private var minutes = 20
    @State private var focus = "Chess"
    @State private var note = ""
    private let focuses = ["Chess", "Cube", "Engines", "Mixed"]

    private var recent: [WorkshopSession] { Array(sessions.suffix(8).reversed()) }
    private var peak: Int { max(recent.map(\.minutes).max() ?? 1, 1) }

    var body: some View {
        List {
            Section(header: Text("Log a block")) {
                Stepper("\(minutes) minutes", value: $minutes, in: 5...180, step: 5)
                Picker("Focus", selection: $focus) {
                    ForEach(focuses, id: \.self) { Text($0).tag($0) }
                }
                TextField("Note", text: $note)
                Button("Save session", action: save)
            }

            Section(header: Text("Last blocks")) {
                if recent.isEmpty {
                    Text("Nothing logged yet.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    HStack(alignment: .bottom, spacing: 6) {
                        ForEach(recent) { session in
                            VStack(spacing: 4) {
                                Rectangle()
                                    .fill(RahhStyle.mint)
                                    .frame(height: max(8, CGFloat(session.minutes) / CGFloat(peak) * 90))
                                Text("\(session.minutes)")
                                    .font(.caption2.monospacedDigit())
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 130)

                    ForEach(recent) { session in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(session.focus)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Text("\(session.minutes) min")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            if !session.note.isEmpty {
                                Text(session.note)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Training log")
    }

    private func save() {
        let item = WorkshopSession(
            id: UUID().uuidString,
            date: Date(),
            minutes: minutes,
            focus: focus,
            note: note.trimmingCharacters(in: .whitespaces)
        )
        sessions.append(item)
        WorkshopStore.save(sessions, "workshopSessions")
        note = ""
    }
}

struct WorkshopReferenceView: View {
    @State private var corpus = 0
    @State private var query = ""
    private let corpora = ["Chess notes", "Cube notes", "Coaching notes"]

    private var sourceLines: [String] {
        switch corpus {
        case 0: return WorkshopLibrary.chess
        case 1: return WorkshopLibrary.cube
        default: return WorkshopLibrary.coaching
        }
    }

    private var results: [String] {
        let term = query.trimmingCharacters(in: .whitespaces).lowercased()
        let pool = term.isEmpty ? sourceLines : sourceLines.filter { $0.lowercased().contains(term) }
        return Array(pool.prefix(180))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Library", selection: $corpus) {
                ForEach(0..<corpora.count, id: \.self) { Text(corpora[$0]).tag($0) }
            }
            .pickerStyle(.segmented)

            TextField("Search notes", text: $query)
                .textFieldStyle(.roundedBorder)

            Text("\(results.count) of \(sourceLines.count) notes")
                .font(.caption)
                .foregroundColor(.secondary)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(results, id: \.self) { line in
                        Text(line.replacingOccurrences(of: "|", with: "  ·  "))
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .rahhPanel()
                    }
                }
            }
        }
        .padding()
        .navigationTitle("Reference")
    }
}

struct WorkshopSettingsView: View {
    @AppStorage("workshopAccent") private var accentRaw: String = WorkshopAccent.ember.rawValue
    @State private var copied = false

    var body: some View {
        List {
            Section(header: Text("Accent")) {
                Picker("Color", selection: $accentRaw) {
                    ForEach(WorkshopAccent.allCases) { Text($0.title).tag($0.rawValue) }
                }
            }

            Section(header: Text("Data")) {
                Button("Copy workshop summary") {
                    let lines = WorkshopStore.load("workshopRepertoire", [WorkshopRepertoireLine]())
                    let cards = WorkshopStore.load("workshopReviews", [WorkshopReviewCard]())
                    let sessions = WorkshopStore.load("workshopSessions", [WorkshopSession]())
                    let games = WorkshopStore.load("workshopGames", [WorkshopGame]())
                    let solves = WorkshopStore.load("workshopSolves", [WorkshopSolve]())
                    let goals = WorkshopStore.load("workshopGoals", [WorkshopGoal]())
                    let notes = WorkshopStore.load("workshopNotes", [WorkshopNote]())
                    let ratings = WorkshopStore.load("workshopRatingEvents", [WorkshopRatingEvent]())
                    let summary = "Repertoire lines: \(lines.count)\nReview cards: \(cards.count)\nSessions: \(sessions.count)\nGames: \(games.count)\nSolves: \(solves.count)\nGoals: \(goals.count)\nNotes: \(notes.count)\nRated games: \(ratings.count)"
                    UIPasteboard.general.string = summary
                    copied = true
                }
                if copied {
                    Text("Summary copied.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Button("Reset workshop data", role: .destructive) {
                    WorkshopStore.remove([
                        "workshopRepertoire", "workshopReviews", "workshopSessions",
                        "workshopGames", "workshopSolves", "workshopEngineRuns",
                        "workshopGoals", "workshopNotes", "workshopDrillHits",
                        "workshopRatingEvents", "workshopCubeReps", "workshopChordReps",
                        "workshopMatchNote", "workshopAnalysisELO"
                    ])
                }
            }

            Section(header: Text("About")) {
                Text("Saved on this device. No account and no sync.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Workshop settings")
    }
}

enum WorkshopLibrary {
    static let chess: [String] = RahhResourceLibrary.lines(named: "workshop_chess")
}

extension WorkshopLibrary {
    static let cube: [String] = RahhResourceLibrary.lines(named: "workshop_cube")
}

extension WorkshopLibrary {
    static let coaching: [String] = RahhResourceLibrary.lines(named: "workshop_coaching")
}
import Foundation
import SwiftUI
import UIKit

enum WorkshopFormat {
    static let date: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }()

    static func clock(_ seconds: Double) -> String {
        String(format: "%.2f", seconds)
    }
}

struct WorkshopGame: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let date: Date
    let opponent: String
    let event: String
    let result: String
    let pgn: String
    let note: String

    var moveCount: Int {
        pgn.split(whereSeparator: { $0 == " " || $0 == "\n" })
            .filter { token in
                !token.hasPrefix("[") && token != "1-0" && token != "0-1" && token != "1/2-1/2"
            }
            .count
    }
}

struct WorkshopSolve: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let date: Date
    let method: String
    let scramble: String
    let seconds: Double
    let errors: String
    let note: String
}

struct WorkshopEngineRun: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let date: Date
    let first: String
    let second: String
    let position: String
    let verdict: String
    let note: String
}

struct WorkshopGoal: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let detail: String
    var progress: Int
    let target: Int
}

struct WorkshopNote: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let date: Date
    let title: String
    let body: String
}

struct WorkshopPGNMovePair: Identifiable {
    let number: Int
    let white: String
    let black: String
    var id: Int { number }
}

struct WorkshopBadge: Identifiable {
    let id: String
    let title: String
    let note: String
    let symbol: String
    let earned: Bool
}

struct WorkshopDrillQueueView: View {
    @State private var category: ChessDrillCategory = .all
    @State private var index = 0
    @State private var revealed = false
    @AppStorage("workshopDrillHits") private var hits = 0

    private var pool: [ChessDrillCard] {
        Array(ChessDrillData.allCards.filter { category == .all || $0.category == category.rawValue }.prefix(160))
    }

    private var current: ChessDrillCard? {
        guard !pool.isEmpty else { return nil }
        return pool[index % pool.count]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "CHESS / QUEUE",
                    title: "One card at a time",
                    detail: "Answer out loud. Then flip the card and be honest about it."
                )

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(ChessDrillCategory.allCases) { option in
                            Button {
                                category = option
                                index = 0
                                revealed = false
                            } label: {
                                Text(option.title)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(
                                        RoundedRectangle(cornerRadius: 7)
                                            .fill(category == option ? RahhStyle.accent.opacity(0.20) : Color(.tertiarySystemBackground))
                                    )
                                    .foregroundColor(category == option ? RahhStyle.accent : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if let item = current {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(item.category)
                            .font(.caption2.weight(.bold))
                            .kerning(1.1)
                            .foregroundColor(RahhStyle.mint)
                        Text(item.prompt)
                            .font(.title3.weight(.semibold))
                        if revealed {
                            Text(item.answer)
                                .font(.headline)
                                .foregroundColor(RahhStyle.mint)
                            Text(item.detail)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            if let url = URL(string: item.source) {
                                Link("Source", destination: url)
                                    .font(.caption2)
                            }
                        } else {
                            Text("Say the answer before you look.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 11).fill(Color(.secondarySystemBackground)))
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color(.separator).opacity(0.5), lineWidth: 1))

                    HStack(spacing: 8) {
                        Button(revealed ? "Hide answer" : "Show answer") { revealed.toggle() }
                        Spacer()
                        Button("Got it") {
                            hits += 1
                            index += 1
                            revealed = false
                        }
                        .buttonStyle(.borderedProminent)
                        Button("Missed") {
                            index += 1
                            revealed = false
                        }
                    }
                    .font(.subheadline.weight(.semibold))

                    Text("\(pool.count) cards in this queue · \(hits) marked as known")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                } else {
                    WorkshopEmptyCard(text: "No cards in this category.")
                }
            }
            .padding(16)
        }
        .navigationTitle("Drill queue")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WorkshopEmptyCard: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption)
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemBackground)))
    }
}

struct WorkshopChessJournalView: View {
    @State private var games: [WorkshopGame] = WorkshopStore.load("workshopGames", [WorkshopGame]())
    @State private var opponent = ""
    @State private var event = "Online"
    @State private var result = "win"
    @State private var pgn = ""
    @State private var note = ""
    @State private var copied = false
    private let results = ["win", "draw", "loss"]

    private var recent: [WorkshopGame] { Array(games.suffix(12).reversed()) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "CHESS / GAMES",
                    title: "Game journal",
                    detail: "Save the game. Write the one thing you want to remember."
                )

                VStack(alignment: .leading, spacing: 9) {
                    TextField("Opponent", text: $opponent)
                    TextField("Event", text: $event)
                    Picker("Result", selection: $result) {
                        ForEach(results, id: \.self) { Text($0.capitalized).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    WorkshopMultilineField(title: "PGN", text: $pgn, monospaced: true, lines: 6)
                    WorkshopMultilineField(title: "Lesson", text: $note, lines: 4)
                    Button("Save game") { save() }
                        .buttonStyle(.borderedProminent)
                        .disabled(opponent.isEmpty || pgn.isEmpty)
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 11).fill(Color(.secondarySystemBackground)))

                if recent.isEmpty {
                    WorkshopEmptyCard(text: "No games saved yet.")
                } else {
                    ForEach(recent) { game in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(game.opponent)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(game.result.uppercased())
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(game.result == "win" ? RahhStyle.mint : RahhStyle.accent)
                            }
                            Text("\(game.event) · \(game.moveCount) moves · \(WorkshopFormat.date.string(from: game.date))")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            if !game.note.isEmpty {
                                Text(game.note)
                                    .font(.caption)
                            }
                            HStack {
                                Button("Copy PGN") {
                                    UIPasteboard.general.string = game.pgn
                                    copied = true
                                }
                                .font(.caption)
                                Button("Open reader") {
                                    pgn = game.pgn
                                }
                                .font(.caption)
                                Button("Delete", role: .destructive) {
                                    if let index = games.firstIndex(where: { $0.id == game.id }) {
                                        games.remove(at: index)
                                        persist()
                                    }
                                }
                                .font(.caption)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(13)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(.tertiarySystemBackground)))
                    }

                    if copied {
                        Text("PGN copied.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle("Game journal")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func save() {
        let game = WorkshopGame(
            id: UUID().uuidString,
            date: Date(),
            opponent: opponent.trimmingCharacters(in: .whitespaces),
            event: event.trimmingCharacters(in: .whitespaces),
            result: result,
            pgn: pgn.trimmingCharacters(in: .whitespacesAndNewlines),
            note: note.trimmingCharacters(in: .whitespaces)
        )
        games.append(game)
        persist()
        opponent = ""
        pgn = ""
        note = ""
    }

    private func persist() {
        WorkshopStore.save(games, "workshopGames")
    }
}

struct WorkshopPGNReaderView: View {
    @State private var pgn = "[Event \"Club\"]\n1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 1-0"
    @State private var copied = false

    private var pairs: [WorkshopPGNMovePair] {
        let tokens = pgn.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\r" }).map(String.init)
        var result: [WorkshopPGNMovePair] = []
        var white = ""
        var number = 1
        for token in tokens {
            if token.hasPrefix("[") || token == "1-0" || token == "0-1" || token == "1/2-1/2" || token == "*" { continue }
            if token.hasSuffix(".") {
                if !white.isEmpty {
                    result.append(WorkshopPGNMovePair(number: number, white: white, black: ""))
                    white = ""
                }
                number = Int(String(token.dropLast())) ?? number
                continue
            }
            if white.isEmpty {
                white = token
            } else {
                result.append(WorkshopPGNMovePair(number: number, white: white, black: token))
                white = ""
                number += 1
            }
        }
        if !white.isEmpty {
            result.append(WorkshopPGNMovePair(number: number, white: white, black: ""))
        }
        return result
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "CHESS / PGN",
                    title: "Move reader",
                    detail: "A quick text pass. It does not check legality; it just makes the PGN readable."
                )

                WorkshopMultilineField(title: "PGN", text: $pgn, monospaced: true, lines: 8)

                HStack {
                    Button("Copy moves") {
                        let text = pairs.map { "\($0.number). \($0.white) \($0.black)" }.joined(separator: " ")
                        UIPasteboard.general.string = text
                        copied = true
                    }
                    .font(.caption)
                    Spacer()
                    Text("\(pairs.count) move pairs")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                if pairs.isEmpty {
                    WorkshopEmptyCard(text: "Paste a PGN to see the move pairs.")
                } else {
                    LazyVStack(spacing: 6) {
                        ForEach(pairs) { pair in
                            HStack(spacing: 10) {
                                Text("\(pair.number).")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundColor(.secondary)
                                    .frame(width: 28, alignment: .trailing)
                                Text(pair.white)
                                    .font(.caption.monospaced())
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(pair.black.isEmpty ? "…" : pair.black)
                                    .font(.caption.monospaced())
                                    .foregroundColor(pair.black.isEmpty ? .secondary : .primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, 7)
                            .padding(.horizontal, 10)
                            .background(RoundedRectangle(cornerRadius: 7).fill(Color(.tertiarySystemBackground)))
                        }
                    }
                }

                if copied {
                    Text("Moves copied.")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(16)
        }
        .navigationTitle("Move reader")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WorkshopCubeSolveLogView: View {
    @State private var solves: [WorkshopSolve] = WorkshopStore.load("workshopSolves", [WorkshopSolve]())
    @State private var method = CubeMethod.cfop.rawValue
    @State private var scramble = ""
    @State private var seconds = "12.40"
    @State private var errors = ""
    @State private var note = ""

    private var recent: [WorkshopSolve] { Array(solves.suffix(20)) }
    private var best: Double { recent.map(\.seconds).min() ?? 0 }
    private var average: Double {
        guard !recent.isEmpty else { return 0 }
        return recent.map(\.seconds).reduce(0, +) / Double(recent.count)
    }
    private var peak: Double { max(recent.map(\.seconds).max() ?? 1, 1) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "CUBE / SOLVES",
                    title: "Solve log",
                    detail: "Times are useful. The error note is more useful."
                )

                VStack(alignment: .leading, spacing: 9) {
                    Picker("Method", selection: $method) {
                        ForEach(CubeMethod.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    .pickerStyle(.menu)
                    WorkshopMultilineField(title: "Scramble", text: $scramble, monospaced: true, lines: 3)
                    TextField("Seconds", text: $seconds)
                        .keyboardType(.decimalPad)
                        .font(.caption.monospaced())
                    TextField("Misses", text: $errors)
                    WorkshopMultilineField(title: "Note", text: $note, lines: 3)
                    Button("Save solve") { save() }
                        .buttonStyle(.borderedProminent)
                        .disabled(Double(seconds) == nil)
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 11).fill(Color(.secondarySystemBackground)))

                HStack(spacing: 8) {
                    WorkshopStatBadge(value: WorkshopFormat.clock(best), label: "best of 20")
                    WorkshopStatBadge(value: WorkshopFormat.clock(average), label: "average of 20")
                    WorkshopStatBadge(value: "\(recent.count)", label: "logged")
                }

                if recent.isEmpty {
                    WorkshopEmptyCard(text: "No solves logged yet.")
                } else {
                    HStack(alignment: .bottom, spacing: 4) {
                        ForEach(Array(recent.enumerated()), id: \.element.id) { _, solve in
                            VStack(spacing: 3) {
                                Rectangle()
                                    .fill(RahhStyle.accent.opacity(0.75))
                                    .frame(height: max(6, CGFloat(solve.seconds / peak) * 80))
                                Text(WorkshopFormat.clock(solve.seconds))
                                    .font(.caption2.monospacedDigit())
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 110)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 9).fill(Color(.tertiarySystemBackground)))

                    ForEach(Array(recent.reversed().enumerated()), id: \.element.id) { _, solve in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(WorkshopFormat.clock(solve.seconds))
                                    .font(.subheadline.weight(.semibold).monospacedDigit())
                                Spacer()
                                Text(solve.method)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            if !solve.errors.isEmpty {
                                Text(solve.errors)
                                    .font(.caption)
                                    .foregroundColor(RahhStyle.accent)
                            }
                            if !solve.note.isEmpty {
                                Text(solve.note)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(11)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemBackground)))
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle("Solve log")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func save() {
        let solve = WorkshopSolve(
            id: UUID().uuidString,
            date: Date(),
            method: method,
            scramble: scramble.trimmingCharacters(in: .whitespacesAndNewlines),
            seconds: Double(seconds) ?? 0,
            errors: errors.trimmingCharacters(in: .whitespaces),
            note: note.trimmingCharacters(in: .whitespaces)
        )
        solves.append(solve)
        WorkshopStore.save(solves, "workshopSolves")
        scramble = ""
        errors = ""
        note = ""
    }
}

struct WorkshopCaseMatrixView: View {
    @State private var method: CubeMethod = .cfop
    @State private var season: CubeSeason = .standard

    private var cases: [CubeMethodCase] {
        Array(CubeMethodData.cases(method: method, season: season).prefix(120))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "CUBE / MATRIX",
                    title: method.title,
                    detail: season.focus
                )

                Picker("Method", selection: $method) {
                    ForEach(CubeMethod.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.menu)

                Picker("Season", selection: $season) {
                    ForEach(CubeSeason.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)

                Text("\(cases.count) cases shown")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                LazyVStack(spacing: 8) {
                    ForEach(cases) { item in
                        NavigationLink(destination: WorkshopCaseDetailView(item: item)) {
                            HStack(spacing: 10) {
                                Text("\(item.slot)")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundColor(.secondary)
                                    .frame(width: 30, alignment: .trailing)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.title)
                                        .font(.subheadline.weight(.semibold))
                                    Text(item.recognition)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            .padding(11)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: 9).fill(Color(.secondarySystemBackground)))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle("Case matrix")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WorkshopCaseDetailView: View {
    let item: CubeMethodCase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "\(item.method.uppercased()) / \(item.season.uppercased())",
                    title: item.title,
                    detail: item.phase
                )

                VStack(alignment: .leading, spacing: 12) {
                    WorkshopDetailRow(label: "Cue", value: item.recognition)
                    WorkshopDetailRow(label: "Trigger", value: item.trigger)
                    WorkshopDetailRow(label: "Algorithm", value: item.algorithm, mono: true)
                    WorkshopDetailRow(label: "Hands", value: item.fingertrick)
                    WorkshopDetailRow(label: "Why", value: item.why)
                    if let url = URL(string: item.source) {
                        Link("Reference", destination: url)
                            .font(.caption)
                    }
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 11).fill(Color(.secondarySystemBackground)))
            }
            .padding(16)
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WorkshopDetailRow: View {
    let label: String
    let value: String
    var mono = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(.caption2.weight(.bold))
                .kerning(1.1)
                .foregroundColor(RahhStyle.accent)
            Text(value)
                .font(mono ? .caption.monospaced() : .caption)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct WorkshopEngineRunListView: View {
    @State private var runs: [WorkshopEngineRun] = WorkshopStore.load("workshopEngineRuns", [WorkshopEngineRun]())
    @State private var first = ChessEngineCatalog.assets[0].id
    @State private var second = ChessEngineCatalog.assets[min(1, ChessEngineCatalog.assets.count - 1)].id
    @State private var position = ""
    @State private var verdict = ""
    @State private var note = ""

    private var recent: [WorkshopEngineRun] { Array(runs.suffix(14).reversed()) }

    private func name(for id: String) -> String {
        ChessEngineCatalog.assets.first(where: { $0.id == id })?.name ?? id
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "ENGINES / RUNS",
                    title: "Write the verdict",
                    detail: "A short note after each comparison beats a pile of unfinished games."
                )

                VStack(alignment: .leading, spacing: 9) {
                    Picker("First", selection: $first) {
                        ForEach(ChessEngineCatalog.assets) { Text($0.name).tag($0.id) }
                    }
                    .pickerStyle(.menu)
                    Picker("Second", selection: $second) {
                        ForEach(ChessEngineCatalog.assets) { Text($0.name).tag($0.id) }
                    }
                    .pickerStyle(.menu)
                    WorkshopMultilineField(title: "Position or FEN", text: $position, monospaced: true, lines: 3)
                    TextField("Verdict", text: $verdict)
                    WorkshopMultilineField(title: "Note", text: $note, lines: 3)
                    Button("Save run") { save() }
                        .buttonStyle(.borderedProminent)
                        .disabled(verdict.isEmpty)
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 11).fill(Color(.secondarySystemBackground)))

                if recent.isEmpty {
                    WorkshopEmptyCard(text: "No engine runs saved yet.")
                } else {
                    ForEach(recent) { run in
                        VStack(alignment: .leading, spacing: 5) {
                            Text("\(name(for: run.first)) vs \(name(for: run.second))")
                                .font(.subheadline.weight(.semibold))
                            Text(run.verdict)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(RahhStyle.mint)
                            if !run.note.isEmpty {
                                Text(run.note)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Text(WorkshopFormat.date.string(from: run.date))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 9).fill(Color(.tertiarySystemBackground)))
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle("Engine runs")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func save() {
        let run = WorkshopEngineRun(
            id: UUID().uuidString,
            date: Date(),
            first: first,
            second: second,
            position: position.trimmingCharacters(in: .whitespacesAndNewlines),
            verdict: verdict.trimmingCharacters(in: .whitespaces),
            note: note.trimmingCharacters(in: .whitespaces)
        )
        runs.append(run)
        WorkshopStore.save(runs, "workshopEngineRuns")
        position = ""
        verdict = ""
        note = ""
    }
}

struct WorkshopGoalsView: View {
    @State private var goals: [WorkshopGoal] = WorkshopStore.load("workshopGoals", [])
    @State private var title = ""

    private var doneCount: Int { goals.filter { $0.progress >= $0.target }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "PLAN / GOALS",
                    title: "Small targets",
                    detail: "Three or four is enough. Finish one before you add another."
                )

                HStack(spacing: 8) {
                    WorkshopStatBadge(value: "\(goals.count)", label: "goals")
                    WorkshopStatBadge(value: "\(doneCount)", label: "finished")
                }

                HStack {
                    TextField("New goal", text: $title)
                    Button("Add") { add() }
                        .buttonStyle(.borderedProminent)
                        .disabled(title.isEmpty)
                }

                if goals.isEmpty {
                    WorkshopEmptyCard(text: "Try: 100 F2L reps, 20 game notes, or one clean album.")
                } else {
                    ForEach(goals.indices, id: \.self) { index in
                        WorkshopGoalCard(
                            goal: $goals[index],
                            onDelete: {
                                goals.remove(at: index)
                                persist()
                            },
                            onChange: persist
                        )
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle("Goals")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func add() {
        let goal = WorkshopGoal(
            id: UUID().uuidString,
            title: title.trimmingCharacters(in: .whitespaces),
            detail: "Add a short detail when you have one.",
            progress: 0,
            target: 10
        )
        goals.append(goal)
        persist()
        title = ""
    }

    private func persist() {
        WorkshopStore.save(goals, "workshopGoals")
    }
}

struct WorkshopGoalCard: View {
    @Binding var goal: WorkshopGoal
    let onDelete: () -> Void
    let onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.title)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                        .font(.caption)
                }
            }
            Text(goal.detail)
                .font(.caption)
                .foregroundColor(.secondary)
            ProgressView(value: Double(min(goal.progress, goal.target)), total: Double(max(goal.target, 1)))
            HStack {
                Stepper("\(goal.progress) / \(goal.target)", value: $goal.progress, in: 0...max(goal.target, 1))
                    .font(.caption)
                    .onChange(of: goal.progress) { _ in onChange() }
                Spacer()
                if goal.progress >= goal.target {
                    Text("done")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(RahhStyle.mint)
                }
            }
        }
        .padding(13)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemBackground)))
    }
}

struct WorkshopScratchpadView: View {
    @State private var notes: [WorkshopNote] = WorkshopStore.load("workshopNotes", [])
    @State private var title = ""
    @State private var bodyText = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "MEMO / SCRATCHPAD",
                    title: "Write it down",
                    detail: "No folders, no tags, no sync. Just the note."
                )

                VStack(alignment: .leading, spacing: 9) {
                    TextField("Title", text: $title)
                    WorkshopMultilineField(title: "Note", text: $bodyText, lines: 6)
                    Button("Save note") { save() }
                        .buttonStyle(.borderedProminent)
                        .disabled(title.isEmpty && bodyText.isEmpty)
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 11).fill(Color(.secondarySystemBackground)))

                if notes.isEmpty {
                    WorkshopEmptyCard(text: "No notes yet.")
                } else {
                    ForEach(Array(notes.reversed().enumerated()), id: \.element.id) { _, note in
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Text(note.title.isEmpty ? "Untitled" : note.title)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Button {
                                    UIPasteboard.general.string = note.body
                                } label: {
                                    Image(systemName: "doc.on.doc")
                                        .font(.caption)
                                }
                            }
                            Text(note.body)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(WorkshopFormat.date.string(from: note.date))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 9).fill(Color(.tertiarySystemBackground)))
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle("Scratchpad")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func save() {
        let note = WorkshopNote(
            id: UUID().uuidString,
            date: Date(),
            title: title.trimmingCharacters(in: .whitespaces),
            body: bodyText.trimmingCharacters(in: .whitespaces)
        )
        notes.append(note)
        WorkshopStore.save(notes, "workshopNotes")
        title = ""
        bodyText = ""
    }
}

struct WorkshopBadgeGalleryView: View {
    @AppStorage("workshopCubeReps") private var cubeReps = 0
    @AppStorage("workshopChordReps") private var chordReps = 0
    @AppStorage("workshopDrillHits") private var drillHits = 0
    private let games = WorkshopStore.load("workshopGames", [WorkshopGame]())
    private let solves = WorkshopStore.load("workshopSolves", [WorkshopSolve]())
    private let sessions = WorkshopStore.load("workshopSessions", [WorkshopSession]())

    private var badges: [WorkshopBadge] {
        [
            WorkshopBadge(id: "first-rep", title: "First rep", note: "One cube rep logged.", symbol: "cube.fill", earned: cubeReps + chordReps >= 1),
            WorkshopBadge(id: "fifty-reps", title: "Fifty reps", note: "Fifty cube reps logged.", symbol: "50.circle.fill", earned: cubeReps + chordReps >= 50),
            WorkshopBadge(id: "drill-ten", title: "Ten known", note: "Ten drills marked as known.", symbol: "checkmark.circle.fill", earned: drillHits >= 10),
            WorkshopBadge(id: "game-one", title: "First game", note: "One game in the journal.", symbol: "book.closed.fill", earned: !games.isEmpty),
            WorkshopBadge(id: "game-ten", title: "Ten games", note: "Ten games in the journal.", symbol: "book.stack.fill", earned: games.count >= 10),
            WorkshopBadge(id: "solve-five", title: "Five solves", note: "Five solves logged.", symbol: "stopwatch.fill", earned: solves.count >= 5),
            WorkshopBadge(id: "session-five", title: "Five blocks", note: "Five training blocks logged.", symbol: "chart.bar.fill", earned: sessions.count >= 5),
            WorkshopBadge(id: "steady", title: "Steady hand", note: "Twenty chord reps.", symbol: "hand.point.up.left.fill", earned: chordReps >= 20)
        ]
    }

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "BADGES / SHELF",
                    title: "Earned the hard way",
                    detail: "These only move when you log the work."
                )

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(badges) { badge in
                        VStack(spacing: 8) {
                            Image(systemName: badge.symbol)
                                .font(.title2)
                                .foregroundColor(badge.earned ? RahhStyle.accent : .secondary)
                            Text(badge.title)
                                .font(.caption.weight(.semibold))
                            Text(badge.note)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, minHeight: 120)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(badge.earned ? RahhStyle.accent.opacity(0.10) : Color(.tertiarySystemBackground)))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(badge.earned ? RahhStyle.accent.opacity(0.30) : Color(.separator).opacity(0.4), lineWidth: 1))
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle("Badges")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WorkshopLibraryIndexView: View {
    @State private var corpus = 0
    @State private var query = ""
    private let shelves = ["Drill notes", "Game notes", "Cube notes", "Engine notes", "Coaching notes"]

    private var sourceLines: [String] {
        switch corpus {
        case 0: return WorkshopLibrary.drillNotes
        case 1: return WorkshopLibrary.gameNotes
        case 2: return WorkshopLibrary.cubeLabNotes
        case 3: return WorkshopLibrary.engineNotes
        default: return WorkshopLibrary.coachingDeep
        }
    }

    private var results: [String] {
        let term = query.trimmingCharacters(in: .whitespaces).lowercased()
        let pool = term.isEmpty ? sourceLines : sourceLines.filter { $0.lowercased().contains(term) }
        return Array(pool.prefix(160))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            WorkshopSectionHeader(
                kicker: "LIBRARY / INDEX",
                title: shelves[corpus],
                detail: "Offline notes. Search is plain text, on purpose."
            )

            Picker("Shelf", selection: $corpus) {
                ForEach(0..<shelves.count, id: \.self) { Text(shelves[$0]).tag($0) }
            }
            .pickerStyle(.segmented)

            TextField("Search \(sourceLines.count) notes", text: $query)
                .textFieldStyle(.roundedBorder)

            Text("\(results.count) shown")
                .font(.caption2)
                .foregroundColor(.secondary)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(results, id: \.self) { line in
                        Text(line.replacingOccurrences(of: "|", with: "  ·  "))
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(11)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(.secondarySystemBackground)))
                    }
                }
            }
        }
        .padding(16)
        .navigationTitle("Deep reference")
        .navigationBarTitleDisplayMode(.inline)
    }
}

extension WorkshopLibrary {
    static let drillNotes: [String] = RahhResourceLibrary.lines(named: "workshop_drill_notes")
}
extension WorkshopLibrary {
    static let gameNotes: [String] = RahhResourceLibrary.lines(named: "workshop_game_notes")
}
extension WorkshopLibrary {
    static let cubeLabNotes: [String] = RahhResourceLibrary.lines(named: "workshop_cube_lab_notes")
}
extension WorkshopLibrary {
    static let engineNotes: [String] = RahhResourceLibrary.lines(named: "workshop_engine_notes")
}
extension WorkshopLibrary {
    static let coachingDeep: [String] = RahhResourceLibrary.lines(named: "workshop_coaching_deep")
}
enum RahhResourceLibrary {
    static func lines(named name: String) -> [String] {
        guard let url = Bundle.main.url(
            forResource: name,
            withExtension: "txt",
            subdirectory: "Reference"
        ), let data = try? Data(contentsOf: url),
           let text = String(data: data, encoding: .utf8) else { return [] }
        return text.split(separator: "\n").map(String.init)
    }
}

struct ChessVaultRecord: Identifiable, Hashable, Sendable {
    let fen: String
    let bestMove: String
    let playedMove: String
    let playedEval: Int
    let bestEval: Int
    let gradeCode: Int
    let tagCode: Int
    let eloBand: Int
    let depth: Int
    let ply: Int

    var id: String { fen + playedMove }

    init(data: Data) {
        fen = Self.fixed(data, 0, 96)
        bestMove = Self.fixed(data, 96, 5)
        playedMove = Self.fixed(data, 101, 5)
        playedEval = Int(Int16(bitPattern: UInt16(truncatingIfNeeded: Self.number(data, 106, 2))))
        bestEval = Int(Int16(bitPattern: UInt16(truncatingIfNeeded: Self.number(data, 108, 2))))
        gradeCode = Int(data[110])
        tagCode = Int(data[111])
        eloBand = Int(Self.number(data, 112, 2))
        depth = Int(data[114])
        ply = Int(data[115])
    }

    private static func fixed(_ data: Data, _ offset: Int, _ length: Int) -> String {
        let bytes = Array(data[offset..<(offset + length)])
        let used = bytes.firstIndex(of: 0) ?? bytes.count
        return String(decoding: bytes[..<used], as: UTF8.self)
    }

    private static func number(_ data: Data, _ offset: Int, _ length: Int) -> UInt32 {
        var value: UInt32 = 0
        for index in 0..<length {
            value |= UInt32(data[offset + index]) << (8 * index)
        }
        return value
    }

    private var sideSign: Int {
        let parts = fen.split(separator: " ")
        return parts.count > 1 && String(parts[1]) == "b" ? -1 : 1
    }

    private var signedEval: Int { playedEval * sideSign }
    private var signedBest: Int { bestEval * sideSign }

    var lossCentipawns: Int { max(0, (bestEval - playedEval) * sideSign) }

    var quality: Double { max(0.04, 1 - Double(lossCentipawns) / 500) }

    private func text(_ centipawns: Int) -> String {
        let value = Double(centipawns) / 100
        return String(format: value >= 0 ? "+%.2f" : "%.2f", value)
    }

    var evalText: String { text(signedEval) }
    var bestEvalText: String { text(signedBest) }

    var gradeTitle: String {
        let names = ["Best", "Good", "Inaccuracy", "Mistake", "Blunder", "Brilliant"]
        return gradeCode < names.count ? names[gradeCode] : "Unknown"
    }

    var gradeColor: Color {
        switch gradeCode {
        case 5: return .purple
        case 4: return .red
        case 3: return .orange
        case 2: return .yellow
        case 1: return .green
        default: return RahhStyle.mint
        }
    }

    var tagTitle: String {
        let names = ["Quiet", "Capture", "Sacrifice", "Opening", "Endgame", "Promotion"]
        return tagCode < names.count ? names[tagCode] : "Idea"
    }
}

enum ChessVault {
    static let shardCount = 10
    static let bucketCount = 4096
    static let recordSize = 250
    static let headerSize = 16500
    static let offsetsStart = 112

    static let formatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        formatter.allowedUnits = [.useGB, .useMB]
        return formatter
    }()

    static func url(for shard: Int) -> URL? {
        Bundle.main.url(
            forResource: String(format: "chess-vault-%02d", shard),
            withExtension: "bin",
            subdirectory: "AnalysisVault"
        )
    }

    static var allURLs: [URL] {
        (1...shardCount).compactMap { url(for: $0) }
    }

    static func totalBytes() -> Int64 {
        allURLs.reduce(Int64(0)) { total, url in
            guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
                  let number = attributes[.size] as? NSNumber else { return total }
            return total + number.int64Value
        }
    }

    static func recordCount() -> Int {
        var total = 0
        for shard in 1...shardCount {
            guard let url = url(for: shard),
                  let handle = try? FileHandle(forReadingFrom: url) else { continue }
            defer { try? handle.close() }
            total += Int(readHeader(handle)?.count ?? 0)
        }
        return total
    }

    static func band(for elo: Int) -> Int {
        if elo < 1000 { return 800 }
        if elo < 1400 { return 1200 }
        if elo < 1800 { return 1600 }
        if elo < 2200 { return 2000 }
        return 2400
    }

    static func tolerance(for elo: Int) -> Int {
        max(15, 100 - (elo - 600) / 24)
    }

    static func sample(for elo: Int) -> ChessVaultRecord? {
        let shard = min(shardCount, max(1, (band(for: elo) - 800) / 400 + 1))
        guard let url = url(for: shard),
              let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }
        guard readHeader(handle) != nil,
              let data = readAt(handle, offset: UInt64(headerSize), length: recordSize),
              data.count == recordSize else { return nil }
        return ChessVaultRecord(data: data)
    }

    static func analyze(fen: String, elo: Int) -> ChessVaultRecord? {
        let key = normalized(fen)
        let targetBucket = bucket(key)
        var best: (record: ChessVaultRecord, distance: Int)?

        for shard in 1...shardCount {
            guard let url = url(for: shard),
                  let handle = try? FileHandle(forReadingFrom: url) else { continue }
            defer { try? handle.close() }

            guard let header = readHeader(handle),
                  header.buckets == bucketCount,
                  header.recordSize == recordSize else { continue }

            let tableOffset = UInt64(offsetsStart + targetBucket * 4)
            guard let offsets = readAt(handle, offset: tableOffset, length: 8),
                  offsets.count == 8 else { continue }

            let start = number(offsets, 0, 4)
            let end = number(offsets, 4, 4)
            guard end > start else { continue }

            let byteCount = Int(end - start) * recordSize
            let recordOffset = UInt64(headerSize) + UInt64(start) * UInt64(recordSize)
            guard let data = readAt(handle, offset: recordOffset, length: byteCount) else { continue }

            var position = 0
            while position + recordSize <= data.count {
                let slice = data.subdata(in: position..<(position + recordSize))
                position += recordSize
                guard fixed(slice, 0, 96) == key else { continue }

                let record = ChessVaultRecord(data: slice)
                let distance = abs(record.eloBand - elo)
                if best == nil || distance < best!.distance {
                    best = (record, distance)
                }
            }
        }
        return best?.record
    }

    private struct Header {
        let count: UInt32
        let buckets: UInt32
        let recordSize: UInt16
    }

    private static func readAt(_ handle: FileHandle, offset: UInt64, length: Int) -> Data? {
        guard (try? handle.seek(toOffset: offset)) != nil else { return nil }
        return try? handle.read(upToCount: length)
    }

    private static func readHeader(_ handle: FileHandle) -> Header? {
        guard let data = readAt(handle, offset: 0, length: 16),
              data.count == 16,
              String(decoding: data[0..<4], as: UTF8.self) == "RVLT" else { return nil }
        return Header(
            count: number(data, 4, 4),
            buckets: number(data, 8, 4),
            recordSize: UInt16(truncatingIfNeeded: number(data, 12, 2))
        )
    }

    private static func normalized(_ fen: String) -> String {
        let parts = fen.split(separator: " ")
        guard parts.count >= 4 else { return fen }
        return parts.prefix(4).joined(separator: " ") + " 0 1"
    }

    private static func fixed(_ data: Data, _ offset: Int, _ length: Int) -> String {
        let bytes = Array(data[offset..<(offset + length)])
        let used = bytes.firstIndex(of: 0) ?? bytes.count
        return String(decoding: bytes[..<used], as: UTF8.self)
    }

    private static func number(_ data: Data, _ offset: Int, _ length: Int) -> UInt32 {
        var value: UInt32 = 0
        for index in 0..<length {
            value |= UInt32(data[offset + index]) << (8 * index)
        }
        return value
    }

    private static func bucket(_ key: String) -> Int {
        var hash: UInt32 = 2166136261
        for byte in key.utf8 {
            hash = (hash ^ UInt32(byte)) &* 16777619
        }
        return Int(hash % UInt32(bucketCount))
    }
}

enum ChessVaultRating {
    static func expected(player: Int, opponent: Int) -> Double {
        1 / (1 + pow(10, Double(opponent - player) / 400))
    }

    static func kFactor(for player: Int) -> Double {
        if player >= 2400 { return 10 }
        if player >= 2000 { return 20 }
        return 32
    }

    static func next(player: Int, opponent: Int, score: Double) -> Int {
        let change = kFactor(for: player) * (score - expected(player: player, opponent: opponent))
        return max(600, min(2600, Int((Double(player) + change).rounded())))
    }
}

struct WorkshopRatingEvent: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let date: Date
    let before: Int
    let after: Int
    let opponent: Int
    let score: Double
    let result: String
}

struct ChessMoveReview: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let ply: Int
    let san: String
    let title: String
    let icon: String
    let tag: String
    let loss: Int
    let bestMove: String
    let source: String
}

struct WorkshopChessLesson: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let date: Date
    let opponent: String
    let result: String
    let verdict: String
    let bestGrade: String
    let bestIcon: String
    let focusTitle: String
    let focusDetail: String
    let stockfishStyle: String
    let drill: String
    let reviews: [ChessMoveReview]
}

enum ChessLessonBuilder {
    static func build(
        result: String,
        botName: String,
        reviews: [ChessMoveReview],
        maiaPick: String? = nil
    ) -> WorkshopChessLesson {
        let fallback = ChessMoveReview(
            id: "none",
            ply: 0,
            san: "—",
            title: "None",
            icon: "questionmark.circle",
            tag: "No moves",
            loss: 0,
            bestMove: "",
            source: "heuristic"
        )
        let best = reviews.max { rank($0.title) < rank($1.title) } ?? fallback
        let worst = reviews.max { $0.loss < $1.loss } ?? fallback
        let outcome = result.lowercased()

        let verdict: String
        if outcome.contains("win") {
            verdict = "You won against \(botName). Your highest grade was \(best.title). I am sending the game to the offline checker so the lesson targets the move that nearly slipped."
        } else if outcome.contains("loss") || outcome.contains("resign") {
            verdict = "You lost to \(botName). Your highest grade was \(best.title). The helpful part is not the result; it is the decision we can repair before the next game."
        } else {
            verdict = "You drew \(botName). Your highest grade was \(best.title). Let's turn the close positions into a repeatable plan."
        }

        let focusTitle: String
        let focusDetail: String
        switch worst.title {
        case "Blunder", "Mistake", "Inaccuracy":
            focusTitle = "Final safety scan"
            focusDetail = "Your worst move was \(worst.san) (\(worst.title), \(worst.loss) cp). Before committing, scan checks, captures, threats, and loose pieces in that order."
        case "Book":
            focusTitle = "Turn book moves into a plan"
            focusDetail = "You stayed in book. After the known line, choose a plan: improve the worst piece, open a file, or challenge the center."
        case "Brilliant", "Best", "Great":
            focusTitle = "Repeat your best shape"
            focusDetail = "Your worst move was still \(worst.title). Keep developing with purpose, keep the king safe, and avoid moving the same piece twice."
        default:
            focusTitle = "Build one simple habit"
            focusDetail = "Play a few graded games, then review the move with the largest loss. One habit per game is enough."
        }

        var checked: String
        if worst.bestMove.isEmpty {
            checked = "Local Stockfish check: no saved best move for \(worst.san). Replay the position and name the threat before choosing again."
        } else {
            checked = "Local Stockfish check: \(worst.san) lost \(worst.loss) cp; the engine preferred \(worst.bestMove). Replay it in Live analysis to confirm."
        }
        if let pick = maiaPick, !pick.isEmpty {
            checked += " Maia-2 human pick was \(pick), which is useful for comparing human style with engine truth."
        }

        let drill: String
        if worst.bestMove.isEmpty {
            drill = "Drill: replay the game, stop before \(worst.san), and write down checks, captures, threats, and loose pieces."
        } else {
            drill = "Drill: set up the position before \(worst.san), find \(worst.bestMove) yourself, then replay the game from there."
        }

        return WorkshopChessLesson(
            id: UUID().uuidString,
            date: Date(),
            opponent: botName,
            result: result,
            verdict: verdict,
            bestGrade: best.title,
            bestIcon: best.icon,
            focusTitle: focusTitle,
            focusDetail: focusDetail,
            stockfishStyle: checked,
            drill: drill,
            reviews: Array(reviews.suffix(5))
        )
    }

    private static func rank(_ title: String) -> Int {
        switch title {
        case "Brilliant": return 6
        case "Best": return 5
        case "Great": return 4
        case "Book": return 3
        case "Inaccuracy": return 2
        case "Mistake": return 1
        default: return 0
        }
    }
}

enum ChessBotStyle: String, Sendable {
    case human
    case engine

    var title: String {
        switch self {
        case .human: return "Human"
        case .engine: return "Engine"
        }
    }
}

struct PlayableChessBot: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let elo: Int
    let style: ChessBotStyle
    let icon: String
    let note: String
}

enum ChessBotRoster {
    static let all: [PlayableChessBot] = [
        PlayableChessBot(
            id: "maia-800",
            name: "Maia 800",
            elo: 800,
            style: .human,
            icon: "person.crop.circle",
            note: "Loose human moves. Good for building confidence and pattern spotting."
        ),
        PlayableChessBot(
            id: "maia-1200",
            name: "Maia 1200",
            elo: 1200,
            style: .human,
            icon: "person.crop.circle",
            note: "Club-level human choices, including ordinary mistakes."
        ),
        PlayableChessBot(
            id: "maia-1600",
            name: "Maia 1600",
            elo: 1600,
            style: .human,
            icon: "person.crop.circle",
            note: "A steady human opponent that punishes simple drops."
        ),
        PlayableChessBot(
            id: "maia-2000",
            name: "Maia 2000",
            elo: 2000,
            style: .human,
            icon: "person.crop.circle",
            note: "Strong human pattern play with fewer free moves."
        ),
        PlayableChessBot(
            id: "engine-1400",
            name: "Engine 1400",
            elo: 1400,
            style: .engine,
            icon: "cpu",
            note: "Objective and tactical. Punishes tactical oversights immediately."
        ),
        PlayableChessBot(
            id: "engine-2200",
            name: "Engine 2200",
            elo: 2200,
            style: .engine,
            icon: "cpu",
            note: "Sharp local pattern engine. Expect a hard game from move one."
        )
    ]

    static func bot(_ id: String) -> PlayableChessBot {
        all.first(where: { $0.id == id }) ?? all[1]
    }

    static func nearestRating(_ elo: Int) -> PlayableChessBot {
        all.min { abs($0.elo - elo) < abs($1.elo - elo) } ?? all[1]
    }
}

enum ChessBotEngine {
    struct Choice {
        let move: ChessMove
        let san: String
        let score: Int
        let source: String
        let say: String
    }

    static func move(for position: ChessPosition, bot: PlayableChessBot) -> Choice? {
        let legal = position.legalMoves(for: position.turn)
        guard !legal.isEmpty else { return nil }

        if bot.style == .engine,
           let evaluation = LocalStockfish.analyze(fen: position.fen, elo: bot.elo, depth: 5, movetime: 140),
           let engineMove = LocalStockfish.move(fromUCI: evaluation.bestMove, in: position) {
            let san = position.san(for: engineMove)
            let say = speech(for: san, source: "local stockfish", bot: bot, position: position, move: engineMove)
            return Choice(
                move: engineMove,
                san: san,
                score: evaluation.score,
                source: "local stockfish",
                say: say
            )
        }

        if bot.style == .human,
           let prediction = LocalMaia.bestMove(
               for: position,
               selfElo: bot.elo,
               opponentElo: LocalMaia.playerElo()
           ),
           let maiaMove = LocalStockfish.move(fromUCI: prediction.uci, in: position) {
            return choice(
                for: maiaMove,
                source: prediction.source,
                score: Int(prediction.probability * 1000),
                bot: bot,
                position: position
            )
        }

        if usesVault(bot),
           let record = ChessVault.analyze(fen: position.fen, elo: bot.elo) {
            let preferred = bot.style == .human ? record.playedMove : record.bestMove
            let vaultMove = legal.first(where: { uci($0) == preferred })
                ?? legal.first(where: { uci($0) == record.bestMove })
            if let vaultMove {
                let source = uci(vaultMove) == record.playedMove && bot.style == .human
                    ? "vault human"
                    : "vault best"
                let san = position.san(for: vaultMove)
                let say = speech(for: san, source: source, bot: bot, position: position, move: vaultMove)
                return Choice(move: vaultMove, san: san, score: 1000, source: source, say: say)
            }
        }

        let scored = legal.map { move -> (move: ChessMove, score: Int) in
            (move, score(position, move, bot: bot))
        }.sorted { $0.score > $1.score }

        let picked = pick(scored, bot: bot)
        let bestScore = scored.first?.score ?? picked.score
        let source = picked.score < bestScore - 120
            ? "human slip"
            : (bot.style == .engine ? "engine pattern" : "human pattern")
        let san = position.san(for: picked.move)
        let say = speech(for: san, source: source, bot: bot, position: position, move: picked.move)
        return Choice(move: picked.move, san: san, score: picked.score, source: source, say: say)
    }

    static func choice(
        for move: ChessMove,
        source: String,
        score: Int,
        bot: PlayableChessBot,
        position: ChessPosition
    ) -> Choice {
        let san = position.san(for: move)
        return Choice(
            move: move,
            san: san,
            score: score,
            source: source,
            say: speech(for: san, source: source, bot: bot, position: position, move: move)
        )
    }

    static func speech(
        for san: String,
        source: String,
        bot: PlayableChessBot,
        position: ChessPosition,
        move: ChessMove
    ) -> String {
        var after = position
        after.apply(move)
        let check = after.inCheck(after.turn)

        let base: String
        switch source {
        case "vault human":
            base = "I would play \(san). Players around \(bot.elo) pick this a lot, so I am going with the human move."
        case "human slip":
            base = "I am trying \(san). It is not the cleanest move, but people my rating do play it."
        case "engine pattern":
            base = "\(san) is my practical choice: develop, cover weaknesses, and keep the king safe."
        case "local stockfish":
            base = "Stockfish checked the position and chose \(san). That is the local engine move, not a guess."
        case "maia2 rapid":
            base = "Maia-2 chose \(san). That is the bundled human-style model, so expect a practical move rather than a perfect one."
        case "maia2 online":
            base = "Online Maia chose \(san). The remote human-style service answered before the offline fallback."
        default:
            base = bot.style == .human
                ? "I like \(san). It is simple and keeps the game going."
                : "\(san) scores best in my local pattern check."
        }
        return check ? base + " It gives check." : base
    }

    static func uci(_ move: ChessMove) -> String {
        let promotion: String
        if let promoted = move.promotion {
            switch promoted {
            case .queen: promotion = "q"
            case .rook: promotion = "r"
            case .bishop: promotion = "b"
            case .knight: promotion = "n"
            case .pawn, .king: promotion = ""
            }
        } else {
            promotion = ""
        }
        return move.from.notation + move.to.notation + promotion
    }

    private static func usesVault(_ bot: PlayableChessBot) -> Bool {
        if bot.style == .engine { return true }
        let chance = min(0.82, max(0.08, (Double(bot.elo) - 600) / 2400))
        return Double.random(in: 0...1) < chance
    }

    private static func pick(
        _ scored: [(move: ChessMove, score: Int)],
        bot: PlayableChessBot
    ) -> (move: ChessMove, score: Int) {
        guard !scored.isEmpty else { fatalError("empty legal move list") }
        let strength = min(1, max(0, (Double(bot.elo) - 600) / 2000))
        let slipChance = bot.style == .engine
            ? max(0.02, 0.18 - strength * 0.16)
            : max(0.08, 0.34 - strength * 0.22)

        if Double.random(in: 0...1) < slipChance {
            let fraction = bot.style == .engine ? 0.45 : 0.65
            let poolSize = max(1, Int(Double(scored.count) * fraction))
            return Array(scored.suffix(poolSize)).randomElement() ?? scored[0]
        }

        let top = bot.style == .engine
            ? max(1, 3 - Int(strength * 2))
            : max(1, 5 - Int(strength * 3))
        return Array(scored.prefix(top)).randomElement() ?? scored[0]
    }

    private static func score(_ position: ChessPosition, _ move: ChessMove, bot: PlayableChessBot) -> Int {
        let mover = position.turn
        let sign = mover == .white ? 1 : -1
        let beforeMobility = ChessHeuristic.mobility(position, for: mover)
        var after = position
        after.apply(move)

        var value = ChessHeuristic.material(after) * 10 * sign
        value += (ChessHeuristic.mobility(after, for: mover) - beforeMobility) * 4
        value += centerScore(after, mover) * 7
        value += developmentBonus(position, move, mover)
        value -= hangingPenalty(after, move, mover)
        if after.inCheck(mover.opposite) { value += 24 }
        if move.isCastle { value += 30 }
        if let promotion = move.promotion {
            value += promotion == .queen ? 180 : 70
        }

        let noise = bot.style == .engine ? 6 : max(8, 22 - bot.elo / 100)
        return value + Int.random(in: -noise...noise)
    }

    private static func centerScore(_ position: ChessPosition, _ color: ChessColor) -> Int {
        let squares = [
            ChessSquare(file: 3, rank: 3), ChessSquare(file: 4, rank: 3),
            ChessSquare(file: 3, rank: 4), ChessSquare(file: 4, rank: 4)
        ]
        var total = 0
        for square in squares {
            if let piece = position.pieces[square], piece.color == color { total += 1 }
        }
        return total
    }

    private static func developmentBonus(_ before: ChessPosition, _ move: ChessMove, _ color: ChessColor) -> Int {
        guard let piece = before.piece(at: move.from),
              piece.kind != .pawn, piece.kind != .king,
              move.from.rank == color.homeRank,
              move.to.rank != color.homeRank else { return 0 }
        return 18
    }

    private static func hangingPenalty(_ position: ChessPosition, _ move: ChessMove, _ mover: ChessColor) -> Int {
        guard let moved = position.pieces[move.to] else { return 0 }
        let capturedByOpponent = position.legalMoves(for: mover.opposite).contains { $0.to == move.to }
        guard capturedByOpponent else { return 0 }
        return pieceValue(moved.kind) / 20
    }

    private static func pieceValue(_ kind: ChessKind) -> Int {
        switch kind {
        case .pawn: return 100
        case .knight: return 320
        case .bishop: return 330
        case .rook: return 500
        case .queen: return 900
        case .king: return 0
        }
    }
}

struct ChessMoveGrade: Identifiable {
    let id = UUID()
    let title: String
    let color: Color
    let loss: Int
    let evalCentipawns: Int
    let bestCentipawns: Int
    let tag: String
    let source: String

    var icon: String {
        switch title {
        case "Brilliant": return "sparkles"
        case "Best": return "star.fill"
        case "Great": return "checkmark.seal.fill"
        case "Book": return "book.fill"
        case "Inaccuracy": return "exclamationmark.circle"
        case "Mistake": return "exclamationmark.triangle.fill"
        case "Blunder": return "xmark.octagon.fill"
        default: return "checkmark.circle.fill"
        }
    }

    private func text(_ centipawns: Int) -> String {
        let value = Double(centipawns) / 100
        return String(format: value >= 0 ? "+%.2f" : "%.2f", value)
    }

    var evalText: String { text(evalCentipawns) }
    var bestEvalText: String { text(bestCentipawns) }

    static func heuristic(
        tag: ChessMoveTag,
        before: ChessPosition,
        after: ChessPosition,
        move: ChessMove,
        elo: Int,
        ply: Int
    ) -> ChessMoveGrade {
        let sign = before.turn == .white ? 1 : -1
        let mobility = (ChessHeuristic.mobility(after, for: before.turn) - ChessHeuristic.mobility(before, for: before.turn)) * 6 * sign
        let evaluation = ChessHeuristic.material(after) * 10 + mobility
        let tolerance = ChessVault.tolerance(for: elo)
        let book = ply < 24

        let title: String
        let color: Color
        let loss: Int
        switch tag {
        case .brilliant:
            title = book ? "Book" : "Brilliant"
            color = book ? .blue : .purple
            loss = 0
        case .best:
            title = book ? "Book" : "Best"
            color = book ? .blue : RahhStyle.mint
            loss = 0
        case .good:
            title = book ? "Book" : "Great"
            color = book ? .blue : .green
            loss = max(1, tolerance / 3)
        case .inaccuracy:
            title = "Inaccuracy"
            color = .yellow
            loss = tolerance
        case .mistake:
            title = "Mistake"
            color = .orange
            loss = tolerance * 2
        case .blunder:
            title = "Blunder"
            color = .red
            loss = tolerance * 4
        }

        let label = book ? "Book" : tag.title
        return ChessMoveGrade(
            title: title,
            color: color,
            loss: loss,
            evalCentipawns: sign == 1 ? evaluation : -evaluation,
            bestCentipawns: (sign == 1 ? evaluation : -evaluation) + loss,
            tag: label,
            source: "heuristic"
        )
    }

    static func engine(
        beforeScore: Int,
        afterScore: Int,
        before: ChessPosition,
        after: ChessPosition,
        move: ChessMove,
        elo: Int,
        ply: Int
    ) -> ChessMoveGrade {
        let moverAfter = -afterScore
        let rawLoss = beforeScore - moverAfter
        let loss = max(0, min(rawLoss, 1000))
        let tolerance = ChessVault.tolerance(for: elo)
        let book = ply < 24

        func pieceValue(_ kind: ChessKind) -> Int {
            switch kind {
            case .pawn: return 100
            case .knight: return 320
            case .bishop: return 330
            case .rook: return 500
            case .queen: return 900
            case .king: return 0
            }
        }

        let moving = before.piece(at: move.from)
        let captured = before.piece(at: move.to)
        let capturedValue = (captured.map { pieceValue($0.kind) } ?? 0) + (move.isEnPassant ? 100 : 0)
        let sacrifice = !move.isCastle
            && (moving.map { pieceValue($0.kind) } ?? 0) - capturedValue >= 180

        let title: String
        let color: Color
        if book && loss <= tolerance {
            title = "Book"
            color = .blue
        } else if sacrifice && loss <= max(20, tolerance / 3) {
            title = "Brilliant"
            color = .purple
        } else if loss <= 10 {
            title = "Best"
            color = RahhStyle.mint
        } else if loss <= tolerance {
            title = "Great"
            color = .green
        } else if loss <= tolerance * 2 {
            title = "Inaccuracy"
            color = .yellow
        } else if loss <= tolerance * 4 {
            title = "Mistake"
            color = .orange
        } else {
            title = "Blunder"
            color = .red
        }

        let tag: String
        if move.promotion != nil {
            tag = "Promotion"
        } else if sacrifice {
            tag = "Sacrifice"
        } else if captured != nil || move.isEnPassant {
            tag = "Capture"
        } else if book {
            tag = "Book"
        } else if after.pieces.count <= 12 {
            tag = "Endgame"
        } else {
            tag = "Quiet"
        }

        return ChessMoveGrade(
            title: title,
            color: color,
            loss: loss,
            evalCentipawns: moverAfter,
            bestCentipawns: beforeScore,
            tag: tag,
            source: "stockfish"
        )
    }
}

enum ChessVaultGrader {
    static func grade(record: ChessVaultRecord, before: ChessPosition, after: ChessPosition, move: ChessMove, elo: Int) -> ChessMoveGrade {
        let sign = before.turn == .white ? 1 : -1
        let material = ChessHeuristic.material(after) * 10
        let mobility = (ChessHeuristic.mobility(after, for: before.turn) - ChessHeuristic.mobility(before, for: before.turn)) * 6 * sign
        let evaluation = material + mobility
        let loss = max(0, (record.bestEval - evaluation) * sign)
        let tolerance = ChessVault.tolerance(for: elo)

        let moving = before.piece(at: move.from)
        let captured = before.piece(at: move.to)
        let movingValue = moving.map { value($0.kind) } ?? 0
        var capturedValue = captured.map { value($0.kind) } ?? 0
        if move.isEnPassant { capturedValue += 100 }
        let sacrifice = !move.isCastle && movingValue - capturedValue >= 180

        var title = "Great"
        var color: Color = .green
        if sacrifice && loss <= max(20, tolerance / 3) {
            title = "Brilliant"
            color = .purple
        } else if loss <= 10 {
            title = "Best"
            color = RahhStyle.mint
        } else if loss <= tolerance {
            title = "Great"
            color = .green
        } else if loss <= tolerance * 2 {
            title = "Inaccuracy"
            color = .yellow
        } else if loss <= tolerance * 4 {
            title = "Mistake"
            color = .orange
        } else {
            title = "Blunder"
            color = .red
        }

        let tag: String
        if move.promotion != nil {
            tag = "Promotion"
        } else if sacrifice {
            tag = "Sacrifice"
        } else if !move.isCastle && (captured != nil || move.isEnPassant) {
            tag = "Capture"
        } else if record.ply < 24 {
            tag = "Book"
        } else if after.pieces.count <= 12 {
            tag = "Endgame"
        } else {
            tag = "Quiet"
        }

        return ChessMoveGrade(
            title: title,
            color: color,
            loss: loss,
            evalCentipawns: sign == 1 ? evaluation : -evaluation,
            bestCentipawns: sign == 1 ? record.bestEval : -record.bestEval,
            tag: tag,
            source: "vault"
        )
    }

    private static func value(_ kind: ChessKind) -> Int {
        switch kind {
        case .pawn: return 100
        case .knight: return 320
        case .bishop: return 330
        case .rook: return 500
        case .queen: return 900
        case .king: return 0
        }
    }
}

struct WorkshopLiveAnalysisView: View {
    @StateObject private var store = ChessSaveStore()
    @AppStorage("workshopAnalysisELO") private var analysisELO = 0
    @AppStorage("workshopLiveBotEnabled") private var botEnabled = true
    @AppStorage("workshopLiveBot") private var botID = "maia-1200"
    @AppStorage("workshopLiveSide") private var userColorRaw = ChessColor.white.rawValue
    @State private var position = ChessPosition.start()
    @State private var positions: [ChessPosition] = [ChessPosition.start()]
    @State private var fen = ChessPosition.start().fen
    @State private var startingFEN = ChessPosition.start().fen
    @State private var result: ChessVaultRecord?
    @State private var grade: ChessMoveGrade?
    @State private var lastMove = ""
    @State private var status = "Tap a legal move on the board to grade it."
    @State private var history: [String] = []
    @State private var botThinking = false
    @State private var botMoveToken = 0
    @State private var analysisToken = 0
    @State private var engineBest = ""
    @State private var maiaBest = ""
    @State private var botMove = ""
    @State private var botSay = ""
    @State private var matchResult = ""
    @State private var resultTag = "*"
    @State private var matchRecorded = false
    @State private var recordedEventID: String?
    @State private var reviews: [ChessMoveReview] = []
    @State private var lesson: WorkshopChessLesson?
    @State private var lessonID: String?
    @State private var events: [WorkshopRatingEvent] = WorkshopStore.load("workshopRatingEvents", [WorkshopRatingEvent]())

    private var elo: Int { analysisELO > 0 ? analysisELO : store.state.elo }
    private var bot: PlayableChessBot { ChessBotRoster.bot(botID) }
    private var userColor: ChessColor { ChessColor(rawValue: userColorRaw) ?? .white }
    private var isTerminal: Bool { position.status == "Checkmate" || position.status == "Stalemate" }
    private var matchEnded: Bool { isTerminal || matchRecorded }
    private var isBotTurn: Bool { botEnabled && !matchEnded && position.turn != userColor }

    private var pgnText: String {
        var parts: [String] = []
        for (offset, san) in history.enumerated() {
            if offset % 2 == 0 {
                parts.append("\(offset / 2 + 1). \(san)")
            } else {
                parts.append(san)
            }
        }
        return parts.joined(separator: " ")
    }

    private var fullPGN: String {
        guard !history.isEmpty else { return "" }
        let white = userColor == .white ? "You" : bot.name
        let black = userColor == .black ? "You" : bot.name
        var header = [
            "[Event \"Live bot match\"]",
            "[White \"\(white)\"]",
            "[Black \"\(black)\"]",
            "[WhiteElo \"\(userColor == .white ? store.state.elo : bot.elo)\"]",
            "[BlackElo \"\(userColor == .black ? store.state.elo : bot.elo)\"]"
        ]
        if startingFEN != ChessPosition.start().fen {
            header.append("[SetUp \"1\"]")
            header.append("[FEN \"\(startingFEN)\"]")
        }
        header.append("[Result \"\(resultTag)\"]")
        let headerText = header.joined(separator: "\n")
        return "\(headerText)\n\n\(pgnText) \(resultTag)".trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "ANALYSIS / LIVE",
                    title: "Move grades",
                    detail: "Play a rated bot or free-move a line. Stockfish grades every user move; bundled Maia-2 adds a human pick."
                )

                HStack(spacing: 8) {
                    WorkshopStatBadge(value: ChessVault.formatter.string(fromByteCount: ChessVault.totalBytes()), label: "vault")
                    WorkshopStatBadge(value: "\(ChessVault.recordCount())", label: "positions")
                    WorkshopStatBadge(value: "\(elo)", label: analysisELO > 0 ? "pgn elo" : "your elo")
                    WorkshopStatBadge(value: botEnabled ? "\(bot.elo)" : "free", label: "bot")
                }

                VStack(alignment: .leading, spacing: 9) {
                    Toggle("Play a bot", isOn: $botEnabled)
                        .font(.caption.weight(.semibold))
                        .onChange(of: botEnabled) { enabled in
                            if enabled {
                                startGame()
                            } else {
                                cancelBotMove()
                                matchRecorded = false
                                recordedEventID = nil
                                reviews.removeAll()
                                lesson = nil
                                lessonID = nil
                                matchResult = ""
                                resultTag = "*"
                                status = "Bot match off. Tap a move to grade it."
                            }
                        }

                    if botEnabled {
                        Picker("Bot", selection: $botID) {
                            ForEach(ChessBotRoster.all) { option in
                                Text("\(option.name) · \(option.elo)").tag(option.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .font(.caption)
                        .onChange(of: botID) { _ in startGame() }

                        Picker("You play", selection: $userColorRaw) {
                            Text("White").tag(ChessColor.white.rawValue)
                            Text("Black").tag(ChessColor.black.rawValue)
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: userColorRaw) { _ in startGame() }

                        HStack {
                            Label("\(bot.name) · \(bot.elo)", systemImage: bot.icon)
                                .font(.caption.weight(.semibold))
                            Spacer()
                            Text(bot.style.title)
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.secondary)
                        }
                        Text(bot.note)
                            .font(.caption2)
                            .foregroundColor(.secondary)

                        HStack(spacing: 8) {
                            Button("New game") { startGame() }
                            Button("Undo") { undoTurn() }
                            Button("Resign") { resign() }
                        }
                        .font(.caption)

                        HStack(spacing: 8) {
                            Button("Copy PGN") { copyPGN() }
                            Button("Save PGN") { saveMatchPGN() }
                        }
                        .font(.caption)

                        if !botSay.isEmpty || !botMove.isEmpty {
                            VStack(alignment: .leading, spacing: 5) {
                                Label("\(bot.name) says", systemImage: "bubble.fill")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(RahhStyle.accent)
                                if !botSay.isEmpty {
                                    Text("“\(botSay)”")
                                        .font(.caption)
                                        .foregroundColor(.primary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                if !botMove.isEmpty {
                                    Text(botMove)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemBackground)))
                        }
                        if !matchResult.isEmpty {
                            Text(matchResult)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(RahhStyle.mint)
                        }
                    }
                }

                Group {
                    if let lesson {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                Image(systemName: "book.fill")
                                    .font(.title2)
                                    .foregroundColor(.purple)
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Maia lesson")
                                        .font(.headline)
                                    Text("\(lesson.result) vs \(lesson.opponent)")
                                        .font(.caption2.weight(.bold))
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                HStack(spacing: 4) {
                                    Image(systemName: lesson.bestIcon)
                                    Text(lesson.bestGrade)
                                        .font(.caption2.weight(.bold))
                                }
                                .foregroundColor(.purple)
                            }

                            Text(lesson.verdict)
                                .font(.caption)
                                .foregroundColor(.primary)
                                .fixedSize(horizontal: false, vertical: true)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(lesson.focusTitle.uppercased())
                                    .font(.caption2.weight(.bold))
                                    .kerning(1.1)
                                    .foregroundColor(RahhStyle.accent)
                                Text(lesson.focusDetail)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("LOCAL STOCKFISH CHECK")
                                    .font(.caption2.weight(.bold))
                                    .kerning(1.1)
                                    .foregroundColor(RahhStyle.accent)
                                Text(lesson.stockfishStyle)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("YOUR DRILL")
                                    .font(.caption2.weight(.bold))
                                    .kerning(1.1)
                                    .foregroundColor(RahhStyle.accent)
                                Text(lesson.drill)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            ForEach(lesson.reviews) { review in
                                HStack(spacing: 6) {
                                    Image(systemName: review.icon)
                                    Text("\(review.san) · \(review.title) · \(review.tag)")
                                        .lineLimit(2)
                                    Spacer()
                                    if !review.bestMove.isEmpty {
                                        Text("best \(review.bestMove)")
                                            .font(.caption2.monospaced())
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .font(.caption2)
                                .padding(8)
                                .background(RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemBackground)))
                            }

                            NavigationLink {
                                WorkshopChessLessonListView()
                            } label: {
                                Label("Open all bot lessons", systemImage: "books.vertical")
                                    .font(.caption.weight(.semibold))
                            }
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                    }
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.tertiarySystemBackground)))

                VStack(alignment: .leading, spacing: 8) {
                    Text("BOARD")
                        .font(.caption2.weight(.bold))
                        .kerning(1.2)
                        .foregroundColor(RahhStyle.accent)
                    ChessBoardView(
                        position: position,
                        interactiveColor: botEnabled ? userColor : nil,
                        isEnabled: !botThinking && !isBotTurn && !matchEnded,
                        onMove: { move, san in
                            analyze(move: move, san: san)
                        }
                    )
                    .frame(maxWidth: 420)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    if botThinking {
                        Text("\(bot.name) is thinking…")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    if !pgnText.isEmpty {
                        Text(pgnText)
                            .font(.caption2.monospaced())
                            .foregroundColor(.secondary)
                            .lineLimit(3)
                    }

                    if !reviews.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("MOVE GRADES")
                                .font(.caption2.weight(.bold))
                                .kerning(1.1)
                                .foregroundColor(RahhStyle.accent)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 6) {
                                    ForEach(reviews) { review in
                                        HStack(spacing: 4) {
                                            Image(systemName: review.icon)
                                            Text("\(review.san) · \(review.title)")
                                                .lineLimit(1)
                                        }
                                        .font(.caption2.weight(.semibold))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 5)
                                        .background(RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemBackground)))
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))

                if let grade {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: grade.icon)
                                .font(.title2)
                                .foregroundColor(grade.color)
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(grade.title)
                                    .font(.headline)
                                    .foregroundColor(grade.color)
                                Text(grade.tag)
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text(grade.source)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }

                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(.tertiarySystemBackground))
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(grade.color)
                                    .frame(width: max(8, proxy.size.width * max(0.04, 1 - Double(grade.loss) / 500)))
                            }
                        }
                        .frame(height: 8)

                        WorkshopDetailRow(label: "Your move", value: lastMove.isEmpty ? (history.last ?? "—") : lastMove, mono: true)
                        if !engineBest.isEmpty {
                            WorkshopDetailRow(label: "Stockfish best", value: engineBest, mono: true)
                        }
                        if !maiaBest.isEmpty {
                            WorkshopDetailRow(label: "Maia human pick", value: maiaBest, mono: true)
                        }
                        if let result {
                            WorkshopDetailRow(label: "Vault best", value: result.bestMove, mono: true)
                        }
                        WorkshopDetailRow(label: "Evaluation", value: grade.evalText, mono: true)
                        WorkshopDetailRow(label: "Best line", value: grade.bestEvalText, mono: true)
                        WorkshopDetailRow(label: "Loss", value: "\(grade.loss) cp", mono: true)
                        if let result {
                            WorkshopDetailRow(label: "ELO band", value: "\(result.eloBand)", mono: true)
                            WorkshopDetailRow(label: "Depth", value: "\(result.depth) · ply \(result.ply)", mono: true)
                        }

                        Text("Every user move is regraded by local Stockfish, with the offline vault as a fallback. Bundled Maia-2 shows the move a human at this ELO would likely choose. Brilliant, Best, Great, Book, Inaccuracy, Mistake, and Blunder stay visible even without an exact vault hit.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                }

                VStack(alignment: .leading, spacing: 9) {
                    Text("FEN INPUT")
                        .font(.caption2.weight(.bold))
                        .kerning(1.2)
                        .foregroundColor(RahhStyle.accent)
                    WorkshopMultilineField(title: "FEN", text: $fen, monospaced: true, lines: 2)
                    HStack(spacing: 8) {
                        Button("Load FEN") { loadFEN() }
                        Button("Sample") { loadSample() }
                        Button("Reset") { startGame() }
                        if analysisELO > 0 {
                            Button("Clear PGN ELO") { analysisELO = 0 }
                        }
                    }
                    .font(.caption)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))

                Text(status)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
        }
        .navigationTitle("Live analysis")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if botEnabled && history.isEmpty && userColor == .black { scheduleBotMove() }
        }
    }

    private func recordReview(san: String, grade: ChessMoveGrade, bestMove: String, ply: Int) {
        reviews.append(ChessMoveReview(
            id: UUID().uuidString,
            ply: ply + 1,
            san: san,
            title: grade.title,
            icon: grade.icon,
            tag: grade.tag,
            loss: grade.loss,
            bestMove: bestMove,
            source: grade.source
        ))
    }

    private func analyze(move: ChessMove, san: String) {
        guard !matchEnded else {
            status = matchRecorded ? matchResult : position.status
            return
        }
        guard !botThinking, !isBotTurn else { return }

        let beforePosition = position
        let before = position.fen
        let ply = history.count
        var next = beforePosition
        next.apply(move)
        position = next
        positions.append(next)
        fen = next.fen
        history.append(san)
        lastMove = san

        guard let found = ChessVault.analyze(fen: before, elo: elo) else {
            let tag = ChessHeuristic.tag(before: beforePosition, after: next, mover: beforePosition.turn)
            let graded = ChessMoveGrade.heuristic(
                tag: tag,
                before: beforePosition,
                after: next,
                move: move,
                elo: elo,
                ply: ply
            )
            result = nil
            grade = graded
            recordReview(san: san, grade: graded, bestMove: "", ply: ply)
            status = "\(san): \(graded.title) from local heuristic. Stockfish is checking the line."
            scheduleEngineGrade(before: beforePosition, after: next, move: move, san: san, ply: ply)
            afterUserMove()
            return
        }
        result = found
        let graded = ChessVaultGrader.grade(record: found, before: beforePosition, after: next, move: move, elo: elo)
        grade = graded
        recordReview(san: san, grade: graded, bestMove: found.bestMove, ply: ply)
        status = "\(san): \(graded.title). Vault best was \(found.bestMove); Stockfish is checking."
        scheduleEngineGrade(before: beforePosition, after: next, move: move, san: san, ply: ply)
        afterUserMove()
    }

    private func scheduleEngineGrade(
        before: ChessPosition,
        after: ChessPosition,
        move: ChessMove,
        san: String,
        ply: Int
    ) {
        let token = analysisToken + 1
        analysisToken = token
        let beforeFEN = before.fen
        let afterFEN = after.fen
        let playerElo = self.elo
        let opponentElo = self.bot.elo

        DispatchQueue.global(qos: .userInitiated).async {
            let beforeEval = LocalStockfish.analyze(fen: beforeFEN, elo: 0, depth: 5)
            let afterEval = LocalStockfish.analyze(fen: afterFEN, elo: 0, depth: 5)
            guard token == self.analysisToken,
                  let beforeEval,
                  let afterEval else { return }
            let maiaPick = LocalMaia.bestMove(for: before, selfElo: playerElo, opponentElo: opponentElo)

            let graded = ChessMoveGrade.engine(
                beforeScore: beforeEval.score,
                afterScore: afterEval.score,
                before: before,
                after: after,
                move: move,
                elo: playerElo,
                ply: ply
            )

            DispatchQueue.main.async {
                guard token == self.analysisToken else { return }
                self.engineBest = beforeEval.bestMove
                self.maiaBest = maiaPick?.uci ?? ""
                self.grade = graded
                let reviewID = self.reviews.first(where: { $0.ply == ply + 1 })?.id ?? UUID().uuidString
                let review = ChessMoveReview(
                    id: reviewID,
                    ply: ply + 1,
                    san: san,
                    title: graded.title,
                    icon: graded.icon,
                    tag: graded.tag,
                    loss: graded.loss,
                    bestMove: beforeEval.bestMove,
                    source: graded.source
                )
                if let index = self.reviews.firstIndex(where: { $0.ply == ply + 1 }) {
                    self.reviews[index] = review
                } else {
                    self.reviews.append(review)
                }
                let human = maiaPick?.uci ?? "none"
                self.status = "\(san): \(graded.title) from local Stockfish. Best was \(beforeEval.bestMove); Maia human pick was \(human)."
                self.refreshLessonWithEngineGrades()
            }
        }
    }

    private func afterUserMove() {
        recordMatchResultIfNeeded()
        if !matchEnded { scheduleBotMove() }
    }

    private func scheduleBotMove() {
        guard botEnabled, !matchEnded, position.turn != userColor, !botThinking else { return }
        let token = botMoveToken + 1
        botMoveToken = token
        botThinking = true
        let snapshot = position
        let selectedBot = bot
        if selectedBot.style == .human,
           let request = LocalMaia.onlineRequest(
               fen: snapshot.fen,
               selfElo: selectedBot.elo,
               opponentElo: elo
           ) {
            URLSession.shared.dataTask(with: request) { data, _, error in
                let uci = error == nil ? LocalMaia.parseOnlineMove(from: data) : nil
                DispatchQueue.main.async {
                    guard token == self.botMoveToken else { return }
                    self.botThinking = false
                    self.playBotMove(
                        from: snapshot,
                        bot: selectedBot,
                        onlineUCI: uci,
                        onlineError: error?.localizedDescription
                    )
                }
            }.resume()
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            guard token == self.botMoveToken else { return }
            self.botThinking = false
            self.playBotMove(from: snapshot, bot: selectedBot)
        }
    }

    private func playBotMove(
        from snapshot: ChessPosition,
        bot selectedBot: PlayableChessBot,
        onlineUCI: String? = nil,
        onlineError: String? = nil
    ) {
        guard botEnabled else { return }
        let choice: ChessBotEngine.Choice?
        if let onlineUCI, let move = LocalStockfish.move(fromUCI: onlineUCI, in: snapshot) {
            choice = ChessBotEngine.choice(
                for: move,
                source: "maia2 online",
                score: 1000,
                bot: selectedBot,
                position: snapshot
            )
        } else {
            choice = ChessBotEngine.move(for: snapshot, bot: selectedBot)
        }
        guard let choice else {
            status = "\(selectedBot.name) has no legal move."
            return
        }
        var next = snapshot
        next.apply(choice.move)
        position = next
        positions.append(next)
        fen = next.fen
        history.append(choice.san)
        botMove = "\(selectedBot.name): \(choice.san) · \(choice.source)"
        botSay = choice.say
        let fallbackNote = choice.source == "maia2 online" ? "" : (onlineError.map { "Online Maia unavailable (\($0)); used offline. " } ?? (onlineUCI == nil && LocalMaia.hasOnlineEndpoint ? "Online Maia returned no move; used offline. " : ""))
        status = "\(fallbackNote)\(selectedBot.name) played \(choice.san) (\(choice.source)). \(next.status)"
        recordMatchResultIfNeeded()
        if !matchEnded && position.turn != userColor { scheduleBotMove() }
    }

    private func cancelBotMove() {
        botMoveToken += 1
        analysisToken += 1
        engineBest = ""
        maiaBest = ""
        botThinking = false
    }

    private func startGame() {
        cancelBotMove()
        position = ChessPosition.start()
        positions = [position]
        fen = position.fen
        startingFEN = position.fen
        history.removeAll()
        lastMove = ""
        result = nil
        grade = nil
        botMove = ""
        botSay = ""
        matchResult = ""
        resultTag = "*"
        matchRecorded = false
        recordedEventID = nil
        reviews.removeAll()
        lesson = nil
        lessonID = nil
        status = botEnabled
            ? "New game vs \(bot.name) (\(bot.elo)). You play \(userColor.title)."
            : "Board reset. Tap a move to grade it."
        if botEnabled && userColor == .black { scheduleBotMove() }
    }

    private func undoTurn() {
        cancelBotMove()
        let removeCount = botEnabled && history.count >= 2 ? 2 : 1
        guard history.count >= removeCount else {
            status = "No moves to undo."
            return
        }
        removeLessonIfNeeded()
        revertRecordedResultIfNeeded()
        history.removeLast(removeCount)
        positions.removeLast(min(removeCount, max(0, positions.count - 1)))
        reviews.removeLast(min(removeCount, reviews.count))
        position = positions.last ?? ChessPosition.start()
        fen = position.fen
        lastMove = history.last ?? ""
        result = nil
        grade = nil
        botMove = ""
        botSay = ""
        matchResult = ""
        resultTag = "*"
        matchRecorded = false
        recordedEventID = nil
        lesson = nil
        lessonID = nil
        status = "Removed \(removeCount) move\(removeCount == 1 ? "" : "s"). \(position.status)"
        if botEnabled && userColor == .black && position.turn != userColor { scheduleBotMove() }
    }

    private func revertRecordedResultIfNeeded() {
        guard matchRecorded, let eventID = recordedEventID else { return }
        guard let event = events.first(where: { $0.id == eventID }) else { return }
        store.state.elo = event.before
        store.save()
        events.removeAll { $0.id == eventID }
        WorkshopStore.save(events, "workshopRatingEvents")
    }

    private func resign() {
        guard botEnabled else {
            status = "Turn on Play a bot to resign a match."
            return
        }
        guard !matchRecorded else {
            status = matchResult.isEmpty ? "That match already ended." : matchResult
            return
        }
        recordResult(0, label: "Resigned", tag: userColor == .white ? "0-1" : "1-0")
    }

    private func recordMatchResultIfNeeded() {
        guard botEnabled, !matchRecorded, isTerminal else { return }
        if position.status == "Checkmate" {
            let userWon = position.turn != userColor
            recordResult(userWon ? 1 : 0, label: userWon ? "Win" : "Loss", tag: userWon ? "1-0" : "0-1")
        } else {
            recordResult(0.5, label: "Draw", tag: "1/2-1/2")
        }
    }

    private func recordResult(_ score: Double, label: String, tag: String) {
        guard !matchRecorded else { return }
        matchRecorded = true
        resultTag = tag
        let before = store.state.elo
        let after = ChessVaultRating.next(player: before, opponent: bot.elo, score: score)
        store.state.elo = after
        store.save()

        let event = WorkshopRatingEvent(
            id: UUID().uuidString,
            date: Date(),
            before: before,
            after: after,
            opponent: bot.elo,
            score: score,
            result: "\(label) vs \(bot.name)"
        )
        events.insert(event, at: 0)
        recordedEventID = event.id
        events = Array(events.prefix(20))
        WorkshopStore.save(events, "workshopRatingEvents")

        matchResult = "\(label) vs \(bot.name) (\(bot.elo)): \(before) → \(after)"
        makeLesson(label: label)
        status = "\(matchResult) · Maia made a lesson: \(lesson?.focusTitle ?? "Review your moves")."
    }

    private func makeLesson(label: String) {
        let built = ChessLessonBuilder.build(result: label, botName: bot.name, reviews: reviews, maiaPick: maiaBest)
        lesson = built
        lessonID = built.id
        botSay = built.verdict

        var lessons = WorkshopStore.load("workshopChessLessons", [WorkshopChessLesson]())
        lessons.insert(built, at: 0)
        WorkshopStore.save(Array(lessons.prefix(20)), "workshopChessLessons")
    }

    private func refreshLessonWithEngineGrades() {
        guard matchRecorded, let lesson, let lessonID else { return }
        let built = ChessLessonBuilder.build(result: lesson.result, botName: bot.name, reviews: reviews, maiaPick: maiaBest)
        let replacement = WorkshopChessLesson(
            id: lessonID,
            date: lesson.date,
            opponent: lesson.opponent,
            result: lesson.result,
            verdict: built.verdict,
            bestGrade: built.bestGrade,
            bestIcon: built.bestIcon,
            focusTitle: built.focusTitle,
            focusDetail: built.focusDetail,
            stockfishStyle: built.stockfishStyle,
            drill: built.drill,
            reviews: built.reviews
        )
        self.lesson = replacement
        botSay = replacement.verdict

        var lessons = WorkshopStore.load("workshopChessLessons", [WorkshopChessLesson]())
        if let index = lessons.firstIndex(where: { $0.id == lessonID }) {
            lessons[index] = replacement
        } else {
            lessons.insert(replacement, at: 0)
        }
        WorkshopStore.save(Array(lessons.prefix(20)), "workshopChessLessons")
    }

    private func removeLessonIfNeeded() {
        guard let lessonID else { return }
        var lessons = WorkshopStore.load("workshopChessLessons", [WorkshopChessLesson]())
        lessons.removeAll { $0.id == lessonID }
        WorkshopStore.save(lessons, "workshopChessLessons")
        lesson = nil
        self.lessonID = nil
    }

    private func copyPGN() {
        guard !fullPGN.isEmpty else {
            status = "No moves to copy yet."
            return
        }
        UIPasteboard.general.string = fullPGN
        status = "Bot game PGN copied."
    }

    private func saveMatchPGN() {
        let pgn = fullPGN
        guard !pgn.isEmpty else {
            status = "No moves to save yet."
            return
        }
        var games = WorkshopStore.load("workshopGames", [WorkshopGame]())
        guard !games.contains(where: { $0.pgn == pgn }) else {
            status = "That game is already in your journal."
            return
        }
        games.insert(WorkshopGame(
            id: UUID().uuidString,
            date: Date(),
            opponent: bot.name,
            event: "Live bot · \(bot.style.title)",
            result: resultTag,
            pgn: pgn,
            note: matchResult.isEmpty ? "Bot \(bot.name) (\(bot.elo))." : matchResult
        ), at: 0)
        WorkshopStore.save(games, "workshopGames")
        status = "Bot game saved to your journal."
    }

    private func loadFEN() {
        cancelBotMove()
        guard let parsed = ChessPosition.fromFEN(fen.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            status = "That FEN did not parse."
            return
        }
        position = parsed
        positions = [parsed]
        fen = parsed.fen
        startingFEN = parsed.fen
        history.removeAll()
        lastMove = ""
        grade = nil
        reviews.removeAll()
        lesson = nil
        lessonID = nil
        result = ChessVault.analyze(fen: parsed.fen, elo: elo)
        matchResult = ""
        resultTag = "*"
        matchRecorded = false
        recordedEventID = nil
        botMove = ""
        botSay = ""
        status = result == nil ? "No exact vault line for this FEN. Play a move for a heuristic grade." : "Vault line loaded for \(ChessVault.band(for: elo)) ELO. Play a move to grade it."
        if botEnabled && position.turn != userColor { scheduleBotMove() }
    }

    private func loadSample() {
        cancelBotMove()
        guard let sample = ChessVault.sample(for: elo) else {
            status = "No vault samples found."
            return
        }
        fen = sample.fen
        position = ChessPosition.fromFEN(sample.fen) ?? ChessPosition.start()
        positions = [position]
        startingFEN = position.fen
        result = sample
        grade = nil
        history.removeAll()
        lastMove = ""
        reviews.removeAll()
        lesson = nil
        lessonID = nil
        botMove = ""
        botSay = ""
        matchResult = ""
        resultTag = "*"
        matchRecorded = false
        recordedEventID = nil
        status = "Loaded a \(sample.eloBand) ELO position. Play a move to grade it against the vault."
        if botEnabled && position.turn != userColor { scheduleBotMove() }
    }
}

struct WorkshopChessLessonListView: View {
    @State private var lessons: [WorkshopChessLesson] = WorkshopStore.load("workshopChessLessons", [WorkshopChessLesson]())

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "MAIA / LESSONS",
                    title: "Bot lessons",
                    detail: "Post-game notes from Live Analysis. The check uses the local Stockfish engine grade for each move."
                )

                if lessons.isEmpty {
                    Text("Play and finish a bot game in Live Analysis. Maia will save a lesson here with your highest grade and one drill.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                } else {
                    ForEach(lessons) { lesson in
                        VStack(alignment: .leading, spacing: 9) {
                            HStack(spacing: 8) {
                                Image(systemName: lesson.bestIcon)
                                    .font(.title3)
                                    .foregroundColor(.purple)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(lesson.result) vs \(lesson.opponent)")
                                        .font(.headline)
                                    Text(lesson.date, style: .date)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text(lesson.bestGrade)
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(.purple)
                            }

                            Text(lesson.verdict)
                                .font(.caption)
                                .fixedSize(horizontal: false, vertical: true)

                            WorkshopDetailRow(label: "Focus", value: lesson.focusTitle)
                            Text(lesson.focusDetail)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)

                            Text(lesson.stockfishStyle)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)

                            Text(lesson.drill)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)

                            ForEach(lesson.reviews) { review in
                                HStack(spacing: 6) {
                                    Image(systemName: review.icon)
                                    Text("\(review.san) · \(review.title)")
                                    Spacer()
                                    if !review.bestMove.isEmpty {
                                        Text("best \(review.bestMove)")
                                            .font(.caption2.monospaced())
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .font(.caption2)
                            }
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                    }

                    Button("Clear all lessons") {
                        lessons.removeAll()
                        WorkshopStore.save(lessons, "workshopChessLessons")
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                }
            }
            .padding(16)
        }
        .navigationTitle("Bot lessons")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            lessons = WorkshopStore.load("workshopChessLessons", [WorkshopChessLesson]())
        }
    }
}

struct WorkshopRatingLabView: View {
    @StateObject private var store = ChessSaveStore()
    @State private var opponent = "1600"
    @State private var selectedResult = 0
    @State private var message = "Your rating uses the same ELO number as the Chess tab."
    @State private var events: [WorkshopRatingEvent] = WorkshopStore.load("workshopRatingEvents", [WorkshopRatingEvent]())

    private var elo: Int { store.state.elo }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "RATING / ELO",
                    title: "Rating lab",
                    detail: "Game results move your ELO with a K factor that tightens as you climb."
                )

                HStack(spacing: 8) {
                    WorkshopStatBadge(value: "\(elo)", label: "rating")
                    WorkshopStatBadge(value: "\(ChessVault.band(for: elo))", label: "vault band")
                    WorkshopStatBadge(value: "±\(ChessVault.tolerance(for: elo))", label: "grade window")
                }

                VStack(alignment: .leading, spacing: 9) {
                    Text("RESULT")
                        .font(.caption2.weight(.bold))
                        .kerning(1.2)
                        .foregroundColor(RahhStyle.accent)
                    TextField("Opponent ELO", text: $opponent)
                        .keyboardType(.numberPad)
                        .font(.caption.monospaced())
                    Picker("Result", selection: $selectedResult) {
                        Text("Win").tag(0)
                        Text("Draw").tag(1)
                        Text("Loss").tag(2)
                    }
                    .pickerStyle(.segmented)
                    Button("Update rating") { submit() }
                        .buttonStyle(.borderedProminent)
                    Text(message)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))

                VStack(alignment: .leading, spacing: 8) {
                    Text("RECENT")
                        .font(.caption2.weight(.bold))
                        .kerning(1.2)
                        .foregroundColor(RahhStyle.accent)
                    if events.isEmpty {
                        WorkshopEmptyCard(text: "No rated games yet. Add a result above.")
                    } else {
                        ForEach(Array(events.prefix(8))) { event in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(event.before) → \(event.after)")
                                        .font(.caption.weight(.semibold))
                                    Text("\(event.result) vs \(event.opponent) · \(WorkshopFormat.date.string(from: event.date))")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text(String(format: "%.1f", event.score))
                                    .font(.caption2.monospacedDigit())
                                    .foregroundColor(.secondary)
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 9).fill(Color(.tertiarySystemBackground)))
                        }
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle("Rating lab")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func submit() {
        let opponentElo = max(600, min(2600, Int(opponent) ?? 1200))
        let score: Double = selectedResult == 0 ? 1 : selectedResult == 1 ? 0.5 : 0
        let label = selectedResult == 0 ? "Win" : selectedResult == 1 ? "Draw" : "Loss"
        let before = elo
        let after = ChessVaultRating.next(player: before, opponent: opponentElo, score: score)

        store.state.elo = after
        store.save()

        let event = WorkshopRatingEvent(
            id: UUID().uuidString,
            date: Date(),
            before: before,
            after: after,
            opponent: opponentElo,
            score: score,
            result: label
        )
        events.insert(event, at: 0)
        events = Array(events.prefix(20))
        WorkshopStore.save(events, "workshopRatingEvents")

        let delta = after - before
        message = String(format: "%@ vs %d: %d → %d (%+d)", label, opponentElo, before, after, delta)
        opponent = String(after)
    }
}

enum ChessGameSource: String, CaseIterable, Identifiable {
    case chesscom
    case lichess

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chesscom: return "Chess.com"
        case .lichess: return "Lichess"
        }
    }
}

struct ImportedChessGame: Identifiable, Hashable, Sendable {
    let id: String
    let source: String
    let date: Date
    let white: String
    let black: String
    let whiteElo: Int?
    let blackElo: Int?
    let result: String
    let opening: String
    let pgn: String
    let url: String

    func elo(for username: String) -> Int? {
        let name = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !name.isEmpty else { return nil }
        if white.lowercased() == name { return whiteElo }
        if black.lowercased() == name { return blackElo }
        return nil
    }

    func opponent(for username: String) -> String {
        let name = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if white.lowercased() == name { return black }
        if black.lowercased() == name { return white }
        return black
    }
}

private struct PGNMetadata: Sendable {
    let whiteElo: Int?
    let blackElo: Int?
    let whiteName: String?
    let blackName: String?
    let event: String?
    let result: String?

    static func parse(_ pgn: String) -> PGNMetadata {
        PGNMetadata(
            whiteElo: value(pgn, tag: "WhiteElo").flatMap(Int.init),
            blackElo: value(pgn, tag: "BlackElo").flatMap(Int.init),
            whiteName: value(pgn, tag: "White"),
            blackName: value(pgn, tag: "Black"),
            event: value(pgn, tag: "Event"),
            result: value(pgn, tag: "Result")
        )
    }

    func elo(for username: String) -> Int? {
        let name = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !name.isEmpty else { return nil }
        if let whiteName, whiteName.lowercased() == name { return whiteElo }
        if let blackName, blackName.lowercased() == name { return blackElo }
        return nil
    }

    private static func value(_ pgn: String, tag: String) -> String? {
        let pattern = "\\[" + tag + "\\s+\"([^\"]*)\"\\]"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return nil }
        let ns = pgn as NSString
        let range = NSRange(location: 0, length: ns.length)
        guard let match = regex.firstMatch(in: pgn, options: [], range: range),
              match.numberOfRanges > 1 else { return nil }
        let value = ns.substring(with: match.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}

private struct ChessComArchives: Decodable {
    let archives: [String]
}

private struct ChessComMonth: Decodable {
    let games: [ChessComGame]
}

private struct ChessComGame: Decodable {
    let url: String?
    let pgn: String
    let end_time: Int?
    let result: String?
    let white: ChessComPlayer
    let black: ChessComPlayer
}

private struct ChessComPlayer: Decodable {
    let username: String
    let rating: Int?
    let result: String?
}

private struct LichessGame: Decodable {
    let id: String
    let createdAt: Int64?
    let winner: String?
    let players: LichessPlayers?
    let opening: LichessOpening?
    let pgn: String?
}

private struct LichessPlayers: Decodable {
    let white: LichessPlayer?
    let black: LichessPlayer?
}

private struct LichessPlayer: Decodable {
    let user: LichessUser?
    let rating: Int?
    let result: String?
}

private struct LichessUser: Decodable {
    let username: String?
    let name: String?
    let rating: Int?
}

private struct LichessOpening: Decodable {
    let eco: String?
    let name: String?
}

@MainActor
final class ChessGameImporter: ObservableObject {
    @Published private(set) var games: [ImportedChessGame] = []
    @Published var message = "Enter a name, or paste a PGN below."
    @Published private(set) var isLoading = false

    func fetch(source: ChessGameSource, username: String, token: String) async {
        let name = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            message = "Enter a username first."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let fetched: [ImportedChessGame]
            switch source {
            case .chesscom: fetched = try await fetchChessCom(name)
            case .lichess: fetched = try await fetchLichess(name, token: token)
            }
            games = fetched
            message = fetched.isEmpty ? "No games found for that name." : "Loaded \(fetched.count) games. Pick one to save or use its ELO."
        } catch {
            message = "Import failed: \(error.localizedDescription)"
        }
    }

    private func fetchChessCom(_ username: String) async throws -> [ImportedChessGame] {
        let slug = escaped(username.lowercased())
        let archiveURL = URL(string: "https://api.chess.com/pub/player/\(slug)/games/archives")!
        let (archiveData, _) = try await URLSession.shared.data(for: request(archiveURL))
        let archives = try JSONDecoder().decode(ChessComArchives.self, from: archiveData).archives.suffix(4)

        var result: [ImportedChessGame] = []
        for urlString in archives {
            guard let url = URL(string: urlString) else { continue }
            let (data, _) = try await URLSession.shared.data(for: request(url))
            let month = try JSONDecoder().decode(ChessComMonth.self, from: data)
            for game in month.games {
                let metadata = PGNMetadata.parse(game.pgn)
                result.append(ImportedChessGame(
                    id: game.url ?? "\(game.end_time ?? 0)-\(game.white.username)-\(game.black.username)",
                    source: "Chess.com",
                    date: Date(timeIntervalSince1970: Double(game.end_time ?? 0)),
                    white: game.white.username,
                    black: game.black.username,
                    whiteElo: game.white.rating ?? metadata.whiteElo,
                    blackElo: game.black.rating ?? metadata.blackElo,
                    result: chessComResult(game),
                    opening: metadata.event ?? "",
                    pgn: game.pgn,
                    url: game.url ?? ""
                ))
            }
        }
        return Array(result.prefix(150))
    }

    private func fetchLichess(_ username: String, token: String) async throws -> [ImportedChessGame] {
        let cleanToken = token.trimmingCharacters(in: .whitespacesAndNewlines)
        var components = URLComponents(string: "https://lichess.org/api/games/user/\(escaped(username))")!
        components.queryItems = [
            URLQueryItem(name: "max", value: "100"),
            URLQueryItem(name: "pgnInJson", value: "true"),
            URLQueryItem(name: "tags", value: "true"),
            URLQueryItem(name: "moves", value: "true"),
            URLQueryItem(name: "opening", value: "true")
        ]

        var gameRequest = request(components.url!)
        gameRequest.setValue("application/x-ndjson", forHTTPHeaderField: "Accept")
        if !cleanToken.isEmpty {
            gameRequest.setValue("Bearer \(cleanToken)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: gameRequest)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw ImportError.message("Lichess refused the export. Check the name, or add a games:read token.")
        }

        let text = String(data: data, encoding: .utf8) ?? ""
        let decoder = JSONDecoder()
        var result: [ImportedChessGame] = []
        for line in text.split(whereSeparator: { $0.isNewline }) {
            let trimmed = String(line).trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, let lineData = trimmed.data(using: .utf8),
                  let game = try? decoder.decode(LichessGame.self, from: lineData),
                  let pgn = game.pgn, !pgn.isEmpty else { continue }

            let white = game.players?.white
            let black = game.players?.black
            let metadata = PGNMetadata.parse(pgn)
            result.append(ImportedChessGame(
                id: game.id,
                source: "Lichess",
                date: Date(timeIntervalSince1970: Double(game.createdAt ?? 0) / 1000),
                white: white?.user?.username ?? white?.user?.name ?? metadata.whiteName ?? "White",
                black: black?.user?.username ?? black?.user?.name ?? metadata.blackName ?? "Black",
                whiteElo: white?.rating ?? white?.user?.rating ?? metadata.whiteElo,
                blackElo: black?.rating ?? black?.user?.rating ?? metadata.blackElo,
                result: lichessResult(game.winner, white: white?.result, black: black?.result, metadata: metadata.result),
                opening: game.opening?.name ?? metadata.event ?? "",
                pgn: pgn,
                url: "https://lichess.org/\(game.id)"
            ))
        }
        return result
    }

    enum ImportError: LocalizedError {
        case message(String)

        var errorDescription: String? {
            switch self {
            case .message(let text): return text
            }
        }
    }

    private func request(_ url: URL) -> URLRequest {
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 Version/16.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        return request
    }

    private func escaped(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? value
    }

    private func chessComResult(_ game: ChessComGame) -> String {
        if let result = game.result, result != "*" { return result }
        let white = game.white.result?.lowercased() ?? ""
        let black = game.black.result?.lowercased() ?? ""
        if white == "win" || black == "lose" || black == "checkmated" || black == "resigned" { return "1-0" }
        if black == "win" || white == "lose" || white == "checkmated" || white == "resigned" { return "0-1" }
        if white == "draw" || black == "draw" || white == "agreed" { return "1/2-1/2" }
        return "*"
    }

    private func lichessResult(_ winner: String?, white: String?, black: String?, metadata: String?) -> String {
        if let winner { return winner == "white" ? "1-0" : winner == "black" ? "0-1" : "1/2-1/2" }
        if let metadata, metadata != "*" { return metadata }
        if white == "win" || black == "lose" || black == "outoftime" { return "1-0" }
        if black == "win" || white == "lose" || white == "outoftime" { return "0-1" }
        if white == "draw" || black == "draw" { return "1/2-1/2" }
        return "*"
    }
}

struct ChessGameImportView: View {
    @StateObject private var importer = ChessGameImporter()
    @AppStorage("workshopImportedSource") private var sourceRaw = ChessGameSource.chesscom.rawValue
    @AppStorage("workshopAnalysisELO") private var analysisELO = 0
    @State private var username = ""
    @State private var token = ""
    @State private var pastedPGN = ""
    @State private var selectedPGN = ""

    private var source: ChessGameSource {
        ChessGameSource(rawValue: sourceRaw) ?? .chesscom
    }

    private var pasted: PGNMetadata {
        PGNMetadata.parse(pastedPGN)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WorkshopSectionHeader(
                    kicker: "IMPORT / GAMES",
                    title: "Find a real game",
                    detail: "Search a Chess.com or Lichess name, pick a game, and use its PGN ELO."
                )

                VStack(alignment: .leading, spacing: 9) {
                    Picker("Source", selection: $sourceRaw) {
                        ForEach(ChessGameSource.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    .pickerStyle(.segmented)

                    TextField("Username", text: $username)
                        .textFieldStyle(.roundedBorder)
                        .font(.caption.monospaced())

                    if source == .lichess {
                        WorkshopMultilineField(title: "Lichess token (optional, games:read)", text: $token, lines: 2)
                        Text("A token raises the export limit. Public games can work without one.")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    HStack(spacing: 8) {
                        Button(importer.isLoading ? "Loading…" : "Fetch games") {
                            Task { await importer.fetch(source: source, username: username, token: token) }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(importer.isLoading)

                        if analysisELO > 0 {
                            Button("Clear ELO") { analysisELO = 0 }
                                .font(.caption)
                        }
                    }

                    Text(importer.message)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))

                VStack(alignment: .leading, spacing: 9) {
                    Text("PASTE A PGN")
                        .font(.caption2.weight(.bold))
                        .kerning(1.2)
                        .foregroundColor(RahhStyle.accent)
                    WorkshopMultilineField(title: "PGN with ELO tags", text: $pastedPGN, monospaced: true, lines: 4)
                    HStack(spacing: 12) {
                        Text("W \(eloText(pasted.whiteElo)) \(pasted.whiteName ?? "")")
                        Text("B \(eloText(pasted.blackElo)) \(pasted.blackName ?? "")")
                    }
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)

                    HStack(spacing: 8) {
                        Button("Use white ELO") { use(elo: pasted.whiteElo, label: "white") }
                            .disabled(pasted.whiteElo == nil)
                        Button("Use black ELO") { use(elo: pasted.blackElo, label: "black") }
                            .disabled(pasted.blackElo == nil)
                        Button("Save PGN") { savePasted() }
                            .disabled(pastedPGN.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .font(.caption)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.tertiarySystemBackground)))

                if importer.games.isEmpty {
                    WorkshopEmptyCard(text: "No imported games yet. Fetch a name above.")
                } else {
                    ForEach(importer.games) { game in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(game.white) \(eloText(game.whiteElo)) vs \(game.black) \(eloText(game.blackElo))")
                                        .font(.caption.weight(.semibold))
                                    Text("\(game.source) · \(game.result) · \(WorkshopFormat.date.string(from: game.date))")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    if !game.opening.isEmpty {
                                        Text(game.opening)
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                            .lineLimit(1)
                                    }
                                }
                                Spacer()
                            }

                            HStack(spacing: 8) {
                                Button("View") { selectedPGN = game.pgn }
                                Button("Save") { save(game) }
                                Button("Use ELO") { useELO(game) }
                                Button("Set rating") { setRating(game) }
                                Button("Copy") { UIPasteboard.general.string = game.pgn }
                                if let url = URL(string: game.url), !game.url.isEmpty {
                                    Button("Open") { UIApplication.shared.open(url) }
                                }
                            }
                            .font(.caption)
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.tertiarySystemBackground)))
                    }
                }

                if !selectedPGN.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SELECTED GAME")
                            .font(.caption2.weight(.bold))
                            .kerning(1.2)
                            .foregroundColor(RahhStyle.accent)
                        WorkshopMultilineField(title: "PGN", text: $selectedPGN, monospaced: true, lines: 7)
                        HStack(spacing: 8) {
                            Button("Copy PGN") { UIPasteboard.general.string = selectedPGN }
                            Button("Save selected") { savePGN(selectedPGN, event: "Imported game") }
                        }
                        .font(.caption)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                }
            }
            .padding(16)
        }
        .navigationTitle("Game import")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func eloText(_ value: Int?) -> String {
        guard let value else { return "(?)" }
        return "(\(value))"
    }

    private func use(elo: Int?, label: String) {
        guard let elo else {
            importer.message = "No ELO tag for \(label)."
            return
        }
        analysisELO = elo
        importer.message = "Live analysis now uses \(elo) from the \(label) ELO tag."
    }

    private func save(_ game: ImportedChessGame) {
        let event = game.opening.isEmpty ? game.source : "\(game.source) · \(game.opening)"
        savePGN(game.pgn, event: event, note: "\(game.url)")
    }

    private func savePasted() {
        let trimmed = pastedPGN.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        savePGN(trimmed, event: pasted.event ?? "Paste import")
    }

    private func savePGN(_ pgn: String, event: String, note: String = "") {
        var games = WorkshopStore.load("workshopGames", [WorkshopGame]())
        let trimmed = pgn.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !games.contains(where: { $0.pgn == trimmed }) else {
            importer.message = "That game is already in your journal."
            return
        }
        let entry = WorkshopGame(
            id: UUID().uuidString,
            date: Date(),
            opponent: "",
            event: event,
            result: PGNMetadata.parse(trimmed).result ?? "*",
            pgn: trimmed,
            note: note
        )
        games.insert(entry, at: 0)
        WorkshopStore.save(games, "workshopGames")
        importer.message = "Saved to your game journal."
    }

    private func useELO(_ game: ImportedChessGame) {
        guard let elo = game.elo(for: username) ?? PGNMetadata.parse(game.pgn).elo(for: username) else {
            importer.message = "No ELO tag found for \(username) in that game. Try white or black ELO on a pasted PGN."
            return
        }
        analysisELO = elo
        importer.message = "Live analysis now uses \(elo) from that game."
    }

    private func setRating(_ game: ImportedChessGame) {
        guard let elo = game.elo(for: username) ?? PGNMetadata.parse(game.pgn).elo(for: username) else {
            importer.message = "No ELO tag found for \(username) in that game."
            return
        }
        let store = ChessSaveStore()
        store.state.elo = elo
        store.save()
        analysisELO = elo
        importer.message = "Chess rating and analysis band now use \(elo)."
    }
}
