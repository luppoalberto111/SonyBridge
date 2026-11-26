import SwiftUI

// MARK: - PanelOnlyKey

private struct PanelOnlyKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Whether this app is the panel app, which has no window of its own.
    ///
    /// The panel app is a menu-bar app: the panel is its whole interface, so it
    /// offers neither the window nor the settings that belong to a window.
    var isPanelOnly: Bool {
        get { self[PanelOnlyKey.self] }
        set { self[PanelOnlyKey.self] = newValue }
    }
}
