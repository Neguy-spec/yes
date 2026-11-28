import Combine
import CoreMotion
import Foundation

final class ShakeUnlockMonitor: ObservableObject {
    @Published private(set) var progress: Double = 0
    @Published private(set) var isUnlocked: Bool = false

    private let manager = CMMotionManager()
    private let requiredSeconds: TimeInterval = 10
    private let lowPass: Double = 0.18
    private let activeThreshold: Double = 0.34
    private let gapLimit: TimeInterval = 0.45

    private var gravityX: Double = 0
    private var gravityY: Double = 0
    private var gravityZ: Double = 0
    private var hasBaseline = false
    private var activeStart: Date?
    private var lastActive: Date?

    func start() {
        if UserDefaults.standard.bool(forKey: "chessUnlocked") {
            isUnlocked = true
            progress = 1
            return
        }
        guard CMMotionManager.isAccelerometerAvailable else { return }
        guard !manager.isAccelerometerActive else { return }
        manager.accelerometerUpdateInterval = 0.05
        manager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let data else { return }
            self?.ingest(data.acceleration)
        }
    }

    func stop() {
        manager.stopAccelerometerUpdates()
    }

    private func ingest(_ acceleration: CMAcceleration) {
        guard !isUnlocked else { return }

        if !hasBaseline {
            gravityX = acceleration.x
            gravityY = acceleration.y
            gravityZ = acceleration.z
            hasBaseline = true
            return
        }

        gravityX = gravityX * (1 - lowPass) + acceleration.x * lowPass
        gravityY = gravityY * (1 - lowPass) + acceleration.y * lowPass
        gravityZ = gravityZ * (1 - lowPass) + acceleration.z * lowPass

        let userX = acceleration.x - gravityX
        let userY = acceleration.y - gravityY
        let userZ = acceleration.z - gravityZ
        let intensity = sqrt(userX * userX + userY * userY + userZ * userZ)
        let now = Date()

        guard intensity >= activeThreshold else {
            if let lastActive, now.timeIntervalSince(lastActive) > gapLimit {
                activeStart = nil
                self.lastActive = nil
                progress = 0
            }
            return
        }

        if activeStart == nil {
            activeStart = now
        }
        lastActive = now
        let held = now.timeIntervalSince(activeStart!)
        progress = min(1, held / requiredSeconds)

        if progress >= 1 {
            UserDefaults.standard.set(true, forKey: "chessUnlocked")
            isUnlocked = true
            stop()
        }
    }
}
