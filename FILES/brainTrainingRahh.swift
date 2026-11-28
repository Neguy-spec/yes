import SwiftUI

struct BrainSchedule: Codable, Hashable {
    var ease: Double
    var interval: TimeInterval
    var due: Date
    var lapses: Int
    var reps: Int
}

enum BrainStore {
    static func decode(_ raw: String) -> [String: BrainSchedule] {
        guard let data = raw.data(using: .utf8) else { return [:] }
        return (try? JSONDecoder().decode([String: BrainSchedule].self, from: data)) ?? [:]
    }

    static func encode(_ schedule: [String: BrainSchedule]) -> String {
        guard let data = try? JSONEncoder().encode(schedule),
              let raw = String(data: data, encoding: .utf8) else { return "{}" }
        return raw
    }

    static func updated(_ current: BrainSchedule?, grade: Int, now: Date) -> BrainSchedule {
        var state = current ?? BrainSchedule(ease: 2.3, interval: 0, due: now, lapses: 0, reps: 0)
        state.reps += 1
        switch grade {
        case 0:
            state.lapses += 1
            state.ease = max(1.3, state.ease - 0.20)
            state.interval = 60
        case 1:
            state.ease = max(1.3, state.ease - 0.05)
            state.interval = max(300, state.interval * 1.2)
        default:
            state.ease = min(3.0, state.ease + 0.08)
            state.interval = state.interval < 600 ? 600 : state.interval * state.ease
        }
        state.due = now.addingTimeInterval(state.interval)
        return state
    }
}

enum BrainPhase: String {
    case cue
    case reveal
}

enum BrainPool: String, CaseIterable, Identifiable {
    case mixed
    case due
    case weak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .mixed: return "Mixed"
        case .due: return "Due"
        case .weak: return "Weak"
        }
    }

    var subtitle: String {
        switch self {
        case .mixed: return "Interleave everything"
        case .due: return "Cards ready for review"
        case .weak: return "Cards you have missed"
        }
    }
}

struct BrainPrinciple: Identifiable, Hashable {
    let id: String
    let title: String
    let lines: [String]
    let icon: String
    let color: Color
}

enum BrainPrinciples {
    static let all: [BrainPrinciple] = [
        BrainPrinciple(
            id: "retrieval",
            title: "Retrieve before you reveal",
            lines: [
                "Your brain strengthens a memory when it pulls the algorithm out, not when it stares at it.",
                "Look at the cue, predict the first trigger, then say the whole alg before checking."
            ],
            icon: "brain.head.profile",
            color: .purple
        ),
        BrainPrinciple(
            id: "chunking",
            title: "Chunk by shape and trigger",
            lines: [
                "Do not memorize 14 separate letters. Name 2–4 chunks like sexy, sledge, U2 close.",
                "Every chunk should map to one hand plan you can execute without looking."
            ],
            icon: "square.grid.2x2.fill",
            color: .blue
        ),
        BrainPrinciple(
            id: "spacing",
            title: "Space the comeback",
            lines: [
                "A correct answer that felt hard is worth more than three easy repeats.",
                "Clean pushes the card far away, shaky brings it back sooner, miss resets it today."
            ],
            icon: "calendar.badge.clock",
            color: .green
        ),
        BrainPrinciple(
            id: "interleaving",
            title: "Mix neighboring cases",
            lines: [
                "Blocked practice feels good but fools recognition. Mixed practice builds real recall.",
                "Use Mixed after you know the individual cases, then finish with Weak."
            ],
            icon: "shuffle",
            color: .orange
        ),
        BrainPrinciple(
            id: "sleep",
            title: "Sleep is part of the rep",
            lines: [
                "Stop after a clean run and sleep. Recall is consolidated offline.",
                "One short clean session beats twenty minutes of exhausted grinding."
            ],
            icon: "moon.stars.fill",
            color: .indigo
        )
    ]
}

struct BrainTrainingView: View {
    @AppStorage("brainScheduleRaw") private var scheduleRaw: String = "{}"

    @State private var pool: BrainPool = .mixed
    @State private var queue: [MemCard] = []
    @State private var card: MemCard?
    @State private var phase: BrainPhase = .cue
    @State private var thinkStart: Date?
    @State private var thinkElapsed: TimeInterval = 0
    @State private var sessionHits: Int = 0
    @State private var sessionMisses: Int = 0
    @State private var streak: Int = 0

    private let thinkTimer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    private var schedule: [String: BrainSchedule] {
        BrainStore.decode(scheduleRaw)
    }

    private var dueCount: Int {
        let now = Date()
        return schedule.values.filter { $0.due <= now }.count
    }

    private var weakCount: Int {
        schedule.values.filter { $0.lapses > 0 }.count
    }

    private var canReveal: Bool {
        thinkElapsed >= 3.0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerCard
            poolCard
            principlesCard

            if let card {
                sessionCard(card)
            } else {
                idleCard
            }
        }
        .onReceive(thinkTimer) { now in
            if let start = thinkStart {
                thinkElapsed = now.timeIntervalSince(start)
            }
        }
        .onAppear {
            if card == nil {
                startSession()
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundColor(.purple)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Brain Lab")
                        .font(.headline)
                    Text("Cue → predict → retrieve → check → grade")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            HStack(spacing: 12) {
                miniStat("Due", value: "\(dueCount)", color: .blue)
                miniStat("Weak", value: "\(weakCount)", color: .orange)
                miniStat("Hits", value: "\(sessionHits)", color: .green)
                miniStat("Misses", value: "\(sessionMisses)", color: .red)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private func miniStat(_ title: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.bold).monospacedDigit())
                .foregroundColor(color)
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var poolCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Pool", selection: $pool) {
                ForEach(BrainPool.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: pool) { _ in startSession() }

            Text(pool.subtitle)
                .font(.caption)
                .foregroundColor(.secondary)

            Button(action: { startSession() }) {
                Label("New mixed batch", systemImage: "arrow.triangle.2.circlepath")
                    .font(.caption.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(11)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var principlesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("How your brain actually learns", systemImage: "lightbulb.fill")
                .font(.subheadline.weight(.bold))
            ForEach(BrainPrinciples.all) { principle in
                VStack(alignment: .leading, spacing: 5) {
                    Label(principle.title, systemImage: principle.icon)
                        .font(.caption.weight(.bold))
                        .foregroundColor(principle.color)
                    ForEach(principle.lines, id: \.self) { line in
                        Text(line)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(11)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private func sessionCard(_ card: MemCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(card.group)
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.16))
                    .foregroundColor(.accentColor)
                    .cornerRadius(7)
                Spacer()
                Text("Streak \(streak)")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)
            }

            Text(card.title)
                .font(.headline)

            Text(card.cue)
                .font(.subheadline)
                .foregroundColor(.secondary)

            if phase == .cue {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(format: "Think for %.1f seconds", max(0, 3.0 - thinkElapsed)))
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .foregroundColor(.purple)
                    ProgressView(value: min(1.0, thinkElapsed / 3.0))
                        .tint(.purple)
                    Text("Name the shape, say the first trigger, then run the whole algorithm in your head.")
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    Button(action: { phase = .reveal }) {
                        Label("Reveal algorithm", systemImage: "eye.fill")
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 42)
                            .background(canReveal ? Color.purple : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(11)
                    }
                    .disabled(!canReveal)
                }
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text(card.alg)
                        .font(.caption.monospaced().weight(.bold))
                        .foregroundColor(.accentColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(Color(.tertiarySystemBackground))
                        .cornerRadius(10)

                    Text("How did the retrieval feel?")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)

                    HStack(spacing: 8) {
                        gradeButton("Miss", color: .red, grade: 0)
                        gradeButton("Shaky", color: .orange, grade: 1)
                        gradeButton("Clean", color: .green, grade: 2)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(18)
    }

    private func gradeButton(_ title: String, color: Color, grade: Int) -> some View {
        Button(action: { gradeCard(grade) }) {
            Text(title)
                .font(.caption.weight(.bold))
                .frame(maxWidth: .infinity, minHeight: 42)
                .background(color.opacity(0.18))
                .foregroundColor(color)
                .cornerRadius(11)
        }
        .buttonStyle(.plain)
    }

    private var idleCard: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.seal.fill")
                .font(.largeTitle)
                .foregroundColor(.green)
            Text("Brain batch complete")
                .font(.headline)
            Text("\(sessionHits) clean · \(sessionMisses) missed. Run Mixed, then Weak.")
                .font(.caption)
                .foregroundColor(.secondary)
            Button(action: { startSession() }) {
                Text("Run another batch")
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(11)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(18)
    }

    private func startSession() {
        let all = MemCards.all
        let now = Date()
        let state = schedule
        let selectedPool: [MemCard]

        switch pool {
        case .mixed:
            selectedPool = all.shuffled()
        case .due:
            let due = all.filter { card in
                guard let entry = state[card.id] else { return true }
                return entry.due <= now
            }
            selectedPool = due.isEmpty ? all.shuffled() : due.shuffled()
        case .weak:
            let weak = all.filter { (state[$0.id]?.lapses ?? 0) > 0 }
            selectedPool = weak.isEmpty ? all.shuffled() : weak.shuffled()
        }

        queue = Array(selectedPool.prefix(12))
        sessionHits = 0
        sessionMisses = 0
        streak = 0
        advance()
    }

    private func advance() {
        guard !queue.isEmpty else {
            card = nil
            phase = .cue
            thinkStart = nil
            thinkElapsed = 0
            return
        }
        card = queue.removeFirst()
        phase = .cue
        thinkStart = Date()
        thinkElapsed = 0
    }

    private func gradeCard(_ grade: Int) {
        guard let card else { return }
        var next = schedule
        next[card.id] = BrainStore.updated(next[card.id], grade: grade, now: Date())
        scheduleRaw = BrainStore.encode(next)

        if grade == 2 {
            sessionHits += 1
            streak += 1
        } else {
            sessionMisses += 1
            streak = 0
            queue.append(card)
        }
        advance()
    }
}
