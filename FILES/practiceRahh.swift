import SwiftUI

struct PracticeView: View {
    @StateObject private var controller = CubeSceneController()

    @AppStorage("practiceScrambleLength") private var scrambleLength: Int = 20
    @State private var scrambleNotation: String = ""
    @State private var moveHistory: [CubeMove] = []
    @State private var sessionStarted: Bool = false
    @State private var timerStart: Date?
    @State private var elapsed: TimeInterval = 0

    @State private var timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    private struct ModifierOption: Identifiable {
        let modifier: MoveModifier
        let label: String
        var id: MoveModifier { modifier }
    }

    private let faces: [CubeMoveBase] = [.U, .D, .L, .R, .F, .B]

    private let flipOptions: [ModifierOption] = [
        ModifierOption(modifier: .single, label: ""),
        ModifierOption(modifier: .prime, label: "′"),
        ModifierOption(modifier: .double, label: "2")
    ]

    private var isSolvedSession: Bool {
        sessionStarted && controller.logicalState.isSolved && timerStart == nil
    }

    private var timeText: String {
        let minutes = Int(elapsed) / 60
        let seconds = elapsed - Double(minutes * 60)
        return minutes > 0
            ? String(format: "%d:%05.2f", minutes, seconds)
            : String(format: "%.2f", seconds)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    cubeCard
                    statusCard
                    thinkingCard
                    coachingCard
                    scrambleCard
                    movePadCard
                    optionsCard
                }
                .padding()
            }
            .navigationTitle("Free Practice")
            .navigationBarTitleDisplayMode(.inline)
            .onReceive(timer) { now in
                if let start = timerStart {
                    elapsed = now.timeIntervalSince(start)
                }
            }
            .onReceive(controller.$logicalState) { state in
                if sessionStarted, state.isSolved, timerStart != nil {
                    timerStart = nil
                }
            }
            .onDisappear {
                controller.stopPlayback()
            }
        }
        .navigationViewStyle(.stack)
    }

    private var cubeCard: some View {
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
                .frame(height: 300)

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
            }
            .padding(12)

            if isSolvedSession {
                VStack {
                    Spacer()
                    Label("Solved in \(timeText)s", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Color.green.opacity(0.88))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.bottom, 44)
                }
            }
        }
        .frame(height: 300)
    }

    private var statusCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Solve Timer")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                Text(timeText)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("Cube State")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                Label(
                    controller.logicalState.isSolved ? "Solved" : "In progress",
                    systemImage: controller.logicalState.isSolved ? "checkmark.circle.fill" : "cube.fill"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundColor(controller.logicalState.isSolved ? .green : .orange)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var thinkingCard: some View {
        VStack(alignment: .leading, spacing: 7) {
            Label("Think like a solver", systemImage: "brain.head.profile")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.purple)
            Text("Cross: plan all four edges before the first turn.")
                .font(.caption)
                .foregroundColor(.secondary)
            Text("F2L: find one corner, pair its edge, track the next slot while inserting.")
                .font(.caption)
                .foregroundColor(.secondary)
            Text("Last layer: recognize the shape before you move, then execute without thinking.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.purple.opacity(0.10))
        .cornerRadius(16)
    }

    @ViewBuilder
    private var coachingCard: some View {
        if let move = controller.displayMoveForCoaching {
            let advice = move.fingertrick
            HStack(alignment: .top, spacing: 12) {
                Text(move.notation)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(TrainerTheme.handColor(advice.hand))
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 3) {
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
        }
    }

    private var scrambleCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Stepper("Scramble: \(scrambleLength)", value: $scrambleLength, in: 5...40)
                    .font(.subheadline.weight(.semibold))

                Button(action: scrambleCube) {
                    Label("Scramble", systemImage: "shuffle")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.borderedProminent)
                .disabled(controller.isAnimating)

                Button(action: resetCube) {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.bordered)
                .disabled(controller.isAnimating)
            }

            if scrambleNotation.isEmpty {
                Text("Tap Scramble for a random practice state.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                Text(scrambleNotation)
                    .font(.caption.monospaced())
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var movePadCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Turn the Cube")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button(action: undoMove) {
                    Label("Undo", systemImage: "arrow.uturn.backward")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .disabled(moveHistory.isEmpty || controller.isAnimating)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(faces, id: \.self) { face in
                    VStack(spacing: 6) {
                        Text(face.rawValue)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.secondary)
                        HStack(spacing: 6) {
                            ForEach(flipOptions) { option in
                                Button(action: {
                                    perform(CubeMove(base: face, modifier: option.modifier))
                                }) {
                                    Text(face.rawValue + option.label)
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .frame(maxWidth: .infinity, minHeight: 36)
                                        .background(Color(.tertiarySystemBackground))
                                        .cornerRadius(8)
                                }
                                .disabled(controller.isAnimating)
                            }
                        }
                    }
                    .padding(8)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var optionsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Learning Mask")
                .font(.subheadline.weight(.semibold))

            Picker("Mask", selection: $controller.maskMode) {
                ForEach(CubeMaskMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: controller.maskMode) { _ in
                controller.refreshAppearance()
            }

            Text("Muting pieces helps you focus on the cross, F2L slots, or top-layer orientation while you practice.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private func scrambleCube() {
        let moves = CubeState.generateScramble(length: scrambleLength)
        scrambleNotation = AlgorithmParser.format(moves)
        moveHistory = []
        sessionStarted = true
        timerStart = Date()
        elapsed = 0
        controller.applySandboxScramble(moves)
    }

    private func resetCube() {
        moveHistory = []
        scrambleNotation = ""
        sessionStarted = false
        timerStart = nil
        elapsed = 0
        controller.resetSandboxSolved()
    }

    private func perform(_ move: CubeMove) {
        moveHistory.append(move)
        sessionStarted = true
        if timerStart == nil {
            timerStart = Date()
        }
        controller.applySandboxMove(move)
    }

    private func undoMove() {
        guard let move = moveHistory.popLast() else { return }
        controller.applySandboxMove(move.inverted)
        guard sessionStarted else { return }
        if controller.logicalState.isSolved {
            timerStart = nil
        } else if timerStart == nil {
            timerStart = Date().addingTimeInterval(-elapsed)
        }
    }

}
