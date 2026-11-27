import Combine
import SceneKit
import SwiftUI
import UIKit

/// Coordinates playback, scrubbing, fingertrick overlays, and SceneKit synchronization.
@MainActor
final class CubeSceneController: ObservableObject {
    @Published var moves: [CubeMove] = []
    @Published var setupMoves: [CubeMove] = []
    @Published var currentStep: Int = 0
    @Published var isPlaying: Bool = false
    @Published var isAnimating: Bool = false
    @Published var playbackSpeed: Double = 1.0
    @Published var maskMode: CubeMaskMode = .full
    @Published var yellowOnTop: Bool = true
    @Published var showFingerIndicator: Bool = true
    @Published var lastManualMove: CubeMove? = nil
    @Published private(set) var logicalState: CubeState = CubeState(yellowOnTop: true)

    weak var coordinator: Cube3DView.Coordinator?
    private var playTimer: Timer?

    var activeMove: CubeMove? {
        guard currentStep >= 0, currentStep < moves.count else { return nil }
        return moves[currentStep]
    }

    var displayMoveForCoaching: CubeMove? {
        activeMove ?? lastManualMove
    }

    var isFinished: Bool {
        !moves.isEmpty && currentStep >= moves.count
    }

    func loadLesson(_ lesson: CubeLesson) {
        stopPlayback()
        moves = lesson.moves
        setupMoves = lesson.setupMoves
        maskMode = lesson.maskMode
        yellowOnTop = true
        lastManualMove = nil
        seek(to: 0)
    }

    func configureSandbox(yellowOnTop: Bool = true, maskMode: CubeMaskMode = .full) {
        stopPlayback()
        moves = []
        setupMoves = []
        currentStep = 0
        lastManualMove = nil
        self.yellowOnTop = yellowOnTop
        self.maskMode = maskMode
        rebuildVisualState(movesToApply: [])
    }

    func togglePlay() {
        if isPlaying {
            stopPlayback()
        } else {
            if isFinished {
                seek(to: 0)
            }
            isPlaying = true
            scheduleNextPlaybackStep()
        }
    }

    func stopPlayback() {
        isPlaying = false
        playTimer?.invalidate()
        playTimer = nil
    }

    func stepForward() {
        guard !isAnimating, currentStep < moves.count else { return }
        let move = moves[currentStep]
        currentStep += 1
        logicalState.apply(move)
        animateMove(move) { [weak self] in
            guard let self else { return }
            self.coordinator?.updateFingerIndicator(for: self.activeMove, visible: self.showFingerIndicator)
            if self.isPlaying {
                if self.currentStep >= self.moves.count {
                    self.stopPlayback()
                } else {
                    self.scheduleNextPlaybackStep()
                }
            }
        }
    }

    func stepBackward() {
        stopPlayback()
        guard !isAnimating, currentStep > 0 else { return }
        let move = moves[currentStep - 1]
        currentStep -= 1
        let inv = move.inverted
        logicalState.apply(inv)
        animateMove(inv) { [weak self] in
            guard let self else { return }
            self.coordinator?.updateFingerIndicator(for: self.activeMove, visible: self.showFingerIndicator)
        }
    }

    func seek(to step: Int) {
        stopPlayback()
        let clamped = max(0, min(step, moves.count))
        currentStep = clamped
        let combined = setupMoves + Array(moves.prefix(clamped))
        rebuildVisualState(movesToApply: combined)
    }

    func applySandboxMove(_ move: CubeMove) {
        stopPlayback()
        guard !isAnimating else { return }
        lastManualMove = move
        logicalState.apply(move)
        animateMove(move) { [weak self] in
            guard let self else { return }
            self.coordinator?.updateFingerIndicator(for: self.lastManualMove, visible: self.showFingerIndicator)
        }
    }

    func applySandboxScramble(_ scrambleMoves: [CubeMove]) {
        stopPlayback()
        lastManualMove = nil
        moves = []
        setupMoves = scrambleMoves
        currentStep = 0
        rebuildVisualState(movesToApply: scrambleMoves)
    }

    func resetSandboxSolved() {
        stopPlayback()
        lastManualMove = nil
        moves = []
        setupMoves = []
        currentStep = 0
        rebuildVisualState(movesToApply: [])
    }

    func refreshAppearance() {
        coordinator?.applyColors(mask: maskMode, yellowOnTop: yellowOnTop)
        coordinator?.updateFingerIndicator(for: displayMoveForCoaching, visible: showFingerIndicator)
    }

    func resetCamera() {
        coordinator?.resetCamera()
    }

    private func scheduleNextPlaybackStep() {
        playTimer?.invalidate()
        guard isPlaying, currentStep < moves.count else {
            stopPlayback()
            return
        }
        let delay = max(0.08, 0.18 / playbackSpeed)
        playTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isPlaying else { return }
                self.stepForward()
            }
        }
    }

    private func animateMove(_ move: CubeMove, completion: @escaping () -> Void) {
        guard let coordinator else {
            completion()
            return
        }
        isAnimating = true
        let baseDuration = move.modifier == .double ? 0.36 : 0.25
        let duration = max(0.10, baseDuration / playbackSpeed)
        coordinator.animate(move: move, duration: duration) { [weak self] in
            Task { @MainActor [weak self] in
                self?.isAnimating = false
                completion()
            }
        }
    }

    private func rebuildVisualState(movesToApply: [CubeMove]) {
        var state = CubeState(yellowOnTop: yellowOnTop)
        state.apply(movesToApply)
        logicalState = state
        isAnimating = false
        coordinator?.rebuildCube(
            applying: movesToApply,
            mask: maskMode,
            yellowOnTop: yellowOnTop,
            activeMove: displayMoveForCoaching,
            showIndicator: showFingerIndicator
        )
    }
}

/// Interactive SceneKit 3D Rubik's Cube View supporting orbit gestures, smooth turns, and 3D fingertrick cues.
struct Cube3DView: UIViewRepresentable {
    @ObservedObject var controller: CubeSceneController

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = .clear
        scnView.antialiasingMode = .multisampling4X
        scnView.allowsCameraControl = true
        scnView.autoenablesDefaultLighting = false
        scnView.rendersContinuously = false

        let scene = context.coordinator.setupScene()
        scnView.scene = scene
        scnView.pointOfView = context.coordinator.cameraNode
        context.coordinator.scnView = scnView
        controller.coordinator = context.coordinator

        let combined = controller.setupMoves + Array(controller.moves.prefix(controller.currentStep))
        context.coordinator.rebuildCube(
            applying: combined,
            mask: controller.maskMode,
            yellowOnTop: controller.yellowOnTop,
            activeMove: controller.displayMoveForCoaching,
            showIndicator: controller.showFingerIndicator
        )
        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        controller.coordinator = context.coordinator
        context.coordinator.applyColors(mask: controller.maskMode, yellowOnTop: controller.yellowOnTop)
        context.coordinator.updateFingerIndicator(
            for: controller.displayMoveForCoaching,
            visible: controller.showFingerIndicator
        )
    }

    @MainActor
    final class Coordinator {
        unowned let controller: CubeSceneController
        weak var scnView: SCNView?

        let scene = SCNScene()
        let cubeRootNode = SCNNode()
        let cameraNode = SCNNode()
        let indicatorNode = SCNNode()

        private var cubieNodes: [GridPoint: SCNNode] = [:]
        private var stickerMaterials: [(home: GridPoint, face: CubieFace, baseColor: StickerColor, material: SCNMaterial)] = []

        private let cubieSpacing: Float = 1.03
        private let cubieSize: CGFloat = 0.96
        private var activePivot: SCNNode?

        init(controller: CubeSceneController) {
            self.controller = controller
        }

        func setupScene() -> SCNScene {
            scene.rootNode.addChildNode(cubeRootNode)

            let camera = SCNCamera()
            camera.fieldOfView = 38
            camera.zNear = 0.1
            camera.zFar = 100
            cameraNode.camera = camera
            resetCameraImmediate()
            scene.rootNode.addChildNode(cameraNode)

            // Balanced 3-point lighting so dark plastic and all 6 sticker faces read crisply.
            let keyLight = SCNLight()
            keyLight.type = .directional
            keyLight.intensity = 900
            let keyNode = SCNNode()
            keyNode.light = keyLight
            keyNode.position = SCNVector3(5, 8, 7)
            keyNode.look(at: SCNVector3Zero)
            scene.rootNode.addChildNode(keyNode)

            let fillLight = SCNLight()
            fillLight.type = .directional
            fillLight.intensity = 450
            let fillNode = SCNNode()
            fillNode.light = fillLight
            fillNode.position = SCNVector3(-6, -4, 5)
            fillNode.look(at: SCNVector3Zero)
            scene.rootNode.addChildNode(fillNode)

            let backLight = SCNLight()
            backLight.type = .directional
            backLight.intensity = 350
            let backNode = SCNNode()
            backNode.light = backLight
            backNode.position = SCNVector3(0, 4, -8)
            backNode.look(at: SCNVector3Zero)
            scene.rootNode.addChildNode(backNode)

            let ambientLight = SCNLight()
            ambientLight.type = .ambient
            ambientLight.intensity = 480
            let ambientNode = SCNNode()
            ambientNode.light = ambientLight
            scene.rootNode.addChildNode(ambientNode)

            buildIndicatorGeometry()
            indicatorNode.isHidden = true
            scene.rootNode.addChildNode(indicatorNode)

            return scene
        }

        func resetCamera() {
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.35
            resetCameraImmediate()
            scnView?.defaultCameraController.target = SCNVector3Zero
            SCNTransaction.commit()
        }

        private func resetCameraImmediate() {
            cameraNode.position = SCNVector3(4.2, 3.8, 5.4)
            cameraNode.look(at: SCNVector3Zero)
        }

        func rebuildCube(
            applying moves: [CubeMove],
            mask: CubeMaskMode,
            yellowOnTop: Bool,
            activeMove: CubeMove?,
            showIndicator: Bool
        ) {
            activePivot?.removeAllActions()
            activePivot?.removeFromParentNode()
            activePivot = nil

            cubeRootNode.childNodes.forEach { $0.removeFromParentNode() }
            cubieNodes.removeAll()
            stickerMaterials.removeAll()

            let plasticMaterial = SCNMaterial()
            plasticMaterial.diffuse.contents = UIColor(red: 0.10, green: 0.11, blue: 0.13, alpha: 1.0)
            plasticMaterial.roughness.contents = 0.45

            let initialState = CubeState(yellowOnTop: yellowOnTop)

            for cubie in initialState.cubies {
                let node = SCNNode()
                let box = SCNBox(width: cubieSize, height: cubieSize, length: cubieSize, chamferRadius: 0.085)
                box.materials = [plasticMaterial]
                let bodyNode = SCNNode(geometry: box)
                node.addChildNode(bodyNode)

                for (face, color) in cubie.stickers {
                    let mat = SCNMaterial()
                    mat.lightingModel = .physicallyBased
                    mat.roughness.contents = 0.25
                    mat.diffuse.contents = uiColor(for: color)

                    let stickerGeom = stickerGeometry(for: face)
                    stickerGeom.materials = [mat]
                    let stickerNode = SCNNode(geometry: stickerGeom)
                    stickerNode.position = stickerOffset(for: face)
                    node.addChildNode(stickerNode)
                    stickerMaterials.append((home: cubie.home, face: face, baseColor: color, material: mat))
                }

                node.simdPosition = SIMD3<Float>(
                    Float(cubie.home.x) * cubieSpacing,
                    Float(cubie.home.y) * cubieSpacing,
                    Float(cubie.home.z) * cubieSpacing
                )
                cubeRootNode.addChildNode(node)
                cubieNodes[cubie.home] = node
            }

            // Apply initial moves mathematically without animation.
            for move in moves {
                applyImmediate(move: move)
            }

            applyColors(mask: mask, yellowOnTop: yellowOnTop)
            updateFingerIndicator(for: activeMove, visible: showIndicator)
        }

        func applyColors(mask: CubeMaskMode, yellowOnTop: Bool) {
            for item in stickerMaterials {
                let resolved = CubeState.displayColor(
                    for: item.baseColor,
                    home: item.home,
                    localFace: item.face,
                    mask: mask,
                    yellowOnTop: yellowOnTop
                )
                item.material.diffuse.contents = uiColor(for: resolved)
            }
        }

        func animate(move: CubeMove, duration: TimeInterval, completion: @escaping () -> Void) {
            let matching = cubieNodes.values.filter { isNode($0, inLayerFor: move) }
            guard !matching.isEmpty else {
                completion()
                return
            }

            let pivot = SCNNode()
            cubeRootNode.addChildNode(pivot)
            activePivot = pivot

            for node in matching {
                let savedTransform = node.simdTransform
                node.removeFromParentNode()
                pivot.addChildNode(node)
                node.simdTransform = savedTransform
            }

            let axisVec = axisVector(for: move.base.axis)
            let action = SCNAction.rotate(by: CGFloat(move.angleRadians), around: axisVec, duration: duration)
            action.timingMode = .easeInEaseOut

            pivot.runAction(action) { [weak self] in
                DispatchQueue.main.async {
                    guard let self else {
                        completion()
                        return
                    }
                    let rotQuat = simd_quatf(
                        angle: Float(move.angleRadians),
                        axis: SIMD3<Float>(axisVec.x, axisVec.y, axisVec.z)
                    )
                    let rotMat = simd_float4x4(rotQuat)
                    for node in matching {
                        let newWorld = rotMat * node.simdTransform
                        node.removeFromParentNode()
                        self.cubeRootNode.addChildNode(node)
                        node.simdTransform = self.snappedTransform(newWorld)
                    }
                    pivot.removeFromParentNode()
                    if self.activePivot === pivot {
                        self.activePivot = nil
                    }
                    completion()
                }
            }
        }

        func updateFingerIndicator(for move: CubeMove?, visible: Bool) {
            guard visible, let move, let spec = move.fingertrick.indicator else {
                indicatorNode.isHidden = true
                return
            }

            indicatorNode.isHidden = false
            indicatorNode.removeAllActions()

            let cx = Float(spec.cubieX) * cubieSpacing
            let cy = Float(spec.cubieY) * cubieSpacing
            let cz = Float(spec.cubieZ) * cubieSpacing

            let normal = SIMD3<Float>(Float(spec.faceNormalX), Float(spec.faceNormalY), Float(spec.faceNormalZ))
            let pushDir = SIMD3<Float>(Float(spec.pushDirX), Float(spec.pushDirY), Float(spec.pushDirZ))

            let basePos = SIMD3<Float>(cx, cy, cz) + normal * 0.68
            indicatorNode.simdPosition = basePos
            indicatorNode.simdOrientation = Self.quatFromUp(to: pushDir)

            let delta = SCNVector3(pushDir.x * 0.16, pushDir.y * 0.16, pushDir.z * 0.16)
            let pulseOut = SCNAction.move(by: delta, duration: 0.42)
            pulseOut.timingMode = .easeInEaseOut
            let pulseBack = SCNAction.move(by: SCNVector3(-delta.x, -delta.y, -delta.z), duration: 0.42)
            pulseBack.timingMode = .easeInEaseOut
            indicatorNode.runAction(SCNAction.repeatForever(SCNAction.sequence([pulseOut, pulseBack])))
        }

        // MARK: - Private Helpers

        private func applyImmediate(move: CubeMove) {
            let axisVec = axisVector(for: move.base.axis)
            let rotQuat = simd_quatf(
                angle: Float(move.angleRadians),
                axis: SIMD3<Float>(axisVec.x, axisVec.y, axisVec.z)
            )
            let rotMat = simd_float4x4(rotQuat)
            for node in cubieNodes.values where isNode(node, inLayerFor: move) {
                node.simdTransform = snappedTransform(rotMat * node.simdTransform)
            }
        }

        private func isNode(_ node: SCNNode, inLayerFor move: CubeMove) -> Bool {
            let pos = node.simdPosition
            let coord: Int
            switch move.base.axis {
            case .x: coord = Int(round(pos.x / cubieSpacing))
            case .y: coord = Int(round(pos.y / cubieSpacing))
            case .z: coord = Int(round(pos.z / cubieSpacing))
            }
            return move.base.matchesLayer(coord)
        }

        private func snappedTransform(_ m: simd_float4x4) -> simd_float4x4 {
            var out = m
            // Snap 3x3 orthogonal rotation basis to {-1, 0, 1} so drift can never accumulate.
            for col in 0..<3 {
                out[col].x = round(out[col].x)
                out[col].y = round(out[col].y)
                out[col].z = round(out[col].z)
                out[col].w = 0
            }
            out[3].x = round(out[3].x / cubieSpacing) * cubieSpacing
            out[3].y = round(out[3].y / cubieSpacing) * cubieSpacing
            out[3].z = round(out[3].z / cubieSpacing) * cubieSpacing
            out[3].w = 1
            return out
        }

        private func axisVector(for axis: CubeAxis) -> SCNVector3 {
            switch axis {
            case .x: return SCNVector3(1, 0, 0)
            case .y: return SCNVector3(0, 1, 0)
            case .z: return SCNVector3(0, 0, 1)
            }
        }

        private func buildIndicatorGeometry() {
            let glowMat = SCNMaterial()
            glowMat.diffuse.contents = UIColor.systemTeal
            glowMat.emission.contents = UIColor(red: 0.0, green: 0.88, blue: 0.96, alpha: 1.0)

            let sphere = SCNSphere(radius: 0.11)
            sphere.materials = [glowMat]
            let tipAnchor = SCNNode(geometry: sphere)
            tipAnchor.position = SCNVector3(0, -0.14, 0)
            indicatorNode.addChildNode(tipAnchor)

            let shaft = SCNCylinder(radius: 0.045, height: 0.34)
            shaft.materials = [glowMat]
            let shaftNode = SCNNode(geometry: shaft)
            shaftNode.position = SCNVector3(0, 0.06, 0)
            indicatorNode.addChildNode(shaftNode)

            let cone = SCNCone(topRadius: 0, bottomRadius: 0.11, height: 0.20)
            cone.materials = [glowMat]
            let coneNode = SCNNode(geometry: cone)
            coneNode.position = SCNVector3(0, 0.31, 0)
            indicatorNode.addChildNode(coneNode)
        }

        private static func quatFromUp(to dir: SIMD3<Float>) -> simd_quatf {
            let len = simd_length(dir)
            guard len > 0.0001 else {
                return simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
            }
            let up = SIMD3<Float>(0, 1, 0)
            let n = dir / len
            let dot = simd_dot(up, n)
            if dot < -0.9999 {
                return simd_quatf(angle: .pi, axis: SIMD3<Float>(1, 0, 0))
            } else if dot > 0.9999 {
                return simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
            }
            return simd_quatf(from: up, to: n)
        }

        private func stickerGeometry(for face: CubieFace) -> SCNBox {
            let span: CGFloat = 0.80
            let thick: CGFloat = 0.024
            switch face {
            case .up, .down:
                return SCNBox(width: span, height: thick, length: span, chamferRadius: 0.01)
            case .front, .back:
                return SCNBox(width: span, height: span, length: thick, chamferRadius: 0.01)
            case .right, .left:
                return SCNBox(width: thick, height: span, length: span, chamferRadius: 0.01)
            }
        }

        private func stickerOffset(for face: CubieFace) -> SCNVector3 {
            let d: Float = 0.482
            switch face {
            case .up: return SCNVector3(0, d, 0)
            case .down: return SCNVector3(0, -d, 0)
            case .front: return SCNVector3(0, 0, d)
            case .back: return SCNVector3(0, 0, -d)
            case .right: return SCNVector3(d, 0, 0)
            case .left: return SCNVector3(-d, 0, 0)
            }
        }

        private func uiColor(for color: StickerColor) -> UIColor {
            switch color {
            case .white: return UIColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1.0)
            case .yellow: return UIColor(red: 1.00, green: 0.84, blue: 0.05, alpha: 1.0)
            case .green: return UIColor(red: 0.08, green: 0.72, blue: 0.34, alpha: 1.0)
            case .blue: return UIColor(red: 0.09, green: 0.42, blue: 0.92, alpha: 1.0)
            case .red: return UIColor(red: 0.88, green: 0.16, blue: 0.18, alpha: 1.0)
            case .orange: return UIColor(red: 1.00, green: 0.46, blue: 0.05, alpha: 1.0)
            case .masked: return UIColor(red: 0.30, green: 0.32, blue: 0.36, alpha: 1.0)
            }
        }
    }
}
