import SwiftUI

/// Configuration for the ghost screen privacy overlay.
public struct GhostScreenConfiguration {
    /// Angle threshold in degrees beyond which the overlay starts appearing.
    /// Default is 15 degrees from center.
    public var activationAngle: Double

    /// Angle in degrees at which the overlay reaches full opacity.
    /// Default is 45 degrees from center.
    public var fullObscureAngle: Double

    /// The color used for the privacy overlay.
    public var overlayColor: Color

    /// Maximum opacity the overlay can reach (0.0 - 1.0).
    public var maxOpacity: Double

    /// CoreMotion update interval in seconds.
    public var motionUpdateInterval: TimeInterval

    /// Whether to animate opacity transitions.
    public var animated: Bool

    /// Animation duration for opacity changes.
    public var animationDuration: Double

    public init(
        activationAngle: Double = 15.0,
        fullObscureAngle: Double = 45.0,
        overlayColor: Color = .black,
        maxOpacity: Double = 0.95,
        motionUpdateInterval: TimeInterval = 1.0 / 30.0,
        animated: Bool = true,
        animationDuration: Double = 0.15
    ) {
        self.activationAngle = max(1.0, activationAngle)
        self.fullObscureAngle = max(activationAngle + 1.0, fullObscureAngle)
        self.overlayColor = overlayColor
        self.maxOpacity = min(1.0, max(0.0, maxOpacity))
        self.motionUpdateInterval = motionUpdateInterval
        self.animated = animated
        self.animationDuration = animationDuration
    }

    public static let `default` = GhostScreenConfiguration()
}
