import Foundation
import CoreMotion
import Combine
import SwiftUI

/// Monitors device rotation around the vertical (yaw) axis and publishes
/// an opacity value that represents how much a privacy overlay should obscure content.
///
/// When the user rotates the device sideways (like showing the screen to someone beside them),
/// the manager detects the yaw angle change and increases `overlayOpacity` accordingly.
public final class GhostScreenManager: ObservableObject {

    @Published public private(set) var overlayOpacity: Double = 0.0

    private let motionManager = CMMotionManager()
    private let operationQueue = OperationQueue()
    private var configuration: GhostScreenConfiguration
    private var referenceYaw: Double?
    private var isMonitoring = false

    public init(configuration: GhostScreenConfiguration = .default) {
        self.configuration = configuration
        operationQueue.name = "com.ghostscreen.motion"
        operationQueue.maxConcurrentOperationCount = 1
    }

    deinit {
        stopMonitoring()
    }

    public func updateConfiguration(_ configuration: GhostScreenConfiguration) {
        self.configuration = configuration
    }

    public func startMonitoring() {
        guard !isMonitoring else { return }
        guard motionManager.isDeviceMotionAvailable else { return }

        isMonitoring = true
        referenceYaw = nil
        motionManager.deviceMotionUpdateInterval = configuration.motionUpdateInterval

        motionManager.startDeviceMotionUpdates(
            using: .xArbitraryZVertical,
            to: operationQueue
        ) { [weak self] motion, error in
            guard let self = self, let motion = motion, error == nil else { return }
            self.processMotion(motion)
        }
    }

    public func stopMonitoring() {
        guard isMonitoring else { return }
        motionManager.stopDeviceMotionUpdates()
        isMonitoring = false
        referenceYaw = nil

        DispatchQueue.main.async { [weak self] in
            self?.overlayOpacity = 0.0
        }
    }

    /// Resets the reference angle to the current device position.
    public func recalibrate() {
        referenceYaw = nil
    }

    // MARK: - Private

    private func processMotion(_ motion: CMDeviceMotion) {
        let yaw = motion.attitude.yaw
        let yawDegrees = yaw * 180.0 / .pi

        if referenceYaw == nil {
            referenceYaw = yawDegrees
        }

        guard let ref = referenceYaw else { return }

        var delta = abs(yawDegrees - ref)

        // Handle wrap-around at ±180°
        if delta > 180.0 {
            delta = 360.0 - delta
        }

        let activation = configuration.activationAngle
        let full = configuration.fullObscureAngle
        let maxOpacity = configuration.maxOpacity

        let newOpacity: Double
        if delta <= activation {
            newOpacity = 0.0
        } else if delta >= full {
            newOpacity = maxOpacity
        } else {
            let progress = (delta - activation) / (full - activation)
            newOpacity = progress * maxOpacity
        }

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if self.configuration.animated {
                withAnimation(.linear(duration: self.configuration.animationDuration)) {
                    self.overlayOpacity = newOpacity
                }
            } else {
                self.overlayOpacity = newOpacity
            }
        }
    }
}
