import SwiftUI
import UIKit

struct ZBAcademyView: View {
    private enum Section: String, CaseIterable, Identifiable {
        case steps = "ZB Steps"
        case cross = "Advanced Cross"
        case f2l = "Easier F2L"
        case zbls = "ZBLS"
        case zbll = "All 493 ZBLL"

        var id: String { rawValue }

        var symbol: String {
            switch self {
            case .steps: return "list.number"
            case .cross: return "circlebadge.fill"
            case .f2l: return "square.grid.2x2.fill"
            case .zbls: return "square.on.circle"
            case .zbll: return "crown.fill"
            }
        }
    }

    @State private var section: Section = .steps
    @State private var selectedFamily: ZBLLFamily = .t
    @State private var selectedSetNumber: Int = 1
    @State private var searchText: String = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    academyHeader
                    sectionPicker
                    sectionIntro
                    sectionContent
                }
                .padding()
            }
            .navigationTitle("ZB Academy")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: searchPrompt)
        }
        .navigationViewStyle(.stack)
    }

    private var academyHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("One-Look Last Layer Academy", systemImage: "bolt.horizontal.circle.fill")
                .font(.title3.weight(.bold))
                .foregroundColor(.red)
            Text("ZB turns the last F2L pair into edge orientation, then solves the whole last layer with one algorithm. This academy covers the full path and all 493 ZBLL cases.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            HStack(spacing: 12) {
                Label("12 steps", systemImage: "list.number")
                Label("302 ZBLS cases", systemImage: "square.on.circle")
                Label("493 ZBLL cases", systemImage: "crown.fill")
            }
            .font(.caption.weight(.semibold))
            .foregroundColor(.blue)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.red.opacity(0.10))
        .cornerRadius(16)
    }

    private var sectionPicker: some View {
        Picker("ZB Academy Section", selection: $section) {
            ForEach(Section.allCases) { item in
                Text(item.rawValue).tag(item)
            }
        }
        .pickerStyle(.menu)
    }

    private var sectionIntro: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(section.rawValue, systemImage: section.symbol)
                .font(.headline)
            Text(introText)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var introText: String {
        switch section {
        case .steps:
            return "Follow these steps in order. Each one explains the decision before the hand work, so ZB becomes a chain of habits instead of isolated algorithms."
        case .cross:
            return "An advanced cross is not just faster. It gives you a free look at the first F2L pair and keeps D quiet for the ZB plan."
        case .f2l:
            return "These are easier F2L alternatives for pairs that are hidden, split, or blocked. Use them to keep the cube frame fixed instead of rotating to comfort."
        case .zbls:
            return "All 302 ZBLS cases are grouped into 41 sets (125 unique algorithms when mirrors and inverses are grouped). Pick a set, open a case, and learn the recognition cue, finger lead, chunks, trap, and replay."
        case .zbll:
            return "Choose a family, search any case, then open it for a chunk-by-chunk explanation, hand plan, trap, and 3D replay."
        }
    }

    @ViewBuilder
    private var sectionContent: some View {
        switch section {
        case .steps:
            cardList(ZBAcademyData.steps)
        case .cross:
            cardList(ZBAcademyData.cross)
        case .f2l:
            cardList(ZBAcademyData.f2lAlternatives)
        case .zbls:
            zblsBrowser
        case .zbll:
            zbllBrowser
        }
    }

    private var searchPrompt: String {
        switch section {
        case .zbls: return "Search set, case, or move..."
        case .zbll: return "Search T, U2, sledge, R2, PLL..."
        default: return "Search this section"
        }
    }

    private func cardList(_ cards: [ZBAcademyCard]) -> some View {
        let needle = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let matches = needle.isEmpty ? cards : cards.filter { card in
            card.title.lowercased().contains(needle)
                || card.subtitle.lowercased().contains(needle)
                || card.bullets.joined(separator: " ").lowercased().contains(needle)
                || card.drill.lowercased().contains(needle)
        }
        return LazyVStack(spacing: 12) {
            ForEach(matches) { card in
                NavigationLink(destination: ZBAcademyCardDetailView(card: card)) {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: card.symbol)
                            .font(.title3)
                            .foregroundColor(.blue)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(card.title)
                                .font(.subheadline.weight(.bold))
                            Text(card.subtitle)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(card.bullets.first ?? "")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)
                }
                .buttonStyle(.plain)
            }
            if matches.isEmpty {
                Text("No cards match that search.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
    }

    private var zbllBrowser: some View {
        VStack(alignment: .leading, spacing: 12) {
            familyHeader
            familyChips
            resultsHeader
            LazyVStack(spacing: 10) {
                ForEach(filteredAlgorithms) { algorithm in
                    NavigationLink(destination: ZBLLAlgorithmDetailView(algorithm: algorithm)) {
                        HStack(spacing: 10) {
                            Image(systemName: algorithm.family.symbol)
                                .font(.subheadline)
                                .foregroundColor(.red)
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(algorithm.title)
                                    .font(.subheadline.weight(.semibold))
                                Text(algorithm.algorithm)
                                    .font(.caption2.monospaced())
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                            Spacer()
                            Text("#\(algorithm.caseNumber)")
                                .font(.caption.monospacedDigit().weight(.bold))
                                .foregroundColor(.blue)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(13)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var familyHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: selectedFamily.symbol)
                    .font(.title2)
                    .foregroundColor(.red)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(selectedFamily.title) · \(selectedFamily.caseCount) cases")
                        .font(.headline)
                    Text(selectedFamily.focus)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Text(selectedFamily.recognition)
                .font(.caption)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.orange.opacity(0.10))
        .cornerRadius(15)
    }

    private var familyChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ZBLLDatabase.families) { family in
                    Button(action: { selectedFamily = family }) {
                        VStack(spacing: 2) {
                            Text(family.title)
                                .font(.caption.weight(.bold))
                            Text("\(family.caseCount)")
                                .font(.caption2.monospacedDigit())
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            family.id == selectedFamily.id
                                ? Color.red
                                : Color(.tertiarySystemBackground)
                        )
                        .foregroundColor(family.id == selectedFamily.id ? .white : .primary)
                        .cornerRadius(11)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var resultsHeader: some View {
        HStack {
            Text("Showing \(filteredAlgorithms.count) of 493")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
            Spacer()
            if !searchText.isEmpty {
                Button("Clear") { searchText = "" }
                    .font(.caption.weight(.semibold))
            }
        }
    }

    private var filteredAlgorithms: [ZBLLAlgorithm] {
        ZBLLDatabase.search(searchText, family: selectedFamily)
    }

    private var selectedZBLSset: ZBLSCaseSet? {
        ZBLSCaseStore.sets.first { $0.number == selectedSetNumber }
    }

    private var filteredZBLSCases: [ZBLSCase] {
        ZBLSCaseStore.search(searchText, set: selectedZBLSset)
    }

    private var zblsBrowser: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Label("ZBLS Case Library", systemImage: "square.on.circle")
                    .font(.headline)
                Text("Group mirrors and inverses into 125 core routes, then drill each concrete case. The finger lead shows the first trigger before you move.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            LazyVStack(spacing: 10) {
                ForEach(ZBAcademyData.zblsMethod) { card in
                    NavigationLink(destination: ZBAcademyCardDetailView(card: card)) {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: card.symbol)
                                .font(.subheadline)
                                .foregroundColor(.blue)
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(card.title)
                                    .font(.subheadline.weight(.bold))
                                Text(card.subtitle)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.blue.opacity(0.08))
                        .cornerRadius(13)
                    }
                    .buttonStyle(.plain)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ZBLSCaseStore.sets) { set in
                        Button(action: { selectedSetNumber = set.number }) {
                            VStack(spacing: 2) {
                                Text("Set \(set.number)")
                                    .font(.caption2.weight(.bold))
                                Text("\(set.caseCount)")
                                    .font(.caption2.monospacedDigit())
                            }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 8)
                            .background(
                                set.number == selectedSetNumber
                                    ? Color.blue
                                    : Color(.tertiarySystemBackground)
                            )
                            .foregroundColor(set.number == selectedSetNumber ? .white : .primary)
                            .cornerRadius(11)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }

            if let set = selectedZBLSset {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Set \(set.number) · \(set.caseCount) cases")
                        .font(.subheadline.weight(.bold))
                    Text(set.focus)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            HStack {
                Text("Showing \(filteredZBLSCases.count) cases")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Text("302 total · 125 grouped")
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(.blue)
                if !searchText.isEmpty {
                    Button("Clear") { searchText = "" }
                        .font(.caption.weight(.semibold))
                }
            }

            LazyVStack(spacing: 10) {
                ForEach(filteredZBLSCases) { item in
                    NavigationLink(destination: ZBLSCaseDetailView(caseItem: item)) {
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 9)
                                    .fill(Color.blue.opacity(0.16))
                                    .frame(width: 32, height: 32)
                                Image(systemName: "hand.point.up.left.fill")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title)
                                    .font(.subheadline.weight(.semibold))
                                Text(item.algorithm)
                                    .font(.caption2.monospaced())
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                                Text(item.fingerLead)
                                    .font(.caption2)
                                    .foregroundColor(.purple)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Text("#\(item.caseNumber)")
                                .font(.caption.monospacedDigit().weight(.bold))
                                .foregroundColor(.blue)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(13)
                    }
                    .buttonStyle(.plain)
                }
                if filteredZBLSCases.isEmpty {
                    Text("No ZBLS cases match that search.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                }
            }
        }
    }
}

struct ZBAcademyCardDetailView: View {
    let card: ZBAcademyCard

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Image(systemName: card.symbol)
                        .font(.title)
                        .foregroundColor(.blue)
                    Text(card.title)
                        .font(.title3.weight(.bold))
                    Text(card.subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Label("Coaching Points", systemImage: "lightbulb.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.orange)
                    ForEach(Array(card.bullets.enumerated()), id: \.offset) { _, bullet in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 5, height: 5)
                                .padding(.top, 6)
                            Text(bullet)
                                .font(.subheadline)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)

                VStack(alignment: .leading, spacing: 8) {
                    Label("Drill", systemImage: "target")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.green)
                    Text(card.drill)
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Color.green.opacity(0.10))
                .cornerRadius(16)
            }
            .padding()
        }
        .navigationTitle(card.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ZBLLAlgorithmDetailView: View {
    let algorithm: ZBLLAlgorithm

    @StateObject private var controller = CubeSceneController()
    @State private var copied: Bool = false

    private var solution: [CubeMove] {
        algorithm.moves
    }

    private var explanation: ZBExplanation {
        ZBExplanationEngine.explain(algorithm)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                headerCard
                cubeCard
                playbackCard
                copyButton
                explanationCard
                chunksCard
                moveStripCard
            }
            .padding()
        }
        .navigationTitle(algorithm.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            controller.playbackSpeed = 2.5
            controller.configureSandbox(maskMode: .oll)
            loadCase()
        }
        .onDisappear {
            controller.stopPlayback()
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: algorithm.family.symbol)
                    .foregroundColor(.red)
                Text(algorithm.family.title)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.14))
                    .cornerRadius(8)
                Text(algorithm.setName)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(solution.count) moves")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.secondary)
            }
            Text(algorithm.algorithm)
                .font(.footnote.monospaced())
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(15)
    }

    private var cubeCard: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemBackground))
            Cube3DView(controller: controller)
                .frame(height: 230)
            Button(action: { controller.resetCamera() }) {
                Label("Reset", systemImage: "view.3d")
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .cornerRadius(9)
            }
            .padding(10)
        }
        .frame(height: 230)
    }

    private var playbackCard: some View {
        HStack(spacing: 8) {
            Button(action: { loadCase() }) {
                Label("Show Case", systemImage: "cube.fill")
                    .font(.caption.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(11)
            }
            Button(action: { replay() }) {
                Label(controller.isPlaying ? "Pause" : "Solve", systemImage: controller.isPlaying ? "pause.fill" : "play.fill")
                    .font(.caption.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(Color.green.opacity(0.18))
                    .foregroundColor(.green)
                    .cornerRadius(11)
            }
            Button(action: { controller.resetSandboxSolved() }) {
                Label("Solved", systemImage: "arrow.counterclockwise")
                    .font(.caption.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(11)
            }
        }
    }

    private var copyButton: some View {
        Button(action: { copyAlgorithm() }) {
            Label(copied ? "Copied" : "Copy Algorithm", systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc")
                .font(.subheadline.weight(.bold))
                .frame(maxWidth: .infinity, minHeight: 42)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(12)
        }
    }

    private var explanationCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("How This Algorithm Works", systemImage: "lightbulb.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.orange)
            if let auf = explanation.auf {
                explanationLine(title: "AUF First", text: "\(auf) — \(explanation.trap)", color: .red)
            }
            explanationLine(title: "Family Recognition", text: explanation.familyNote, color: .blue)
            explanationLine(title: "Hand Plan", text: explanation.handPlan, color: .purple)
            explanationLine(title: "Main Trap", text: explanation.trap, color: .orange)
            explanationLine(title: "One-Look Summary", text: explanation.summary, color: .green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var chunksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Chunk-by-Chunk Explanation", systemImage: "square.stack.3d.up.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.blue)
            ForEach(explanation.chunks) { chunk in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(chunk.notation)
                            .font(.caption.monospaced().weight(.bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.accentColor)
                            .cornerRadius(7)
                        Text(chunk.name)
                            .font(.caption.weight(.bold))
                    }
                    Text(chunk.purpose)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var moveStripCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Move Fingertricks")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(Array(solution.enumerated()), id: \.element.id) { idx, move in
                        Button(action: { controller.seek(to: idx) }) {
                            VStack(spacing: 2) {
                                Text(move.notation)
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                Text(move.fingertrick.hand == .right ? "R" : (move.fingertrick.hand == .left ? "L" : "•"))
                                    .font(.system(size: 9, weight: .bold))
                                    .opacity(0.8)
                            }
                            .frame(minWidth: 38, minHeight: 40)
                            .padding(.horizontal, 5)
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(9)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(idx == controller.currentStep ? Color.accentColor : Color.clear, lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private func explanationLine(title: String, text: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundColor(color)
            Text(text)
                .font(.caption)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func loadCase() {
        let solve = solution
        let setup = solve.reversed().map(\.inverted)
        controller.applySandboxScramble(setup)
        controller.moves = solve
        controller.seek(to: 0)
    }

    private func replay() {
        if controller.isPlaying {
            controller.stopPlayback()
            return
        }
        if controller.currentStep >= controller.moves.count {
            loadCase()
        }
        controller.togglePlay()
    }

    private func copyAlgorithm() {
        UIPasteboard.general.string = AlgorithmParser.format(solution)
        copied = true
    }
}

struct ZBLSCaseDetailView: View {
    let caseItem: ZBLSCase

    @StateObject private var controller = CubeSceneController()
    @State private var copied: Bool = false

    private var solution: [CubeMove] {
        caseItem.moves
    }

    private var explanation: ZBExplanation {
        ZBExplanationEngine.explain(
            caseItem.algorithm,
            familyNote: caseItem.recognitionCue,
            focus: "ZBLS solves the last F2L pair while orienting the last-layer edges. Read the pair connection first, trust the edge flip, then enter ZBLL."
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                headerCard
                fingerLeadCard
                cubeCard
                playbackCard
                copyButton
                explanationCard
                chunksCard
                moveStripCard
            }
            .padding()
        }
        .navigationTitle(caseItem.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            controller.playbackSpeed = 2.5
            controller.configureSandbox(maskMode: .f2l)
            loadCase()
        }
        .onDisappear {
            controller.stopPlayback()
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "square.on.circle")
                    .foregroundColor(.blue)
                Text("Set \(caseItem.setNumber) · Case \(caseItem.caseNumber)")
                    .font(.caption.weight(.bold))
                Spacer()
                Text("\(solution.count) moves")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.secondary)
            }
            Text(caseItem.algorithm)
                .font(.footnote.monospaced())
                .foregroundColor(.primary)
            Text(caseItem.recognitionCue)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(15)
    }

    private var fingerLeadCard: some View {
        VStack(alignment: .leading, spacing: 5) {
            Label("Finger Lead", systemImage: "hand.point.up.left.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.purple)
            Text(caseItem.fingerLead)
                .font(.caption)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.purple.opacity(0.10))
        .cornerRadius(15)
    }

    private var cubeCard: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemBackground))
            Cube3DView(controller: controller)
                .frame(height: 230)
            Button(action: { controller.resetCamera() }) {
                Label("Reset", systemImage: "view.3d")
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .cornerRadius(9)
            }
            .padding(10)
        }
        .frame(height: 230)
    }

    private var playbackCard: some View {
        HStack(spacing: 8) {
            Button(action: { loadCase() }) {
                Label("Show Case", systemImage: "cube.fill")
                    .font(.caption.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(11)
            }
            Button(action: { replay() }) {
                Label(controller.isPlaying ? "Pause" : "Solve", systemImage: controller.isPlaying ? "pause.fill" : "play.fill")
                    .font(.caption.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(Color.green.opacity(0.18))
                    .foregroundColor(.green)
                    .cornerRadius(11)
            }
            Button(action: { controller.seek(to: max(0, controller.currentStep - 1)) }) {
                Label("Back", systemImage: "backward.fill")
                    .font(.caption.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(11)
            }
        }
    }

    private var copyButton: some View {
        Button(action: { copyAlgorithm() }) {
            Label(copied ? "Copied" : "Copy Algorithm", systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc")
                .font(.subheadline.weight(.bold))
                .frame(maxWidth: .infinity, minHeight: 42)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(12)
        }
    }

    private var explanationCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("How This ZBLS Case Works", systemImage: "lightbulb.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.orange)
            if let auf = explanation.auf {
                detailLine(title: "AUF First", text: auf, color: .red)
            }
            detailLine(title: "Recognition", text: explanation.familyNote, color: .blue)
            detailLine(title: "Hand Plan", text: explanation.handPlan, color: .purple)
            detailLine(title: "Main Trap", text: explanation.trap, color: .orange)
            detailLine(title: "One-Look Summary", text: explanation.summary, color: .green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var chunksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Chunk-by-Chunk Explanation", systemImage: "square.stack.3d.up.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.blue)
            ForEach(explanation.chunks) { chunk in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(chunk.notation)
                            .font(.caption.monospaced().weight(.bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue)
                            .cornerRadius(7)
                        Text(chunk.name)
                            .font(.caption.weight(.bold))
                    }
                    Text(chunk.purpose)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var moveStripCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Move Fingertricks")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(Array(solution.enumerated()), id: \.element.id) { idx, move in
                        Button(action: { controller.seek(to: idx) }) {
                            VStack(spacing: 2) {
                                Text(move.notation)
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                Text(move.fingertrick.hand == .right ? "R" : (move.fingertrick.hand == .left ? "L" : "•"))
                                    .font(.system(size: 9, weight: .bold))
                                    .opacity(0.8)
                            }
                            .frame(minWidth: 38, minHeight: 40)
                            .padding(.horizontal, 5)
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(9)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(idx == controller.currentStep ? Color.blue : Color.clear, lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private func detailLine(title: String, text: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundColor(color)
            Text(text)
                .font(.caption)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func loadCase() {
        let solve = solution
        let setup = solve.reversed().map(\.inverted)
        controller.applySandboxScramble(setup)
        controller.moves = solve
        controller.seek(to: 0)
    }

    private func replay() {
        if controller.isPlaying {
            controller.stopPlayback()
            return
        }
        if controller.currentStep >= controller.moves.count {
            loadCase()
        }
        controller.togglePlay()
    }

    private func copyAlgorithm() {
        UIPasteboard.general.string = AlgorithmParser.format(solution)
        copied = true
    }
}
