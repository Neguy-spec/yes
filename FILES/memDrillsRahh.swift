import SwiftUI

struct DrillzView: View {
    private enum Mode: String {
        case cards
        case brain
    }

    @AppStorage("memKnownIDS") private var knownRaw: String = ""
    @AppStorage("memMissedIDS") private var missedRaw: String = ""
    @State private var mode: Mode = .cards
    @State private var cards: [MemCard] = []
    @State private var index: Int = 0
    @State private var quizMode: Bool = false
    @State private var onlyMissed: Bool = false
    @State private var revealed: Bool = false
    @State private var picked: String?
    @State private var options: [String] = []
    @State private var streak: Int = 0

    private var knownSet: Set<String> {
        LessonProgress.decodeIDs(knownRaw)
    }

    private var missedSet: Set<String> {
        LessonProgress.decodeIDs(missedRaw)
    }

    private var current: MemCard? {
        guard index >= 0, index < cards.count else { return nil }
        return cards[index]
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Picker("Mode", selection: $mode) {
                        Text("Cards").tag(Mode.cards)
                        Text("Brain Lab").tag(Mode.brain)
                    }
                    .pickerStyle(.segmented)

                    if mode == .brain {
                        BrainTrainingView()
                    } else {
                        topBits
                        modeBit
                        if let card = current {
                            cardBit(card)
                            controlsBit(card)
                        } else {
                            doneBit
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Training Lab")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { restart() }
        }
        .navigationViewStyle(.stack)
    }

    private var topBits: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Known \(knownSet.count) / \(MemCards.all.count)")
                    .font(.subheadline.weight(.bold))
                Text("Streak \(streak)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Button(action: { restart() }) {
                Label("Shuffle", systemImage: "shuffle")
                    .font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var modeBit: some View {
        VStack(spacing: 10) {
            Picker("Mode", selection: $quizMode) {
                Text("Study").tag(false)
                Text("Quiz").tag(true)
            }
            .pickerStyle(.segmented)
            .onChange(of: quizMode) { _ in
                revealed = false
                picked = nil
                buildOptions()
            }

            Toggle("Only missed cases", isOn: $onlyMissed)
                .font(.caption.weight(.semibold))
                .onChange(of: onlyMissed) { _ in restart() }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private func cardBit(_ card: MemCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(card.group)
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.16))
                    .foregroundColor(.accentColor)
                    .cornerRadius(8)
                Spacer()
                Text("\(index + 1) / \(cards.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.secondary)
            }

            Text(card.title)
                .font(.headline)

            Text(card.cue)
                .font(.subheadline)
                .foregroundColor(.secondary)

            if quizMode {
                quizBit(card)
            } else {
                studyBit(card)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(18)
    }

    private func studyBit(_ card: MemCard) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: { revealed.toggle() }) {
                HStack {
                    Text(revealed ? card.alg : "Reveal algorithm")
                        .font(revealed ? .caption.monospaced().weight(.bold) : .subheadline.weight(.semibold))
                        .foregroundColor(revealed ? .accentColor : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: revealed ? "eye.slash" : "eye")
                }
                .padding(12)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(12)
            }
            .buttonStyle(.plain)

            if knownSet.contains(card.id) {
                Text("Known")
                    .font(.caption2)
                    .foregroundColor(.green)
            }
            if missedSet.contains(card.id) {
                Text("Missed · review again")
                    .font(.caption2)
                    .foregroundColor(.orange)
            }
        }
    }

    private func quizBit(_ card: MemCard) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Which algorithm fits this case?")
                .font(.caption.weight(.bold))
                .foregroundColor(.secondary)

            ForEach(options, id: \.self) { alg in
                Button(action: { pick(alg) }) {
                    Text(alg)
                        .font(.caption.monospaced())
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(optionColor(alg, card: card))
                        .cornerRadius(10)
                        .foregroundColor(.primary)
                }
                .buttonStyle(.plain)
                .disabled(picked != nil)
            }

            if let picked {
                if picked == card.alg {
                    Text("Got it")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.green)
                } else {
                    Text("Missed · \(card.alg)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.orange)
                }
            }
        }
    }

    private func controlsBit(_ card: MemCard) -> some View {
        HStack(spacing: 10) {
            if !quizMode {
                Button(action: { record(card, knew: false); advance() }) {
                    Text("Review again")
                        .font(.caption.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .background(Color.orange.opacity(0.18))
                        .foregroundColor(.orange)
                        .cornerRadius(12)
                }

                Button(action: { record(card, knew: true); advance() }) {
                    Text("Got it")
                        .font(.caption.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .background(Color.green.opacity(0.18))
                        .foregroundColor(.green)
                        .cornerRadius(12)
                }
            }

            Button(action: { advance() }) {
                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.bold))
                    .frame(width: 42, height: 42)
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(12)
            }
            .disabled(quizMode && picked == nil && !revealed)
        }
    }

    private var doneBit: some View {
        VStack(spacing: 10) {
            Text("Session complete")
                .font(.headline)
            Text("\(knownSet.count) known · \(missedSet.count) in the review pile.")
                .font(.caption)
                .foregroundColor(.secondary)
            Button(action: { restart() }) {
                Text("Run it again")
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(18)
    }

    private func optionColor(_ alg: String, card: MemCard) -> Color {
        guard let picked else { return Color(.tertiarySystemBackground) }
        if alg == card.alg { return Color.green.opacity(0.20) }
        if alg == picked { return Color.red.opacity(0.20) }
        return Color(.tertiarySystemBackground)
    }

    private func pick(_ alg: String) {
        guard let card = current, picked == nil else { return }
        picked = alg
        record(card, knew: alg == card.alg)
    }

    private func record(_ card: MemCard, knew: Bool) {
        var known = knownSet
        var missed = missedSet
        if knew {
            known.insert(card.id)
            missed.remove(card.id)
            streak += 1
        } else {
            known.remove(card.id)
            missed.insert(card.id)
            streak = 0
        }
        knownRaw = LessonProgress.encodeIDs(known)
        missedRaw = LessonProgress.encodeIDs(missed)
    }

    private func advance() {
        index = min(index + 1, cards.count)
        revealed = false
        picked = nil
        buildOptions()
    }

    private func buildOptions() {
        guard let card = current else {
            options = []
            return
        }
        options = MemCards.options(for: card, from: MemCards.all)
    }

    private func restart() {
        let pool = onlyMissed ? MemCards.all.filter { missedSet.contains($0.id) } : MemCards.all
        cards = pool.shuffled()
        index = 0
        revealed = false
        picked = nil
        buildOptions()
    }
}
