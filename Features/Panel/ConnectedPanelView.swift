import ComposableArchitecture
import SwiftUI

// MARK: - ConnectedPanelView

/// The panel while a headset is connected.
struct ConnectedPanelView: View {
    let store: StoreOf<ConnectedReducer>
    let selectedTab: PanelTab
    let rootStore: StoreOf<AppFeature>
    let onSelectTab: (PanelTab) -> Void

    @Environment(\.isPanelOnly)
    private var isPanelOnly

    var body: some View {
        VStack(spacing: 0) {
            header
            IconTabBar(
                tabs: PanelTab.allCases,
                selected: selectedTab,
                action: onSelectTab
            )
            .padding(.horizontal, PanelMetrics.padding)
            .padding(.bottom, 8)
            Divider().overlay(AppTheme.separator)
            content
            footer
        }
    }

    private var footer: some View {
        HStack(spacing: 8) {
            if !isPanelOnly {
                PanelFooterButton(
                    title: "PanelTab.window.title",
                    systemImage: "macwindow"
                ) {
                    rootStore.send(.openMainWindowRequested)
                }
            }
            Spacer(minLength: 0)
            PanelFooterButton(
                title: "PanelTab.quit.title",
                systemImage: "power"
            ) {
                NSApp.terminate(nil)
            }
        }
        .padding(.horizontal, PanelMetrics.padding)
        .padding(.top, 8)
        .padding(.bottom, PanelMetrics.padding)
    }

    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 8) {
                switch selectedTab {
                    case .sound:
                        AmbientView(
                            store: store.scope(state: \.ambient, action: \.ambient),
                            modeControl: .menu
                        )
                    case .equalizer:
                        if store.uiState.supportsEqualizer {
                            EqualizerView(store: store.scope(
                                state: \.equalizer,
                                action: \.equalizer
                            ))
                        } else {
                            UnsupportedPanelNotice(
                                title: "PanelTab.equalizer.title",
                                message: "PanelTab.unsupported.message"
                            )
                        }
                    case .audio:
                        if store.uiState.supportsDsee {
                            DseeView(store: store.scope(state: \.dsee, action: \.dsee))
                        } else {
                            UnsupportedPanelNotice(
                                title: "PanelTab.audio.title",
                                message: "PanelTab.unsupported.message"
                            )
                        }
                    case .settings:
                        VStack(spacing: 8) {
                            SettingsView(store: store.scope(state: \.settings, action: \.settings))
                            if !isPanelOnly {
                                AppSettingsCard(
                                    isMenuBarOnly: rootStore.state.menuBarOnly
                                ) { enabled in
                                    rootStore.send(.menuBarOnlyChanged(enabled))
                                }
                            }
                        }
                    case .device:
                        DevicePanelView(model: store.uiState.aboutModel)
                }
            }
            .frame(width: PanelMetrics.width - 2 * PanelMetrics.padding)
            .padding(.vertical, PanelMetrics.padding)
        }
        .frame(maxHeight: PanelMetrics.contentHeight(for: selectedTab))
    }

    private var header: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.uiState.deviceModel?.displayName ?? "")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)
                statusLine
            }
            Spacer(minLength: 4)
            Button(action: { store.send(.disconnectButtonTapped) }) {
                Image(systemName: "power")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Color.primary.opacity(0.06)))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Disconnect")
        }
        .padding(.horizontal, PanelMetrics.padding)
        .padding(.top, PanelMetrics.padding)
        .padding(.bottom, 8)
    }

    private var statusLine: some View {
        HStack(spacing: 5) {
            if store.uiState.hasDualBattery {
                Image(systemName: "battery.100")
                    .font(.system(size: 10))
                    .foregroundStyle(AppTheme.accent)
                Text(String(
                    format: String(
                        localized: "DeviceHeroView.batteryDual.value",
                        defaultValue: "L %@  R %@"
                    ),
                    store.uiState.batteryLeft.percentFormatted,
                    store.uiState.batteryRight.percentFormatted
                ))
                .font(.system(size: 11))
            } else if store.uiState.batteryLevel >= 0 {
                Text(store.uiState.batteryLevel.percentFormatted)
                    .font(.system(size: 11))
            } else {
                Circle().fill(AppTheme.accent).frame(width: 5, height: 5)
                Text("DeviceHeroView.status.connected")
                    .font(.system(size: 11))
            }
            if !store.uiState.codec.isEmpty {
                Text("·").foregroundStyle(AppTheme.tertiaryText)
                Text(store.uiState.codec)
                    .font(.system(size: 11, weight: .medium))
            }
        }
        .foregroundStyle(AppTheme.secondaryText)
    }
}

extension ConnectedPanelView {
    /// A preview constructor that wires the store through the app's state.
    init(tab: PanelTab) {
        let rootStore = Store(initialState: .previewConnected(), reducer: AppFeature.init)
        self.store = rootStore.scope(state: \.mainScreen.connected, action: \.mainScreen.connected)!
        self.selectedTab = tab
        self.rootStore = rootStore
        self.onSelectTab = { _ in }
    }
}

#Preview {
    ConnectedPanelView(tab: .sound)
}

#Preview("Equalizer") {
    ConnectedPanelView(tab: .equalizer)
}

#Preview("Settings") {
    ConnectedPanelView(tab: .settings)
}
