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

// MARK: - ConnectedPanelView

/// The panel while a headset is connected.
struct ConnectedPanelView: View {
    let store: StoreOf<ConnectedReducer>
    let selectedTab: PanelTab
    let rootStore: StoreOf<AppFeature>
    let onSelectTab: (PanelTab) -> Void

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
            PanelFooterButton(
                title: "PanelTab.window.title",
                systemImage: "macwindow"
            ) {
                rootStore.send(.openMainWindowRequested)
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
                            AppSettingsCard(
                                isMenuBarOnly: rootStore.state.menuBarOnly
                            ) { enabled in
                                rootStore.send(.menuBarOnlyChanged(enabled))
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

// MARK: - DevicePanelView

/// The device details, the way macOS lists them.
struct DevicePanelView: View {
    let model: AboutView.Model

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionTitle("PanelTab.device.title")
                .padding(.bottom, 6)
            StatRow(
                label: "AboutView.row.status",
                value: model.connected
                    ? String(localized: "AboutView.status.connected", defaultValue: "Connected")
                    : String(
                        localized: "AboutView.status.disconnected",
                        defaultValue: "Disconnected"
                    )
            )
            if model.hasDualBattery {
                StatRow(
                    label: "AboutView.row.batteryDual",
                    value: String(
                        format: String(
                            localized: "AboutView.batteryDual.value",
                            defaultValue: "%@ / %@"
                        ),
                        model.batteryLeft.percentFormatted,
                        model.batteryRight.percentFormatted
                    )
                )
                if model.batteryCase >= 0 {
                    StatRow(
                        label: "AboutView.row.batteryCase",
                        value: model.batteryCase.percentFormatted
                    )
                }
            } else if model.batteryLevel >= 0 {
                StatRow(
                    label: "AboutView.row.batterySingle",
                    value: model.batteryLevel.percentFormatted
                )
            }
            if !model.codec.isEmpty {
                StatRow(label: "AboutView.row.codec", value: model.codec)
            }
            if !model.firmware.isEmpty {
                StatRow(label: "AboutView.row.firmware", value: model.firmware)
            }
            if !model.protocolVersion.isEmpty {
                StatRow(label: "AboutView.row.protocol", value: model.protocolVersion)
            }
            if !model.deviceMac.isEmpty {
                StatRow(label: "AboutView.row.bluetooth", value: model.deviceMac)
            }
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

// MARK: - UnsupportedPanelNotice

/// Stands in for a section the headset does not have.
struct UnsupportedPanelNotice: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(AppTheme.secondaryText)
            Text(message)
                .font(.system(size: 11))
                .foregroundStyle(AppTheme.tertiaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 12)
        .cardSurface()
    }
}

// MARK: - PanelFooterButton

/// A small button in the panel's footer.
struct PanelFooterButton: View {
    let title: LocalizedStringKey
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 11, weight: .medium))
                .labelStyle(.titleAndIcon)
                .lineLimit(1)
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.horizontal, 8)
                .frame(minHeight: 24)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.primary.opacity(0.06))
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - AppSettingsCard

/// The app's own settings, next to the headset's.
struct AppSettingsCard: View {
    let isMenuBarOnly: Bool
    let onMenuBarOnlyChanged: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("PanelTab.app.title")
            ToggleRow(
                title: "AppSettings.menuBarOnly.title",
                subtitle: "AppSettings.menuBarOnly.subtitle",
                isOn: isMenuBarOnly
            ) { onMenuBarOnlyChanged($0) }
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

// MARK: - IconTabBar

/// The panel's tab bar: one symbol per section.
struct IconTabBar: View {
    let tabs: [PanelTab]
    let selected: PanelTab
    let action: (PanelTab) -> Void

    var body: some View {
        HStack(spacing: 2) {
            ForEach(tabs) { tab in
                Button {
                    action(tab)
                } label: {
                    Image(systemName: tab.symbol)
                        .font(.system(size: 12, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 26)
                        .contentShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
                .foregroundStyle(tab == selected ? AppTheme.accent : AppTheme.secondaryText)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(tab == selected ? AppTheme.accent.opacity(0.16) : .clear)
                )
                .help(tab.title)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(tab == selected ? [.isSelected] : [])
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color.primary.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(AppTheme.separator, lineWidth: 0.5)
        )
    }
}
