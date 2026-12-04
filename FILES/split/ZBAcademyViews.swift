import SwiftUI

// TrainerTheme - a restrained, cohesive category palette.
// Fewer hues, tints derived from the RahhStyle family; chips feel hand-picked, not templated.

enum TrainerTheme {
    static func handColor(_ hand: FingerHand) -> Color {
        switch hand {
        case .right: return .blue
        case .left: return RahhStyle.accent
        case .both: return RahhStyle.mint
        }
    }

    static func difficultyColor(_ level: DifficultyLevel) -> Color {
        switch level {
        case .beginner: return RahhStyle.mint
        case .alternative: return .teal
        case .intermediate: return RahhStyle.accentSoft
        case .advanced: return RahhStyle.accent
        }
    }

    static func contrastColor(for category: LessonCategory) -> Color {
        switch category {
        case .twoLookOLL, .fullOLL: return RahhStyle.ink
        default: return .white
        }
    }

    static func categoryColor(_ category: LessonCategory) -> Color {
        switch category {
        case .fingertricks: return Color(red: 0.72, green: 0.32, blue: 0.42)   // plum
        case .f2lAlternatives: return Color(red: 0.23, green: 0.51, blue: 0.50) // teal-sage
        case .cfopCrossAndF2L: return Color(red: 0.30, green: 0.44, blue: 0.62) // slate blue
        case .fullF2L: return Color(red: 0.38, green: 0.39, blue: 0.60)         // muted indigo
        case .twoLookOLL: return Color(red: 0.82, green: 0.68, blue: 0.30)      // ochre
        case .fullOLL: return RahhStyle.accentSoft                              // terracotta light
        case .twoLookPLL: return RahhStyle.mint                                 // sage
        case .fullPLL: return RahhStyle.accent                                  // terracotta
        case .zbFlow: return Color(red: 0.62, green: 0.30, blue: 0.26)          // brick
        case .zbls: return Color(red: 0.48, green: 0.38, blue: 0.30)            // warm taupe
        case .zbll: return Color(red: 0.26, green: 0.48, blue: 0.55)            // deep cyan
        case .coll: return Color(red: 0.72, green: 0.32, blue: 0.42)            // plum
        case .zblsLibrary: return Color(red: 0.48, green: 0.38, blue: 0.30)     // warm taupe
        case .zbllLibrary: return Color(red: 0.26, green: 0.48, blue: 0.55)     // deep cyan
        }
    }
}

struct CategoryChips: View {
    let selection: LessonCategory?
    let categories: [LessonCategory]
    let onSelect: (LessonCategory?) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "All", category: nil)
                ForEach(categories) { category in
                    chip(title: category.shortTitle, category: category)
                }
            }
            .padding(.horizontal, 1)
        }
    }

    private func chip(title: String, category: LessonCategory?) -> some View {
        let selected = selection == category
        let tint = category.map(TrainerTheme.categoryColor) ?? RahhStyle.accent
        return Button(action: { onSelect(category) }) {
            HStack(spacing: 5) {
                if let category {
                    Image(systemName: category.systemImage)
                        .font(.caption2)
                }
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(selected ? AnyShapeStyle(tint) : AnyShapeStyle(RahhStyle.surfaceRaised))
            )
            .overlay(
                Capsule().stroke(selected ? Color.clear : RahhStyle.hairline, lineWidth: 1)
            )
            .foregroundColor(selected ? (category.map(TrainerTheme.contrastColor) ?? .white) : RahhStyle.inkSecondary)
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}
