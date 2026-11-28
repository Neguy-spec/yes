import SwiftUI

struct FingertrickEntry: Identifiable, Hashable, Sendable {
    let notation: String
    let hand: FingerHand
    let finger: FingerType
    let summary: String
    let tip: String
    let has3DCue: Bool

    var id: String { notation }
}

struct FingertrickEncyclopediaView: View {
    private enum Family: String, CaseIterable, Identifiable {
        case faces
        case slices
        case wide
        case rotations

        var id: String { rawValue }

        var title: String {
            switch self {
            case .faces: return "Faces"
            case .slices: return "Slices"
            case .wide: return "Wide"
            case .rotations: return "Rotations"
            }
        }

        var icon: String {
            switch self {
            case .faces: return "cube.fill"
            case .slices: return "square.grid.3x3.fill"
            case .wide: return "rectangle.on.rectangle.fill"
            case .rotations: return "rotate.3d"
            }
        }
    }

    @State private var family: Family = .faces
    @State private var query: String = ""

    private let entries: [FingertrickEntry] = FingertrickEncyclopediaView.buildEntries()

    private static func buildEntries() -> [FingertrickEntry] {
        var result: [FingertrickEntry] = []
        for base in CubeMoveBase.allCases {
            for modifier in [MoveModifier.single, .prime, .double] {
                let move = CubeMove(base: base, modifier: modifier)
                let advice = move.fingertrick
                result.append(
                    FingertrickEntry(
                        notation: move.notation,
                        hand: advice.hand,
                        finger: advice.finger,
                        summary: advice.summary,
                        tip: advice.tip,
                        has3DCue: advice.indicator != nil
                    )
                )
            }
        }
        return result
    }

    private var filteredEntries: [FingertrickEntry] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return entries.filter { entry in
            guard familyMatches(entry.notation) else { return false }
            guard !needle.isEmpty else { return true }
            return entry.notation.lowercased().contains(needle)
                || entry.summary.lowercased().contains(needle)
                || entry.tip.lowercased().contains(needle)
                || entry.hand.rawValue.lowercased().contains(needle)
                || entry.finger.rawValue.lowercased().contains(needle)
        }
    }

    private func familyMatches(_ notation: String) -> Bool {
        let base = String(notation.first ?? " ")
        switch family {
        case .faces: return "R L U D F B".contains(base)
        case .slices: return "MES".contains(base)
        case .wide: return "rludfb".contains(base)
        case .rotations: return "xyz".contains(base)
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    headerCard

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Family.allCases) { option in
                                Button(action: { family = option }) {
                                    HStack(spacing: 5) {
                                        Image(systemName: option.icon)
                                        Text(option.title)
                                    }
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(family == option ? Color.purple.opacity(0.20) : Color(.tertiarySystemBackground))
                                    .foregroundColor(family == option ? .purple : .primary)
                                    .cornerRadius(10)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    TextField("Search R, U2, ring flick, wrist...", text: $query)
                        .textFieldStyle(.roundedBorder)

                    Text("\(filteredEntries.count) fingertricks")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.secondary)

                    LazyVStack(spacing: 10) {
                        ForEach(filteredEntries) { entry in
                            entryCard(entry)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Fingertricks")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "Search every move")
        }
        .navigationViewStyle(.stack)
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Every Move, Every Finger", systemImage: "hand.raised.fingers.spread.fill")
                .font(.title3.weight(.bold))
                .foregroundColor(.white)
            Text("Home grip is the default. Right hand owns R/R'/R2 and U flicks; left hand owns L/L'/L2. Slices use ring and middle fingers. Every card includes the exact 3D push cue used by the trainer.")
                .font(.caption)
                .foregroundColor(.white.opacity(0.88))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
    }

    private func entryCard(_ entry: FingertrickEntry) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text(entry.notation)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 52, height: 44)
                    .background(TrainerTheme.handColor(entry.hand))
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(entry.hand.rawValue) · \(entry.finger.rawValue)")
                        .font(.subheadline.weight(.bold))
                    Text(entry.summary)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
                if entry.has3DCue {
                    Image(systemName: "view.3d")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.purple)
                }
            }

            Text(entry.tip)
                .font(.caption2)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(13)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(15)
    }
}
