import SwiftUI
import UIKit

struct LessonDetailView: View {
    let lesson: CubeLesson

    @StateObject private var controller = CubeSceneController()
    @AppStorage("completedLessonIDs") private var completedIDsRaw: String = ""
    @AppStorage("lessonRepsJSON") private var repsRaw: String = "{}"
    @State private var selectedOptionID: String?

    private var options: [AlgorithmOption] {
        AlgorithmAlternativeStore.options(for: lesson)
    }

    private var selectedOption: AlgorithmOption {
        options.first { $0.id == selectedOptionID } ?? options[0]
    }

    private var activeLesson: CubeLesson {
        CubeLesson(
            id: lesson.id,
            title: lesson.title,
            category: lesson.category,
            difficulty: lesson.difficulty,
            algorithm: selectedOption.algorithm,
            setupOverride: nil,
            maskMode: lesson.maskMode,
            startSolved: lesson.startSolved,
            recognitionCue: lesson.recognitionCue,
            whyItWorks: lesson.whyItWorks,
            alternativeComparison: "\(selectedOption.label) · \(selectedOption.moveCountHTM) HTM · \(selectedOption.source)",
            keyFingertrickFocus: selectedOption.fingertrickFocus,
            targetTPS: lesson.targetTPS
        )
    }

    private var completedSet: Set<String> {
        LessonProgress.decodeIDs(completedIDsRaw)
    }

    private var isCompleted: Bool {
        completedSet.contains(lesson.id)
    }

    private var repCount: Int {
        LessonProgress.decodeReps(repsRaw)[lesson.id] ?? 0
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerCard
                routeCard
                cubeViewportCard
                fingertrickHudCard
                algorithmStripCard
                memorizationCard
                playbackControlsCard
                coachingDetailsSection
                completeFingertrickCard
                zbWalkthroughSection
                completeBar
            }
            .padding()
        }
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if selectedOptionID == nil { selectedOptionID = options.first?.id }
            controller.loadLesson(activeLesson)
        }
        .onChange(of: selectedOptionID) { _ in
            controller.loadLesson(activeLesson)
        }
        .onDisappear {
            controller.stopPlayback()
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: lesson.category.systemImage)
                    .font(.title3.weight(.bold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(TrainerTheme.categoryColor(lesson.category))
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 2) {
                    Text(lesson.category.shortTitle)
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white.opacity(0.85))
                    Text(lesson.title)
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 8) {
                Text(lesson.difficulty.rawValue)
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.18))
                    .foregroundColor(.white)
                    .cornerRadius(8)

                Text("\(selectedOption.moveCountHTM) HTM")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.18))
                    .foregroundColor(.white)
                    .cornerRadius(8)

                Label(lesson.targetTPS, systemImage: "bolt.fill")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.yellow)

                Spacer()

                if selectedOption.label.contains("Shortest") {
                    Label("EASIEST", systemImage: "sparkles")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.yellow)
                }
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [TrainerTheme.categoryColor(lesson.category), TrainerTheme.categoryColor(lesson.category).opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
    }

    private var routeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Algorithm Route", systemImage: "route")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.teal)

            Picker("Route", selection: $selectedOptionID) {
                ForEach(options) { option in
                    Text("\(option.label) · \(option.moveCountHTM) HTM").tag(option.id)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.green)
                Text(options.count > 1 ? "\(options.count) routes loaded · shortest is selected first" : "Single curated route")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(selectedOption.source)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.accentColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.teal.opacity(0.10))
        .cornerRadius(16)
    }

    private var cubeViewportCard: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(.secondarySystemBackground), Color(.tertiarySystemBackground)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Cube3DView(controller: controller)
                .frame(height: 290)

            VStack(alignment: .trailing, spacing: 8) {
                Button(action: { controller.resetCamera() }) {
                    Label("Reset View", systemImage: "view.3d")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial)
                        .cornerRadius(10)
                }

                Button(action: {
                    controller.showFingerIndicator.toggle()
                    controller.refreshAppearance()
                }) {
                    Label(
                        controller.showFingerIndicator ? "3D Cue On" : "3D Cue Off",
                        systemImage: controller.showFingerIndicator ? "hand.point.up.left.fill" : "hand.point.up.left"
                    )
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .cornerRadius(10)
                }

                Picker("Mask", selection: $controller.maskMode) {
                    ForEach(CubeMaskMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.menu)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(.ultraThinMaterial)
                .cornerRadius(10)
                .onChange(of: controller.maskMode) { _ in
                    controller.refreshAppearance()
                }
            }
            .padding(12)

            VStack {
                Spacer()
                HStack {
                    Text("Drag to orbit • Pinch to zoom")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                    Spacer()
                    Text("Step \(controller.currentStep)/\(controller.moves.count)")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                }
                .padding(12)
            }
        }
        .frame(height: 290)
    }

    @ViewBuilder
    private var fingertrickHudCard: some View {
        if let move = controller.activeMove {
            let advice = move.fingertrick
            HStack(alignment: .top, spacing: 12) {
                VStack(spacing: 4) {
                    Text(move.notation)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 52, height: 52)
                        .background(TrainerTheme.handColor(advice.hand))
                        .cornerRadius(14)
                    Text(advice.finger.rawValue)
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.secondary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(advice.hand.rawValue) • \(advice.summary)")
                        .font(.subheadline.weight(.semibold))
                    Text(advice.tip)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
        } else {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sequence Complete")
                        .font(.subheadline.weight(.semibold))
                    Text("Tap Reset or any move chip below to drill again.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button("Log Rep") {
                    incrementRep()
                }
                .font(.caption.weight(.bold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.green.opacity(0.18))
                .foregroundColor(.green)
                .cornerRadius(10)
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
        }
    }

    private var algorithmStripCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Algorithm & Trigger Chips")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Text(activeLesson.algorithm)
                    .font(.caption.monospaced())
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(controller.moves.enumerated()), id: \.element.id) { idx, move in
                        let isCurrent = idx == controller.currentStep
                        let isDone = idx < controller.currentStep
                        Button(action: {
                            controller.seek(to: idx)
                        }) {
                            VStack(spacing: 2) {
                                Text(move.notation)
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                Text(move.fingertrick.hand == .right ? "R" : (move.fingertrick.hand == .left ? "L" : "•"))
                                    .font(.system(size: 9, weight: .bold))
                                    .opacity(0.85)
                            }
                            .frame(minWidth: 42, minHeight: 44)
                            .padding(.horizontal, 6)
                            .background(
                                isCurrent
                                    ? Color.accentColor
                                    : (isDone ? Color.green.opacity(0.20) : Color(.tertiarySystemBackground))
                            )
                            .foregroundColor(isCurrent ? .white : (isDone ? .green : .primary))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(
                                        move.triggerGroup != nil ? Color.orange.opacity(0.45) : Color.clear,
                                        lineWidth: 1.5
                                    )
                            )
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var memorizationCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Memorize In Chunks", systemImage: "brain.head.profile")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.purple)

            Text("Learn one trigger at a time. Say each chunk aloud, then chain two chunks, then run the full route.")
                .font(.caption)
                .foregroundColor(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(selectedOption.chunks.enumerated()), id: \.offset) { index, chunk in
                        VStack(spacing: 4) {
                            Text("CHUNK \(index + 1)")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.purple)
                            Text(chunk)
                                .font(.caption.monospaced().weight(.bold))
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(Color.purple.opacity(0.12))
                        .cornerRadius(12)
                    }
                }
            }

            HStack(spacing: 8) {
                Button(action: { UIPasteboard.general.string = selectedOption.algorithm }) {
                    Label("Copy Algorithm", systemImage: "doc.on.doc")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.bordered)

                Button(action: { UIPasteboard.general.string = activeLesson.completeFingertrickScript }) {
                    Label("Copy Hand Script", systemImage: "hand.raised.fingers.spread")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var playbackControlsCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 14) {
                Button(action: { controller.seek(to: 0) }) {
                    Image(systemName: "backward.end.fill")
                        .font(.title3)
                        .frame(width: 44, height: 44)
                        .background(Color(.tertiarySystemBackground))
                        .cornerRadius(12)
                }

                Button(action: { controller.stepBackward() }) {
                    Image(systemName: "chevron.left")
                        .font(.title3.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(Color(.tertiarySystemBackground))
                        .cornerRadius(12)
                }
                .disabled(controller.currentStep == 0 || controller.isAnimating)

                Button(action: { controller.togglePlay() }) {
                    HStack(spacing: 6) {
                        Image(systemName: controller.isPlaying ? "pause.fill" : "play.fill")
                        Text(controller.isPlaying ? "Pause" : (controller.isFinished ? "Replay" : "Play 3D"))
                            .font(.subheadline.weight(.bold))
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }

                Button(action: { controller.stepForward() }) {
                    Image(systemName: "chevron.right")
                        .font(.title3.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(Color(.tertiarySystemBackground))
                        .cornerRadius(12)
                }
                .disabled(controller.currentStep >= controller.moves.count || controller.isAnimating)
            }

            HStack {
                Text("Speed")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                Picker("Speed", selection: $controller.playbackSpeed) {
                    Text("0.5x").tag(0.5)
                    Text("1.0x").tag(1.0)
                    Text("1.5x").tag(1.5)
                    Text("2.0x").tag(2.0)
                }
                .pickerStyle(.segmented)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var coachingDetailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            infoBox(
                title: "Recognition",
                icon: "eye.fill",
                color: .blue,
                text: lesson.recognitionCue
            )
            infoBox(
                title: "Fingertrick Focus",
                icon: "hand.raised.fill",
                color: .purple,
                text: activeLesson.keyFingertrickFocus
            )
            infoBox(
                title: "Why It Works",
                icon: "lightbulb.fill",
                color: .orange,
                text: lesson.whyItWorks
            )
            if let alt = activeLesson.alternativeComparison {
                infoBox(
                    title: "Shortcut / Alternative Advantage",
                    icon: "sparkles",
                    color: .green,
                    text: alt
                )
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Move-by-Move Fingertrick Breakdown")
                    .font(.subheadline.weight(.semibold))

                ForEach(Array(controller.moves.enumerated()), id: \.element.id) { idx, move in
                    let advice = move.fingertrick
                    Button(action: { controller.seek(to: idx) }) {
                        HStack(spacing: 10) {
                            Text("\(idx + 1).")
                                .font(.caption.monospacedDigit())
                                .foregroundColor(.secondary)
                                .frame(width: 22, alignment: .trailing)

                            Text(move.notation)
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .frame(width: 34, height: 28)
                                .background(TrainerTheme.handColor(advice.hand).opacity(0.16))
                                .foregroundColor(TrainerTheme.handColor(advice.hand))
                                .cornerRadius(7)

                            VStack(alignment: .leading, spacing: 1) {
                                Text("\(advice.hand.rawValue) • \(advice.finger.rawValue)")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.primary)
                                Text(advice.summary)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
        }
    }

    private var completeFingertrickCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Complete Fingertrick Script", systemImage: "hand.raised.fingers.spread.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.purple)

            Text(activeLesson.completeFingertrickScript)
                .font(.caption2)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.purple.opacity(0.09))
        .cornerRadius(16)
    }

    @ViewBuilder
    private var zbWalkthroughSection: some View {
        if let walkthrough = ZBWalkthroughStore.walkthrough(for: lesson.id) {
            VStack(alignment: .leading, spacing: 12) {
                Label("ZB Academy Walkthrough", systemImage: "graduationcap.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.red)

                VStack(alignment: .leading, spacing: 4) {
                    Text(walkthrough.title)
                        .font(.headline)
                    Text(walkthrough.goal)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Chunks")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.blue)
                    ForEach(walkthrough.chunks) { chunk in
                        Button(action: {
                            if let index = seekIndex(for: chunk) {
                                controller.seek(to: index)
                            }
                        }) {
                            HStack(alignment: .top, spacing: 8) {
                                Text(chunk.notation)
                                    .font(.caption.monospaced().weight(.bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 4)
                                    .background(Color.accentColor)
                                    .cornerRadius(7)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(chunk.name)
                                        .font(.caption.weight(.bold))
                                    Text(chunk.detail)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                Spacer(minLength: 0)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(12)

                walkthroughLine(title: "Hand Plan", text: walkthrough.handPlan, color: .purple)
                walkthroughLine(title: "Common Trap", text: walkthrough.trap, color: .orange)
                walkthroughLine(title: "Drill", text: walkthrough.drill, color: .green)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.red.opacity(0.08))
            .cornerRadius(16)
        }
    }

    private func walkthroughLine(title: String, text: String, color: Color) -> some View {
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

    private func seekIndex(for chunk: ZBWalkthroughChunk) -> Int? {
        guard let token = chunk.notation.split(separator: " ").first else { return nil }
        return controller.moves.firstIndex { $0.notation == String(token) }
    }

    private var completeBar: some View {
        HStack(spacing: 12) {
            Button(action: { incrementRep() }) {
                Label("Reps: \(repCount) (+1)", systemImage: "repeat")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)
            }

            Button(action: { toggleCompleted() }) {
                Label(
                    isCompleted ? "Mastered" : "Mark Mastered",
                    systemImage: isCompleted ? "checkmark.circle.fill" : "circle"
                )
                .font(.subheadline.weight(.bold))
                .frame(maxWidth: .infinity, minHeight: 46)
                .background(isCompleted ? Color.green : Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
        }
    }

    private func infoBox(title: String, icon: String, color: Color, text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(color)
            Text(text)
                .font(.subheadline)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private func toggleCompleted() {
        var set = completedSet
        if set.contains(lesson.id) {
            set.remove(lesson.id)
        } else {
            set.insert(lesson.id)
        }
        completedIDsRaw = LessonProgress.encodeIDs(set)
    }

    private func incrementRep() {
        var reps = LessonProgress.decodeReps(repsRaw)
        reps[lesson.id, default: 0] += 1
        repsRaw = LessonProgress.encodeReps(reps)
    }
}
