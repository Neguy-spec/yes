import SwiftUI

enum TrainerTheme {
    static func handColor(_ hand: FingerHand) -> Color {
        switch hand {
        case .right: return .blue
        case .left: return RahhStyle.accent
        case .both: return .orange
        }
    }

    static func difficultyColor(_ level: DifficultyLevel) -> Color {
        switch level {
        case .beginner: return .green
        case .alternative: return .teal
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }

    static func contrastColor(for category: LessonCategory) -> Color {
        switch category {
        case .twoLookOLL, .fullOLL: return .black
        default: return .white
        }
    }

    static func categoryColor(_ category: LessonCategory) -> Color {
        switch category {
        case .fingertricks: return .pink
        case .f2lAlternatives: return .teal
        case .cfopCrossAndF2L: return .blue
        case .fullF2L: return .indigo
        case .twoLookOLL: return .yellow
        case .fullOLL: return .orange
        case .twoLookPLL: return .mint
        case .fullPLL: return RahhStyle.accent
        case .zbFlow: return .red
        case .zbls: return .brown
        case .zbll: return .cyan
        case .coll: return .pink
        case .zblsLibrary: return .brown
        case .zbllLibrary: return .cyan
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
        let tint = category.map(TrainerTheme.categoryColor) ?? Color.accentColor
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
            .background(selected ? tint : Color(.secondarySystemBackground))
            .foregroundColor(selected ? (category.map(TrainerTheme.contrastColor) ?? .white) : .primary)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
}


