import AppKit
import Dependencies

// MARK: - AppActivationClient

/// What the app does with its own presence on the screen.
///
/// The app can live in the menu bar only - no Dock icon, no window until it is
/// asked for - or behave like an ordinary window app.
struct AppActivationClient: Sendable {
    /// Switches between the menu bar only mode and the ordinary window mode.
    var setMenuBarOnly: @Sendable @MainActor (Bool) -> Void
    /// Brings the main window to the front.
    var openMainWindow: @Sendable @MainActor () -> Void
}

// MARK: DependencyKey

extension AppActivationClient: DependencyKey {
    static var liveValue: Self {
        Self(
            setMenuBarOnly: { menuBarOnly in
                NSApp.setActivationPolicy(menuBarOnly ? .accessory : .regular)
                if menuBarOnly {
                    for window in NSApplication.shared.windows where window.canBecomeMain {
                        window.orderOut(nil)
                    }
                }
            },
            openMainWindow: {
                for window in NSApplication.shared.windows where window.canBecomeMain {
                    window.makeKeyAndOrderFront(nil)
                }
                NSApp.activate(ignoringOtherApps: true)
            }
        )
    }

    static var testValue: Self {
        Self(
            setMenuBarOnly: { _ in },
            openMainWindow: {}
        )
    }
}

extension DependencyValues {
    var appActivationClient: AppActivationClient {
        get { self[AppActivationClient.self] }
        set { self[AppActivationClient.self] = newValue }
    }
}
