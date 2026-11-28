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
            .searchable(text: $searchText, prompt: "Search Sune, T-Perm, M2, F2L 17...")
        }
        .navigationViewStyle(.stack)
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "All", category: nil)
                ForEach(LessonCategory.allCases, id: \.self) { category in
                    chip(title: category.shortTitle, category: category)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(.systemBackground))
    }

    private func chip(title: String, category: LessonCategory?) -> some View {
        let isSelected = selectedCategory == category
        return Button(action: { selectedCategory = category }) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(11)
        }
    }

    private func entryRow(_ lesson: CubeLesson) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(lesson.title)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button(action: { UIPasteboard.general.string = AlgorithmParser.format(lesson.moves) }) {
                    Image(systemName: "doc.on.doc")
                        .font(.subheadline)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Copy \(lesson.algorithm)")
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
                NavigationLink("Watch in 3D", destination: LessonDetailView(lesson: lesson))
                    .font(.caption.weight(.semibold))
            }
        }
        .padding(.vertical, 4)
    }
}
