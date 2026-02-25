import SwiftUI

/// A SwiftUI modifier that applies a privacy overlay to a view.
/// The overlay darkens when the device is rotated sideways (around the vertical axis),
/// preventing side-viewers from seeing the content.
public struct GhostScreenModifier: ViewModifier {

    @Environment(\.ghostScreenManager) private var environmentManager
    @StateObject private var localManager: GhostScreenManager
    private let configuration: GhostScreenConfiguration

    private var activeManager: GhostScreenManager {
        environmentManager ?? localManager
    }

    public init(configuration: GhostScreenConfiguration = .default) {
        self.configuration = configuration
        _localManager = StateObject(wrappedValue: GhostScreenManager(configuration: configuration))
    }

    public func body(content: Content) -> some View {
        content
            .overlay(
                configuration.overlayColor
                    .opacity(activeManager.overlayOpacity)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            )
            .onAppear {
                activeManager.updateConfiguration(configuration)
                activeManager.startMonitoring()
            }
            .onDisappear {
                if environmentManager == nil {
                    localManager.stopMonitoring()
                }
            }
    }
}

// MARK: - View Extension

public extension View {

    /// Applies a privacy overlay that darkens this view when the device is rotated sideways.
    ///
    /// Usage:
    /// ```swift
    /// Text("Sensitive content")
    ///     .ghostScreen()
    /// ```
    ///
    /// With custom configuration:
    /// ```swift
    /// Text("Secret")
    ///     .ghostScreen(
    ///         configuration: GhostScreenConfiguration(
    ///             activationAngle: 20,
    ///             fullObscureAngle: 50,
    ///             overlayColor: .black,
    ///             maxOpacity: 1.0
    ///         )
    ///     )
    /// ```
    func ghostScreen(
        configuration: GhostScreenConfiguration = .default
    ) -> some View {
        modifier(GhostScreenModifier(configuration: configuration))
    }
}
