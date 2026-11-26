import Cocoa
import ComposableArchitecture

/// The panel app's delegate: it owns the store and the status item.
///
/// The panel app is a menu-bar app, so it never opens a window and never
/// activates itself. The status item is created as soon as the app has
/// finished launching.
@MainActor final class PanelAppDelegate: NSObject, NSApplicationDelegate {
    /// The app's single store.
    ///
    /// The panel is a view over this store, so it connects to the headset on
    /// its own — the window app does not have to be running.
    let store = Store(initialState: AppFeature.State()) {
        AppFeature()
    }

    private var statusItemController: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItemController = StatusItemController(store: store, isPanelOnly: true)
    }
}
