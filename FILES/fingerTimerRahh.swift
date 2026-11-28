import SwiftUI

struct FingerDrill: Identifiable, Hashable {
    let id: String
    let title: String
    let algorithm: String
    let focus: String
    let targetTPS: String
    let mask: CubeMaskMode

    var moves: [CubeMove] {
        AlgorithmParser.parse(algorithm)
    }

    static let all: [FingerDrill] = [
        FingerDrill(
            id: "sexy-flow",
            title: "Sexy Move Flow ×6",
            algorithm: "(R U R' U') (R U R' U') (R U R' U') (R U R' U') (R U R' U') (R U R' U')",
            focus: "Right wrist roll with alternating index flicks. Never regrip.",
            targetTPS: "9–13 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "reverse-sexy",
            title: "Reverse Sexy ×6",
            algorithm: "(U R U' R') (U R U' R') (U R U' R') (U R U' R') (U R U' R') (U R U' R')",
            focus: "Right index leads, right wrist opens, left index returns, wrist closes.",
            targetTPS: "8–12 TPS",
            mask: .f2l
        ),
        FingerDrill(
            id: "sledge-flow",
            title: "Sledgehammer Flow ×6",
            algorithm: "(R' F R F') (R' F R F') (R' F R F') (R' F R F') (R' F R F') (R' F R F')",
            focus: "Right thumb pushes F' upward on DFR without letting go.",
            targetTPS: "7–11 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "hedgeslammer-flow",
            title: "Hedgeslammer Flow ×6",
            algorithm: "(F R' F' R) (F R' F' R) (F R' F' R) (F R' F' R) (F R' F' R) (F R' F' R)",
            focus: "Right index pushes F, right thumb lifts F' on the way back.",
            targetTPS: "7–10 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "u2-double-flick",
            title: "U2 Double Flick ×6",
            algorithm: "(R U2 R' U2) (R U2 R' U2) (R U2 R' U2) (R U2 R' U2) (R U2 R' U2) (R U2 R' U2)",
            focus: "Right index then right middle on UBR for every U2.",
            targetTPS: "8–12 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "left-trigger",
            title: "Left Trigger ×6",
            algorithm: "(L' U' L U) (L' U' L U) (L' U' L U) (L' U' L U) (L' U' L U) (L' U' L U)",
            focus: "Left wrist and left index; no y rotation for left slots.",
            targetTPS: "7–11 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "m-slice-h",
            title: "M-Slice H Perm",
            algorithm: "M2 U M2 U2 M2 U M2",
            focus: "Ring then middle flick on BD for every M2.",
            targetTPS: "8–12 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "d-ring-a",
            title: "D-Ring A Perm",
            algorithm: "x (R' U R') D2 (R U' R') D2 R2 x'",
            focus: "Ring-finger D2 pushes while both thumbs hold the front.",
            targetTPS: "7–10 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "sune",
            title: "Sune Speed Run ×4",
            algorithm: "R U R' U R U2 R' R U R' U R U2 R' R U R' U R U2 R' R U R' U R U2 R'",
            focus: "Keep home grip through the U2 double flick every repetition.",
            targetTPS: "9–13 TPS",
            mask: .oll
        ),
        FingerDrill(
            id: "antisune",
            title: "Antisune Speed Run ×4",
            algorithm: "R U2 R' U' R U' R' R U2 R' U' R U' R' R U2 R' U' R U' R' R U2 R' U' R U' R'",
            focus: "Right wrist leads the U2, left index answers the U'.",
            targetTPS: "8–12 TPS",
            mask: .oll
        ),
        FingerDrill(
            id: "t-perm",
            title: "T Perm Speed Run",
            algorithm: "R U R' U' R' F R2 U' R' U' R U R' F'",
            focus: "Sexy Move into R2, then right thumb F' at the finish.",
            targetTPS: "8–12 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "wide-r-oll",
            title: "Wide R OLL Trigger ×4",
            algorithm: "r U R' U' r' F R F' r U R' U' r' F R F' r U R' U' r' F R F' r U R' U' r' F R F'",
            focus: "Wide r with the right wrist, then sledgehammer without a regrip.",
            targetTPS: "7–11 TPS",
            mask: .oll
        ),
        FingerDrill(
            id: "sledge-single",
            title: "Sledgehammer Single ×8",
            algorithm: "R' F R F' R' F R F' R' F R F' R' F R F' R' F R F' R' F R F' R' F R F' R' F R F'",
            focus: "Right thumb pushes F and lifts F'. Keep the wrist circular.",
            targetTPS: "8–12 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "hedge-single",
            title: "Hedgeslammer Single ×8",
            algorithm: "F R' F' R F R' F' R F R' F' R F R' F' R F R' F' R F R' F' R F R' F' R F R' F' R",
            focus: "Right index pushes F, right thumb lifts F', no cube rotation.",
            targetTPS: "8–11 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "left-anti-sune",
            title: "Left Antisune ×4",
            algorithm: "L' U' L U' L' U2 L L' U' L U' L' U2 L L' U' L U' L' U2 L L' U' L U' L' U2 L",
            focus: "Left wrist leads, right index handles U', no y rotation.",
            targetTPS: "7–10 TPS",
            mask: .oll
        ),
        FingerDrill(
            id: "headlight-setup",
            title: "Headlight Setup ×6",
            algorithm: "F R U R' U' F' F R U R' U' F' F R U R' U' F' F R U R' U' F' F R U R' U' F' F R U R' U' F'",
            focus: "Thumb-controlled F' after a crisp sexy move.",
            targetTPS: "8–12 TPS",
            mask: .oll
        ),
        FingerDrill(
            id: "u-perm-engine",
            title: "U Perm Engine ×3",
            algorithm: "M2 U M U2 M' U M2 M2 U M U2 M' U M2 M2 U M U2 M' U M2",
            focus: "Ring then middle on M, double flick on U2, thumbs anchored.",
            targetTPS: "8–11 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "jb-chain",
            title: "Jb Perm Chain ×3",
            algorithm: "R U R' F' R U R' U' R' F R2 U' R' R U R' F' R U R' U' R' F R2 U' R' R U R' F' R U R' U' R' F R2 U' R'",
            focus: "One home grip through the whole chain, thumb owns F'.",
            targetTPS: "8–11 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "r2-reload",
            title: "R2 Reload ×10",
            algorithm: "R2 U R2 U' R2 U R2 U' R2 U R2 U' R2 U R2 U' R2 U R2 U' R2 U R2 U'",
            focus: "Single wrist snap R2, no regrip before the next trigger.",
            targetTPS: "9–13 TPS",
            mask: .full
        ),
        FingerDrill(
            id: "split-chain",
            title: "Split Pair Chain ×6",
            algorithm: "U R U' R' U R U' R' U R U' R' U R U' R' U R U' R' U R U' R'",
            focus: "Track the corner through each split, close with R'.",
            targetTPS: "8–12 TPS",
            mask: .f2l
        ),
        FingerDrill(
            id: "rotation-free-left",
            title: "Rotation-Free Left ×10",
            algorithm: "L U L' U L U L' U L U L' U L U L' U L U L' U L U L' U L U L' U L U L' U",
            focus: "Left wrist mirrors R, right index handles U.",
            targetTPS: "8–11 TPS",
            mask: .full
        )
    ]
}

struct FingerTimerView: View {
    private enum Mode: String {
        case timer
        case hands
    }

    @StateObject private var controller = CubeSceneController()
    @AppStorage("fingerTimerBestRaw") private var bestRaw: String = "{}"
    @AppStorage("fingerTimerHistoryRaw") private var historyRaw: String = "{}"

    @State private var mode: Mode = .timer
    @State private var drill: FingerDrill = FingerDrill.all[0]
    @State private var step: Int = 0
    @State private var startDate: Date?
    @State private var elapsed: TimeInterval = 0
    @State private var lastTime: TimeInterval?
    @State private var timer = Timer.publish(every: 0.02, on: .main, in: .common).autoconnect()

    private var moves: [CubeMove] {
        drill.moves
    }

    private var currentMove: CubeMove? {
        step < moves.count ? moves[step] : nil
    }

    private var nextMove: CubeMove? {
        step + 1 < moves.count ? moves[step + 1] : nil
    }

    private var displayedTime: TimeInterval {
        startDate != nil ? elapsed : (lastTime ?? 0)
    }

    private var displayedTPS: Double {
        let count = startDate != nil ? step : moves.count
        guard displayedTime > 0 else { return 0 }
        return Double(count) / displayedTime
    }

    private var bestTime: TimeInterval? {
        Self.decodeTimes(bestRaw)[drill.id]
    }

    private var history: [TimeInterval] {
        Self.decodeHistory(historyRaw)[drill.id] ?? []
    }

    private var averageFive: TimeInterval? {
        let recent = Array(history.suffix(5))
        guard !recent.isEmpty else { return nil }
        return recent.reduce(0, +) / Double(recent.count)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Mode", selection: $mode) {
                        Text("Timer").tag(Mode.timer)
                        Text("Hand Lab").tag(Mode.hands)
                    }
                    .pickerStyle(.segmented)

                    if mode == .timer {
                        drillPickerCard
                        timerCard
                        cubeCard
                        coachingCard
                        actionCard
                        statsCard
                        historyCard
                    } else {
                        HandLabView()
                    }
                }
                .padding()
            }
            .navigationTitle("Finger & Hand Lab")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                controller.playbackSpeed = 3.0
                controller.configureSandbox(maskMode: drill.mask)
            }
            .onReceive(timer) { now in
                if let startDate {
                    elapsed = now.timeIntervalSince(startDate)
                }
            }
            .onDisappear {
                controller.stopPlayback()
            }
        }
        .navigationViewStyle(.stack)
    }

    private var drillPickerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Drill")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)

            Picker("Drill", selection: $drill) {
                ForEach(FingerDrill.all) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.menu)
            .onChange(of: drill) { _ in
                resetRun()
            }

            Text(drill.focus)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private var timerCard: some View {
        VStack(spacing: 6) {
            Text(formatTime(displayedTime))
                .font(.system(size: 52, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundColor(startDate == nil && lastTime != nil ? .green : .primary)

            HStack(spacing: 18) {
                Label(String(format: "%.1f TPS", displayedTPS), systemImage: "bolt.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.orange)
                Label("\(moves.count) moves", systemImage: "number")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                Label(drill.targetTPS, systemImage: "target")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.blue)
            }

            ProgressView(value: Double(step), total: Double(max(1, moves.count)))
                .tint(.accentColor)
            Text("\(step) / \(moves.count) moves")
                .font(.caption2.monospacedDigit())
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(18)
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
                .frame(height: 250)

            Button(action: { controller.resetCamera() }) {
                Label("Reset View", systemImage: "view.3d")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .cornerRadius(10)
            }
            .padding(12)

            VStack {
                Spacer()
                HStack {
                    Text("Drag to orbit · 3D cue follows the next move")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                    Spacer()
                }
                .padding(12)
            }
        }
        .frame(height: 250)
    }

    @ViewBuilder
    private var coachingCard: some View {
        if let move = currentMove {
            let advice = move.fingertrick
            HStack(alignment: .top, spacing: 12) {
                Text(move.notation)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 54, height: 54)
                    .background(TrainerTheme.handColor(advice.hand))
                    .cornerRadius(14)

                VStack(alignment: .leading, spacing: 3) {
                    Text("\(advice.hand.rawValue) · \(advice.finger.rawValue)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(TrainerTheme.handColor(advice.hand))
                    Text(advice.summary)
                        .font(.subheadline.weight(.semibold))
                    Text(advice.tip)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    if let nextMove {
                        Text("Then: \(nextMove.notation) · \(nextMove.fingertrick.summary)")
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
        } else {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Run complete")
                        .font(.subheadline.weight(.bold))
                    Text("Reset and hit it again to beat your best.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
        }
    }

    private var actionCard: some View {
        HStack(spacing: 10) {
            Button(action: { hitMove() }) {
                HStack {
                    Image(systemName: "hand.tap.fill")
                    Text(currentMove == nil ? "All Done" : "Hit \(currentMove!.notation)")
                        .font(.subheadline.weight(.bold))
                }
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(currentMove == nil ? Color.gray : Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .disabled(currentMove == nil || controller.isAnimating)

            Button(action: { resetRun() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title3)
                    .frame(width: 50, height: 50)
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(14)
            }
        }
    }

    private var statsCard: some View {
        HStack(spacing: 12) {
            statBlock(title: "Best", value: bestTime.map(formatTime) ?? "—", color: .green)
            statBlock(title: "Last", value: lastTime.map(formatTime) ?? "—", color: .blue)
            statBlock(title: "Avg 5", value: averageFive.map(formatTime) ?? "—", color: .purple)
        }
    }

    private func statBlock(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)
            Text(value)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(14)
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recent Runs")
                .font(.subheadline.weight(.semibold))

            if history.isEmpty {
                Text("Finish a run to log your first time.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(history.suffix(12).enumerated()), id: \.offset) { _, time in
                            Text(formatTime(time))
                                .font(.caption.monospacedDigit().weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(Color(.tertiarySystemBackground))
                                .cornerRadius(9)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }

    private func hitMove() {
        guard !controller.isAnimating, let move = currentMove else { return }
        if startDate == nil {
            startDate = Date()
            elapsed = 0
        }
        controller.applySandboxMove(move)
        step += 1

        if step >= moves.count, let startDate {
            let time = Date().timeIntervalSince(startDate)
            elapsed = time
            lastTime = time
            self.startDate = nil
            record(time)
        }
    }

    private func resetRun() {
        step = 0
        startDate = nil
        elapsed = 0
        lastTime = nil
        controller.configureSandbox(maskMode: drill.mask)
    }

    private func record(_ time: TimeInterval) {
        var bests = Self.decodeTimes(bestRaw)
        if bests[drill.id].map({ time < $0 }) ?? true {
            bests[drill.id] = time
            bestRaw = Self.encode(bests)
        }

        var allHistory = Self.decodeHistory(historyRaw)
        var runs = allHistory[drill.id] ?? []
        runs.append(time)
        allHistory[drill.id] = Array(runs.suffix(20))
        historyRaw = Self.encode(allHistory)
    }

    private func formatTime(_ time: TimeInterval) -> String {
        String(format: "%.2f", time)
    }

    private static func decodeTimes(_ raw: String) -> [String: Double] {
        guard let data = raw.data(using: .utf8),
              let value = try? JSONDecoder().decode([String: Double].self, from: data)
        else { return [:] }
        return value
    }

    private static func decodeHistory(_ raw: String) -> [String: [Double]] {
        guard let data = raw.data(using: .utf8),
              let value = try? JSONDecoder().decode([String: [Double]].self, from: data)
        else { return [:] }
        return value
    }

    private static func encode<T: Encodable>(_ value: T) -> String {
        guard let data = try? JSONEncoder().encode(value),
              let raw = String(data: data, encoding: .utf8)
        else { return "{}" }
        return raw
    }
}
