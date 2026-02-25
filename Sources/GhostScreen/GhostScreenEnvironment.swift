import SwiftUI

/// Environment key to allow sharing a single GhostScreenManager across a view hierarchy.
private struct GhostScreenManagerKey: EnvironmentKey {
    static let defaultValue: GhostScreenManager? = nil
}

public extension EnvironmentValues {
    var ghostScreenManager: GhostScreenManager? {
        get { self[GhostScreenManagerKey.self] }
        set { self[GhostScreenManagerKey.self] = newValue }
    }
}

public extension View {
    /// Injects a shared `GhostScreenManager` into the environment so that
    /// multiple `.ghostScreen()` modifiers can share the same motion data.
    ///
    /// Usage:
    /// ```swift
    /// @StateObject var manager = GhostScreenManager()
    ///
    /// var body: some View {
    ///     VStack {
    ///         SensitiveView1().ghostScreen()
    ///         SensitiveView2().ghostScreen()
    ///     }
    ///     .ghostScreenProvider(manager)
    /// }
    /// ```
    func ghostScreenProvider(_ manager: GhostScreenManager) -> some View {
        environment(\.ghostScreenManager, manager)
    }
}
