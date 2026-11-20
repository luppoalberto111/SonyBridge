import Client
import ComposableArchitecture
import SwiftUI

// MARK: - DisconnectedPanelView

/// The panel while no headset is connected.
struct DisconnectedPanelView: View {
    let store: StoreOf<DisconnectedReducer>

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "headphones")
                .font(.system(size: 34, weight: .thin))
                .foregroundStyle(AppTheme.tertiaryText)
                .padding(.top, 18)
            Text("DisconnectedView.title")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(AppTheme.secondaryText)
            if let errorMessage = store.uiState.errorMessage {
                ErrorBanner(message: errorMessage)
                    .padding(.horizontal, PanelMetrics.padding)
            }
            if !store.devices.isEmpty {
                deviceList
            }
            PrimaryButton(
                title: store.uiState.connecting
                    ? "DisconnectedView.connecting"
                    : "DisconnectedView.connect",
                systemImage: "wave.3.right",
                isLoading: store.uiState.connecting
            ) {
                store.send(.connectButtonTapped)
            }
            .padding(.horizontal, PanelMetrics.padding)
        }
        .padding(.bottom, PanelMetrics.padding)
    }

    private var deviceList: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionTitle("DisconnectedView.devicesTitle")
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
            ForEach(store.devices) { device in
                Button(action: { store.send(.deviceTapped(device)) }) {
                    HStack {
                        Text(device.name)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AppTheme.primaryText)
                            .lineLimit(1)
                        Spacer(minLength: 6)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(AppTheme.tertiaryText)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(store.uiState.connecting)
            }
        }
        .padding(.horizontal, PanelMetrics.padding)
    }
}

#Preview("Idle") {
    DisconnectedPanelView(
        store: Store(initialState: .init(), reducer: DisconnectedReducer.init)
    )
}

#Preview("With devices") {
    DisconnectedPanelView(
        store: Store(
            initialState: DisconnectedReducer.State(
                devices: [
                    DiscoveredDevice(name: "WH-1000XM5", address: "AA:BB:CC:DD:EE:FF"),
                    DiscoveredDevice(name: "WF-1000XM5", address: "11:22:33:44:55:66")
                ]
            ),
            reducer: DisconnectedReducer.init
        )
    )
}
