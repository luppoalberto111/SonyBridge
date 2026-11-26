import SwiftUI

/// Entry point for the standalone panel app.
///
/// `LSUIElement` keeps it out of the Dock and `Settings` gives SwiftUI a
/// scene without opening a window. The status item is the whole interface:
/// `PanelAppDelegate` owns it, and the panel holds every feature of the app.
@main struct PanelApp: App {
    @NSApplicationDelegateAdaptor(PanelAppDelegate.self)
    var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
