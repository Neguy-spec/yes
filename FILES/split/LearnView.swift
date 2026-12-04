import SwiftUI

struct LearnView: View {
    let initialCategoryFilter: LessonCategory?

    @State private var selectedCategory: LessonCategory?
    @State private var searchText: String = ""
    @State private var shortestOnly: Bool = false
    @AppStorage("completedLessonIDs") private var completedIDsRaw: String = ""

    init(initialCategoryFilter: LessonCategory? = nil) {
        self.initialCategoryFilter = initialCategoryFilter
        _selectedCategory = State(initialValue: initialCategoryFilter)
    }

    private var completedSet: Set<String> {
        LessonProgress.decodeIDs(completedIDsRaw)
    }

    private var nextLesson: CubeLesson? {
        let order: [LessonCategory] = [
            .cfopCrossAndF2L, .fullF2L, .twoLookOLL, .fullOLL,
            .twoLookPLL, .fullPLL, .zbFlow, .zbls, .zbll
        ]
        for category in order {
            if let lesson = CubeCurriculum.lessons(in: category).first(where: { !completedSet.contains($0.id) }) {
                return lesson
            }
        }
        return CubeCurriculum.allLessons.first(where: { !completedSet.contains($0.id) })
    }

    private var filteredLessons: [CubeLesson] {
        CubeCurriculum.allLessons.filter { lesson in
            if let selectedCategory, lesson.category != selectedCategory {
                return false
            }
            if shortestOnly {
                guard let first = AlgorithmAlternativeStore.options(for: lesson).first,
                      first.label.contains("Shortest") else { return false }
            }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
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
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    coverageCard
                    shortcutCard
                    progressBanner
                    brainTrainingLink
                    fingertrickEncyclopediaLink
                    cubeMethodLinks
                    if initialCategoryFilter == nil {
                        categoryFilterChips
                    }
                    if selectedCategory == .f2lAlternatives || initialCategoryFilter == .f2lAlternatives {
                        f2lAlternativesExplainerCard
                    }
                    if selectedCategory == .zbFlow || selectedCategory == .zbls || selectedCategory == .zbll
                        || initialCategoryFilter == .zbFlow || initialCategoryFilter == .zbls || initialCategoryFilter == .zbll {
                        zbExplainerCard
                    }
                    lessonsListSection
                }
                .padding()
            }
            .background(RahhStyle.paper.ignoresSafeArea())
            .navigationTitle(initialCategoryFilter?.rawValue ?? "Full CFOP & Fingertricks")
            .searchable(text: $searchText, prompt: "Search F2L cases, Sune, T-Perm, M2...")
        }
        .navigationViewStyle(.stack)
    }

    private var coverageCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                coveragePill(title: "F2L", value: "41", color: TrainerTheme.categoryColor(.fullF2L), icon: "square.grid.2x2.fill")
                coveragePill(title: "OLL", value: "57", color: TrainerTheme.categoryColor(.fullOLL), icon: "sun.max.fill")
                coveragePill(title: "PLL", value: "21", color: TrainerTheme.categoryColor(.fullPLL), icon: "arrow.triangle.2.circlepath")
                coveragePill(title: "COLL", value: "40", color: TrainerTheme.categoryColor(.coll), icon: "triangle.fill")
            }
            HStack(spacing: 10) {
                coveragePill(title: "ZBLS", value: "302", color: TrainerTheme.categoryColor(.zblsLibrary), icon: "square.stack.3d.up.fill")
                coveragePill(title: "ZBLL", value: "493", color: TrainerTheme.categoryColor(.zbllLibrary), icon: "cube.fill")
                coveragePill(title: "Algs", value: "\(AlgorithmAlternativeStore.totalOptions)", color: .teal, icon: "sparkles")
                coveragePill(title: "Hands", value: "ALL", color: RahhStyle.accent, icon: "hand.raised.fingers.spread.fill")
            }
            if let lesson = nextLesson {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.right.circle.fill")
                        .foregroundColor(RahhStyle.accent)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Next up")
                            .font(.caption2)
                            .foregroundColor(RahhStyle.inkSecondary)
                        Text(lesson.title)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                    }
                    Spacer()
                }
            }
        }
    }

    private func coveragePill(title: String, value: String, color: Color, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            Text(value)
                .font(.caption.weight(.bold))
                .foregroundColor(RahhStyle.ink)
            Text(title)
                .font(.caption2)
                .foregroundColor(RahhStyle.inkSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(color.opacity(0.12))
        )
    }

    private var shortcutCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Shortest Routes First", systemImage: "sparkles")
                .font(.subheadline.weight(.bold))
                .foregroundColor(RahhStyle.mint)
            Text("Every lesson opens on the shortest sourced algorithm with a full hand script. Switch routes any time to compare alternatives.")
                .font(.caption)
                .foregroundColor(RahhStyle.inkSecondary)

            Toggle("Show only shortest-route lessons", isOn: $shortestOnly)
                .font(.caption.weight(.semibold))
                .tint(RahhStyle.mint)

            HStack(spacing: 6) {
                Text("\(AlgorithmAlternativeStore.totalOptions) algorithms")
                Text("·")
                Text("\(CubeCurriculum.allLessons.count) lessons")
                Text("·")
                Text("all fingertricks")
            }
            .font(.caption2.weight(.semibold))
            .foregroundColor(RahhStyle.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .rahhCard()
    }

    private var fingertrickEncyclopediaLink: some View {
        NavigationLink(destination: FingertrickEncyclopediaView()) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(RahhStyle.accent.opacity(0.16))
                        .frame(width: 42, height: 42)
                    Image(systemName: "hand.raised.fingers.spread.fill")
                        .foregroundColor(RahhStyle.accent)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("Fingertrick Encyclopedia")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(RahhStyle.ink)
                    Text("Every move, hand, finger, tip and 3D cue")
                        .font(.caption)
                        .foregroundColor(RahhStyle.inkSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(RahhStyle.inkSecondary)
            }
            .padding(13)
            .rahhCard()
        }
        .buttonStyle(.plain)
    }

    private var cubeMethodLinks: some View {
        VStack(alignment: .leading, spacing: 8) {
            NavigationLink(destination: CubeMethodLabView()) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(RahhStyle.accent.opacity(0.16))
                            .frame(width: 42, height: 42)
                        Image(systemName: "cube.transparent")
                            .foregroundColor(RahhStyle.accent)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Cube methods")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(RahhStyle.ink)
                        Text("11 methods, with summer and winter reps")
                            .font(.caption)
                            .foregroundColor(RahhStyle.inkSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(RahhStyle.inkSecondary)
                }
                .padding(13)
                .rahhCard()
            }
            .buttonStyle(.plain)

            HStack(spacing: 8) {
                NavigationLink(destination: CubeAllCasesView()) {
                    Label("All cases", systemImage: "square.grid.3x3.fill")
                        .font(.caption.weight(.bold))
                        .foregroundColor(RahhStyle.mint)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .rahhCard(cornerRadius: 12)
                }
                .buttonStyle(.plain)

                NavigationLink(destination: CubeSeasonPlaybookView()) {
                    Label("Summer & winter", systemImage: "sun.and.horizon.fill")
                        .font(.caption.weight(.bold))
                        .foregroundColor(RahhStyle.accentSoft)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .rahhCard(cornerRadius: 12)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var progressBanner: some View {
        let relevant = initialCategoryFilter.map { CubeCurriculum.lessons(in: $0) } ?? CubeCurriculum.allLessons
        let done = relevant.filter { completedSet.contains($0.id) }.count
        let total = max(1, relevant.count)
        let pct = Double(done) / Double(total)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(initialCategoryFilter == .f2lAlternatives ? "Alternatives Instead Of 41 Cases" : "Drill Log")
                        .font(.headline)
                        .foregroundColor(RahhStyle.ink)
                    Text("\(done) of \(relevant.count) lessons mastered")
                        .font(.caption)
                        .foregroundColor(RahhStyle.inkSecondary)
                }
                Spacer()
                Text("\(Int(pct * 100))%")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(RahhStyle.accent)
            }

            ProgressView(value: pct)
                .tint(RahhStyle.accent)
        }
        .padding(16)
        .rahhCard()
    }

    private var brainTrainingLink: some View {
        NavigationLink(destination: BrainTrainingView()) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(RahhStyle.accent.opacity(0.16))
                        .frame(width: 42, height: 42)
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(RahhStyle.accent)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("Train like your brain actually learns")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(RahhStyle.ink)
                    Text("Retrieve first, grade confidence, revisit weak cases.")
                        .font(.caption)
                        .foregroundColor(RahhStyle.inkSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(RahhStyle.inkSecondary)
            }
            .padding(13)
            .rahhCard()
        }
        .buttonStyle(.plain)
    }

    private var categoryFilterChips: some View {
        CategoryChips(selection: selectedCategory, categories: LessonCategory.allCases) { category in
            selectedCategory = category
        }
    }

    private var f2lAlternativesExplainerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Best F2L Alternatives Compared", systemImage: "sparkles")
                .font(.subheadline.weight(.bold))
                .foregroundColor(RahhStyle.mint)
            Text("• Keyhole: Leave 1 bottom corner open, use D/D' to insert 3 middle edges in 4 moves.\n• 8355: Use only Sexy Move (R U R' U') + a working corner.\n• 3-Trigger Intuitive: Hide corner -> align edge -> restore.")
                .font(.caption)
                .foregroundColor(RahhStyle.inkSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .rahhCard()
    }

    private var zbExplainerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("ZB Flow, Not A Separate ZBL Step", systemImage: "bolt.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(RahhStyle.accent)
            Text("ZBLS inserts the last F2L pair and orients the last-layer edges. ZBLL then solves the whole last layer in one alg. This app uses ZB Flow as the umbrella label because ZBL is not a standard acronym. Current databases list 493 ZBLL cases; the starter set here covers representative cases from each family.")
                .font(.caption)
                .foregroundColor(RahhStyle.inkSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .rahhCard()
    }

    private var lessonsListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if filteredLessons.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.largeTitle)
                        .foregroundColor(RahhStyle.inkSecondary)
                    Text("No matching algorithms found")
                        .font(.headline)
                        .foregroundColor(RahhStyle.ink)
                    Text("Try Keyhole, Sune, T-Perm, ZBLS or M2.")
                        .font(.caption)
                        .foregroundColor(RahhStyle.inkSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(filteredLessons) { lesson in
                        NavigationLink(destination: LessonDetailView(lesson: lesson)) {
                            lessonRow(lesson)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func lessonRow(_ lesson: CubeLesson) -> some View {
        let done = completedSet.contains(lesson.id)
        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(done ? RahhStyle.mint.opacity(0.16) : RahhStyle.accent.opacity(0.12))
                    .frame(width: 46, height: 46)
                Image(systemName: done ? "checkmark.seal.fill" : lesson.category.systemImage)
                    .foregroundColor(done ? RahhStyle.mint : RahhStyle.accent)
                    .font(.title3)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(lesson.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(RahhStyle.ink)
                        .lineLimit(1)
                    Spacer()
                    Text(lesson.difficulty.rawValue)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color(.tertiarySystemBackground)))
                        .foregroundColor(RahhStyle.inkSecondary)
                }

                Text(lesson.algorithm)
                    .font(.caption.monospaced().weight(.medium))
                    .foregroundColor(RahhStyle.accent)
                    .lineLimit(1)

                Text(lesson.recognitionCue)
                    .font(.caption2)
                    .foregroundColor(RahhStyle.inkSecondary)
                    .lineLimit(2)
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(RahhStyle.inkSecondary)
        }
        .padding(14)
        .rahhCard()
    }
}
