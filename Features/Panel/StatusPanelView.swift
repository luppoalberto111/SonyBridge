import Client
import ComposableArchitecture
import SwiftUI

// MARK: - StatusPanelView

/// The content of the status panel.
///
/// The panel is a view over the app's own store, so it shows exactly what the
/// window shows and controls exactly what the window controls.
struct StatusPanelView: View {
    let store: StoreOf<AppFeature>

    /// The root store, so the panel's own state can be changed from below.
    private var rootStore: StoreOf<AppFeature> { store }

    var body: some View {
        VStack(spacing: 0) {
            switch store.state.mainScreen {
                case .disconnected:
                    if let store = store.scope(
                        state: \.mainScreen.disconnected,
                        action: \.mainScreen.disconnected
                    ) {
                        DisconnectedPanelView(store: store)
                    }
                case .connected:
                    if let store = store.scope(
                        state: \.mainScreen.connected,
                        action: \.mainScreen.connected
                    ) {
                        ConnectedPanelView(
                            store: store,
                            selectedTab: rootStore.state.panel.selectedTab,
                            rootStore: rootStore
                        ) { tab in
                            rootStore.send(.panel(.tabSelected(tab)))
                        }
                    }
            }
        }
        .frame(width: PanelMetrics.width)
        .environment(\.cardStyle, .glass)
        .background(PanelSurface())
    }
}

// MARK: - Previews

extension AppFeature.State {
    /// A connected app state, for previews and tests.
    static func previewConnected(tab: PanelTab = .sound) -> Self {
        Self(
            mainScreen: .connected(
                ConnectedReducer.State(
                    headphones: SonyHeadphones(
                        connected: true,
                        deviceModel: .left(.wh1000Xm5),
                        batteryLevel: 80,
                        codec: "LDAC",
                        hasAdaptiveVolume: true
                    ),
                    showAbout: false
                )
            ),
            panel: StatusPanelFeature.State(selectedTab: tab)
        )
    }

    /// A disconnected app state with a paired headset listed, for previews.
    static func previewDisconnected(devices: [DiscoveredDevice] = []) -> Self {
        Self(mainScreen: .disconnected(DisconnectedReducer.State(devices: devices)))
    }
}

#Preview("Sound") {
    StatusPanelView(
        store: Store(initialState: .previewConnected(), reducer: AppFeature.init)
    )
}

#Preview("Device") {
    StatusPanelView(
        store: Store(
            initialState: .previewConnected(tab: .device),
            reducer: AppFeature.init
        )
    )
}

#Preview("Disconnected") {
    StatusPanelView(
        store: Store(
            initialState: .previewDisconnected(
                devices: [DiscoveredDevice(name: "WH-1000XM5", address: "AA:BB:CC:DD:EE:FF")]
            ),
            reducer: AppFeature.init
        )
    )
}
