import Cocoa
import ComposableArchitecture

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    /// The app's single store.
    ///
    /// The window and the status panel are two views over this one store, so
    /// the headset is connected once and both surfaces show the same state.
    let store = Store(initialState: AppFeature.State()) {
        AppFeature()
    }

    private var statusItemController: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItemController = StatusItemController(store: store)

        // The app can live in the menu bar only, without a Dock icon and
        // without a window until it is asked for.
        if store.state.menuBarOnly {
            NSApplication.shared.setActivationPolicy(.accessory)
            return
        }

        NSApplication.shared.activate(ignoringOtherApps: true)
        DispatchQueue.main.async {
            for window in NSApplication.shared.windows where window.canBecomeMain {
                window.makeKeyAndOrderFront(nil)
            }
        }
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        if flag {
            return false
        }
        sender.windows.first(where: \.canBecomeMain)?.makeKeyAndOrderFront(self)

        return true
    }
}
