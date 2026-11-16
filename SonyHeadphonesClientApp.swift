import ComposableArchitecture
import Foundation
import SwiftUI

@main struct SonyHeadphonesClientApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self)
    var appDelegate

    /// The app's single store, owned by the delegate so the status item and
    /// the window share it.
    private var store: StoreOf<AppFeature> { appDelegate.store }

    /// Xcode's preview host launches the app entry point. The one-time
    /// launch-at-login prompt cannot be presented in that host and crashes AppKit.
    private var isRunningInPreview: Bool {
        let environment = ProcessInfo.processInfo.environment
        return environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
            || environment["XCODE_RUNNING_FOR_PLAYGROUNDS"] == "1"
    }

    /// The window's connect button.
    ///
    /// It follows the connection: it connects a headset when there is none and
    /// disconnects the one that is there.
    @ViewBuilder
    private var connectionButton: some View {
        switch store.state.mainScreen {
            case .disconnected:
                Button {
                    store.send(.mainScreen(.disconnected(.connectButtonTapped)))
                } label: {
                    Label("DisconnectedView.connect", systemImage: "wave.3.right")
                }
                .help("DisconnectedView.connect")
            case .connected:
                Button {
                    store.send(.mainScreen(.connected(.disconnectButtonTapped)))
                } label: {
                    Label("Disconnect", systemImage: "power")
                }
                .help("Disconnect")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainScreenView(store: store.scope(state: \.mainScreen, action: \.mainScreen))
                .navigationTitle("SonyBridge")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        connectionButton
                    }
                }
                .task {
                    if !isRunningInPreview {
                        store.send(.launchAtLogin(.task))
                    }
                }
                .alert(
                    String(
                        localized: "LaunchAtLoginAlert.title",
                        defaultValue: "Launch at login?"
                    ),
                    isPresented: Binding(
                        get: { !isRunningInPreview && store.launchAtLogin.promptVisible },
                        set: { _ in }
                    )
                ) {
                    Button(String(
                        localized: "LaunchAtLoginAlert.allow",
                        defaultValue: "Allow"
                    )) {
                        store.send(.launchAtLogin(.allowTapped))
                    }
                    Button(
                        String(
                            localized: "LaunchAtLoginAlert.deny",
                            defaultValue: "Not Now"
                        ),
                        role: .cancel
                    ) {
                        store.send(.launchAtLogin(.denyTapped))
                    }
                } message: {
                    Text(String(
                        localized: "LaunchAtLoginAlert.message",
                        // swiftlint:disable:next line_length
                        defaultValue: "SonyHeadphonesClient can start automatically when you log in. You can change this anytime in System Settings."
                    ))
                }
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 440, height: 640)
        .defaultPosition(.center)
        .commands {
            HeadphonesCommands(
                connectClosure: { store.send(.mainScreen(.disconnected(.connectButtonTapped))) },
                disconnectClosure: { store.send(.mainScreen(.connected(.disconnectButtonTapped))) }
            )
        }
    }
}
