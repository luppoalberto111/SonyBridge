import ComposableArchitecture
import SwiftUI

// MARK: - SettingsReducer

@Reducer struct SettingsReducer {
    @ObservableState struct State: Equatable {
        @Shared
        var uiState: HeadphonesUIState
    }

    enum Action {
        case setAdaptiveVolume(Bool)
        case setSpeakToChat(Bool)
        case setAutoPowerOff(AutoPowerOffOption)
        case delegate(Delegate)
    }

    enum Delegate {
        case setAdaptiveVolume(Bool)
        case setSpeakToChat(Bool)
        case setAutoPowerOff(AutoPowerOffOption)
    }

    var body: some ReducerOf<Self> {
        Reduce { _, action in
            switch action {
                case let .setAdaptiveVolume(on):
                    return .send(.delegate(.setAdaptiveVolume(on)))

                case let .setSpeakToChat(on):
                    return .send(.delegate(.setSpeakToChat(on)))

                case let .setAutoPowerOff(option):
                    return .send(.delegate(.setAutoPowerOff(option)))

                case .delegate:
                    return .none
            }
        }
    }
}

// MARK: - SettingsView

struct SettingsView: View {
    let store: StoreOf<SettingsReducer>

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("SettingsView.title")
            if store.uiState.hasAdaptiveVolume {
                ToggleRow(
                    title: "SettingsView.adaptiveVolume.title",
                    subtitle: "SettingsView.adaptiveVolume.subtitle",
                    isOn: store.uiState.adaptiveVolume,
                    isLoading: store.uiState.adaptiveVolumeLoading
                ) { store.send(.setAdaptiveVolume($0)) }
            }
            if store.uiState.hasSpeakToChat {
                ToggleRow(
                    title: "SettingsView.speakToChat.title",
                    subtitle: "SettingsView.speakToChat.subtitle",
                    isOn: store.uiState.speakToChat,
                    isLoading: store.uiState.speakToChatLoading
                ) {
                    store.send(.setSpeakToChat($0))
                }
            }
            if store.uiState.hasAutoPowerOff {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("SettingsView.autoPowerOff.title")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(AppTheme.primaryText)
                        Text("SettingsView.autoPowerOff.subtitle")
                            .font(.system(size: 11))
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    Spacer(minLength: 8)
                    if store.uiState.autoPowerOffLoading {
                        ProgressView()
                            .controlSize(.mini)
                    }
                    Picker(
                        "",
                        selection: Binding(
                            get: { store.uiState.autoPowerOff },
                            set: { store.send(.setAutoPowerOff(.init(rawValue: $0) ?? .off)) }
                        )
                    ) {
                        ForEach(AutoPowerOffOption.allCases) { option in
                            Text(option.label).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                    .frame(width: 130)
                    .disabled(store.uiState.autoPowerOffLoading)
                }
            }
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

#Preview {
    SettingsView(
        store: Store(
            initialState: .init(
                uiState: Shared(
                    value: HeadphonesUIState(
                        hasAutoPowerOff: true,
                        autoPowerOff: 2,
                        hasSpeakToChat: true,
                        speakToChat: false,
                        hasAdaptiveVolume: true,
                        adaptiveVolume: true,
                    )
                )
            ),
            reducer: SettingsReducer.init
        )
    )
}

#Preview {
    SettingsView(
        store: Store(
            initialState: .init(
                uiState: Shared(
                    value: HeadphonesUIState(
                        hasAutoPowerOff: false,
                        autoPowerOff: 0,
                        hasSpeakToChat: true,
                        speakToChat: true,
                        hasAdaptiveVolume: false,
                        adaptiveVolume: false
                    )
                )
            ),
            reducer: SettingsReducer.init
        )
    )
}
