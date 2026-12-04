import SwiftUI
import UIKit

struct CFOPReferenceView: View {
    @State private var searchText: String = ""
    @State private var selectedCategory: LessonCategory?
    @State private var copiedID: String?

    private var matchedLessons: [CubeLesson] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return CubeCurriculum.allLessons.filter { lesson in
            if let selectedCategory, lesson.category != selectedCategory {
                return false
            }
            if query.isEmpty { return true }
            return lesson.title.lowercased().contains(query)
                || lesson.algorithm.lowercased().contains(query)
                || lesson.recognitionCue.lowercased().contains(query)
                || lesson.whyItWorks.lowercased().contains(query)
                || lesson.keyFingertrickFocus.lowercased().contains(query)
                || lesson.category.rawValue.lowercased().contains(query)
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                categoryChips
                List {
                    Section {
                        Text("\(matchedLessons.count) cases · Cross → F2L → OLL → PLL → ZB. Tap to copy or open the 3D breakdown.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    ForEach(LessonCategory.allCases, id: \.self) { category in
                        let lessons = matchedLessons.filter { $0.category == category }
                        if !lessons.isEmpty {
                            Section(header: Label(category.rawValue, systemImage: category.systemImage)) {
                                ForEach(lessons) { lesson in
                                    entryRow(lesson)
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("CFOP Cheat Sheet")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Sune, T-Perm, ZBLL, M2, F2L 17...")
        }
        .navigationViewStyle(.stack)
    }

    private var categoryChips: some View {
        CategoryChips(selection: selectedCategory, categories: LessonCategory.allCases) { category in
            selectedCategory = category
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }

    private func entryRow(_ lesson: CubeLesson) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(lesson.title)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button(action: { copy(lesson) }) {
                    Image(systemName: copiedID == lesson.id ? "checkmark" : "doc.on.doc")
                        .font(.subheadline)
                        .foregroundColor(copiedID == lesson.id ? .green : .accentColor)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(copiedID == lesson.id ? "Copied" : "Copy \(lesson.algorithm)")
            }

            Text(AlgorithmParser.format(lesson.moves))
                .font(.caption.monospaced().weight(.medium))
                .foregroundColor(.accentColor)
                .textSelection(.enabled)

            Text(lesson.recognitionCue)
                .font(.caption2)
                .foregroundColor(.secondary)

            HStack {
                Text(lesson.targetTPS)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.orange)
                Spacer()
                NavigationLink("Open walkthrough", destination: LessonDetailView(lesson: lesson))
                    .font(.caption.weight(.semibold))
            }
        }
        .padding(.vertical, 4)
    }

    private func copy(_ lesson: CubeLesson) {
        UIPasteboard.general.string = AlgorithmParser.format(lesson.moves)
        copiedID = lesson.id
    }
}


