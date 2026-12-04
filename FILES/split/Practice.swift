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
                    .tint(RahhStyle.accent)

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
            .background(RahhStyle.paper.ignoresSafeArea())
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
                    .foregroundColor(RahhStyle.ink)
                Text("Streak \(streak)")
                    .font(.caption)
                    .foregroundColor(RahhStyle.inkSecondary)
            }
            Spacer()
            Button(action: { restart() }) {
                Label("Shuffle", systemImage: "shuffle")
                    .font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(RahhStyle.accent)
        }
        .padding(14)
        .rahhCard()
    }

    private var modeBit: some View {
        VStack(spacing: 10) {
            Picker("Mode", selection: $quizMode) {
                Text("Study").tag(false)
                Text("Quiz").tag(true)
            }
            .pickerStyle(.segmented)
            .tint(RahhStyle.accent)
            .onChange(of: quizMode) { _ in
                revealed = false
                picked = nil
                buildOptions()
            }

            Toggle("Only missed cases", isOn: $onlyMissed)
                .font(.caption.weight(.semibold))
                .tint(RahhStyle.accent)
                .onChange(of: onlyMissed) { _ in restart() }
        }
        .padding(14)
        .rahhCard()
    }

    private func cardBit(_ card: MemCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(card.group)
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(RahhStyle.accent.opacity(0.14)))
                    .foregroundColor(RahhStyle.accent)
                Spacer()
                Text("\(index + 1) / \(cards.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(RahhStyle.inkSecondary)
            }

            Text(card.title)
                .font(.headline)
                .foregroundColor(RahhStyle.ink)

            Text(card.cue)
                .font(.subheadline)
                .foregroundColor(RahhStyle.inkSecondary)

            if quizMode {
                quizBit(card)
            } else {
                studyBit(card)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .rahhCard()
    }

    private func studyBit(_ card: MemCard) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: { revealed.toggle() }) {
                HStack {
                    Text(revealed ? card.alg : "Reveal algorithm")
                        .font(revealed ? .caption.monospaced().weight(.bold) : .subheadline.weight(.semibold))
                        .foregroundColor(revealed ? RahhStyle.accent : RahhStyle.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: revealed ? "eye.slash" : "eye")
                        .foregroundColor(RahhStyle.inkSecondary)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color(.tertiarySystemBackground))
                )
            }
            .buttonStyle(.plain)

            if knownSet.contains(card.id) {
                Label("Known", systemImage: "checkmark.circle.fill")
                    .font(.caption2)
                    .foregroundColor(RahhStyle.mint)
            }
            if missedSet.contains(card.id) {
                Label("Missed · review again", systemImage: "arrow.counterclockwise.circle.fill")
                    .font(.caption2)
                    .foregroundColor(RahhStyle.accentSoft)
            }
        }
    }

    private func quizBit(_ card: MemCard) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Which algorithm fits this case?")
                .font(.caption.weight(.bold))
                .foregroundColor(RahhStyle.inkSecondary)

            ForEach(options, id: \.self) { alg in
                Button(action: { pick(alg) }) {
                    Text(alg)
                        .font(.caption.monospaced())
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(optionColor(alg, card: card))
                        )
                        .foregroundColor(RahhStyle.ink)
                }
                .buttonStyle(.plain)
                .disabled(picked != nil)
            }

            if let picked {
                if picked == card.alg {
                    Label("Got it", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.bold))
                        .foregroundColor(RahhStyle.mint)
                } else {
                    Label("Missed · \(card.alg)", systemImage: "arrow.counterclockwise.circle.fill")
                        .font(.caption.weight(.bold))
                        .foregroundColor(RahhStyle.accentSoft)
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
                        .background(Capsule().fill(RahhStyle.accentSoft.opacity(0.20)))
                        .foregroundColor(RahhStyle.accent)
                }
                .buttonStyle(.plain)

                Button(action: { record(card, knew: true); advance() }) {
                    Text("Got it")
                        .font(.caption.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .background(Capsule().fill(RahhStyle.mint.opacity(0.20)))
                        .foregroundColor(RahhStyle.mint)
                }
                .buttonStyle(.plain)
            }

            Button(action: { advance() }) {
                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.bold))
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(Color(.tertiarySystemBackground)))
                    .foregroundColor(RahhStyle.ink)
            }
            .buttonStyle(.plain)
            .disabled(quizMode && picked == nil && !revealed)
        }
    }

    private var doneBit: some View {
        VStack(spacing: 10) {
            Text("Session complete")
                .font(.headline)
                .foregroundColor(RahhStyle.ink)
            Text("\(knownSet.count) known · \(missedSet.count) in the review pile.")
                .font(.caption)
                .foregroundColor(RahhStyle.inkSecondary)
            Button(action: { restart() }) {
                Text("Run it again")
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(RahhStyle.accent))
                    .foregroundColor(.white)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .rahhCard()
    }

    private func optionColor(_ alg: String, card: MemCard) -> Color {
        guard let picked else { return Color(.tertiarySystemBackground) }
        if alg == card.alg { return RahhStyle.mint.opacity(0.20) }
        if alg == picked { return RahhStyle.accent.opacity(0.18) }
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
