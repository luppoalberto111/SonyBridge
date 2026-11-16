import Bridge
import ComposableArchitecture
import SwiftUI

// MARK: - AmbientReducer

@Reducer struct AmbientReducer {
    @ObservableState struct State: Equatable {
        @Shared
        var uiState: HeadphonesUIState
    }

    enum Action {
        case setMode(SHCAmbientMode)
        case setLevel(Int)
        case setFocusOnVoice(Bool)
        case delegate(Delegate)
    }

    enum Delegate {
        case setMode(SHCAmbientMode)
        case setLevel(Int)
        case setFocusOnVoice(Bool)
    }

    var body: some ReducerOf<Self> {
        Reduce { _, action in
            switch action {
                case let .setMode(mode):
                    return .send(.delegate(.setMode(mode)))

                case let .setLevel(level):
                    return .send(.delegate(.setLevel(level)))

                case let .setFocusOnVoice(on):
                    return .send(.delegate(.setFocusOnVoice(on)))

                case .delegate:
                    return .none
            }
        }
    }
}

// MARK: - AmbientView

struct AmbientView: View {
    /// How the noise mode is picked.
    enum ModeControl {
        /// A segmented control, for the roomier window.
        case segmented
        /// A popup button, for the narrow status panel.
        case menu
    }

    let store: StoreOf<AmbientReducer>
    var modeControl: ModeControl = .segmented

    var body: some View {
        VStack(spacing: AppSpacing.card) {
            modeCard
            if store.uiState.mode == .ambientSound {
                levelCard
            }
        }
    }

    private var modeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("AmbientView.modeCard.title")
            modePicker
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    /// The picker for the noise mode.
    ///
    /// The window has room for a segmented control; the status panel does not,
    /// so it uses a popup button there instead.
    @ViewBuilder
    private var modePicker: some View {
        switch modeControl {
            case .segmented:
                Picker(
                    "",
                    selection: Binding(
                        get: { store.uiState.mode },
                        set: { store.send(.setMode($0)) }
                    )
                ) {
                    ForEach(SHCAmbientMode.displayOrder, id: \.self) { mode in
                        Text(mode.singleLineLabel).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            case .menu:
                Picker(
                    "",
                    selection: Binding(
                        get: { store.uiState.mode },
                        set: { store.send(.setMode($0)) }
                    )
                ) {
                    ForEach(SHCAmbientMode.displayOrder, id: \.self) { mode in
                        Text(mode.singleLineLabel).tag(mode)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
        }
    }

    private var levelCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionTitle("AmbientView.levelCard.title")
                Spacer()
                Text("\(store.uiState.ambientLevel)")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.accent)
                    .contentTransition(.numericText())
            }
            Slider(
                value: Binding(
                    get: { Double(store.uiState.ambientLevel) },
                    set: { store.send(.setLevel(Int($0.rounded()))) }
                ),
                in: 1 ... Double(store.uiState.maxAmbientLevel),
                step: 1
            )
            .tint(AppTheme.accent)

            ToggleRow(
                title: "AmbientView.levelCard.focusOnVoice",
                isOn: store.uiState.focusOnVoice,
                isLoading: store.uiState.focusOnVoiceLoading
            ) { store.send(.setFocusOnVoice($0)) }
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

#Preview {
    AmbientView(
        store: Store(
            initialState: .init(
                uiState: Shared(
                    value: HeadphonesUIState(
                        maxAmbientLevel: 20,
                        mode: .ambientSound,
                        ambientLevel: 10,
                        focusOnVoice: false,
                        focusOnVoiceAvailable: true
                    )
                )
            ),
            reducer: AmbientReducer.init
        )
    )
}

#Preview {
    AmbientView(
        store: Store(
            initialState: .init(
                uiState: Shared(
                    value: HeadphonesUIState(
                        maxAmbientLevel: 20,
                        mode: .noiseCanceling,
                        ambientLevel: 10,
                        focusOnVoice: false,
                        focusOnVoiceAvailable: false
                    )
                )
            ),
            reducer: AmbientReducer.init
        )
    )
}
