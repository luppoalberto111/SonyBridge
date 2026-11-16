import ComposableArchitecture
import SwiftUI

// MARK: - EqualizerReducer

@Reducer struct EqualizerReducer {
    @ObservableState struct State: Equatable {
        @Shared
        var uiState: HeadphonesUIState
    }

    enum Action {
        case setEqualizer(Int)
        case setBand(Int, Int)
        case setClearBass(Int)
        case delegate(Delegate)
    }

    enum Delegate {
        case setEqualizer(Int)
        case setBand(Int, Int)
        case setClearBass(Int)
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
                case let .setEqualizer(preset):
                    return .send(.delegate(.setEqualizer(preset)))

                case let .setBand(index, value):
                    guard state.uiState.eqBands.indices.contains(index) else { return .none }
                    return .send(.delegate(.setBand(index, value)))

                case let .setClearBass(value):
                    return .send(.delegate(.setClearBass(value)))

                case .delegate:
                    return .none
            }
        }
    }
}

// MARK: - EqualizerView

struct EqualizerView: View {
    let store: StoreOf<EqualizerReducer>

    /// Frequency labels of the ten-band layout (WH-1000XM6).
    ///
    /// Its bands are raw device steps without a known dB mapping, so they are shown unsigned.
    private static let tenBandLabels = [
        "31",
        "63",
        "125",
        "250",
        "500",
        "1k",
        "2k",
        "4k",
        "8k",
        "16k"
    ]

    /// The presets this device understands.
    ///
    /// On the ten-band layout only Off and Custom have confirmed codes - the other preset bytes
    /// are unnamed there, and the standard codes don't apply.
    private var presets: [EqPreset] {
        store.uiState.tenBandEqualizer ? [.off, .manual] : EqPreset.allCases
    }

    /// The band rows to show: label and index into ``HeadphonesUIState/eqBands``.
    private var bandRows: [(label: String, index: Int)] {
        if store.uiState.tenBandEqualizer {
            return Self.tenBandLabels.enumerated()
                .prefix(store.uiState.eqBands.count)
                .map { (label: $0.element, index: $0.offset) }
        }
        return EqBand.allCases.map { (label: $0.label, index: $0.rawValue) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("EqualizerView.title")
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: 6
            ) {
                ForEach(presets, content: eqChip)
            }
            .disabled(store.uiState.eqPresetLoading)
            .opacity(store.uiState.eqPresetLoading ? 0.6 : 1)

            if store.uiState.eqPreset == EqPreset.manual.rawValue {
                Divider().overlay(AppTheme.separator)
                VStack(spacing: 6) {
                    ForEach(bandRows, id: \.index) { row in
                        eqBandRow(
                            row.label,
                            value: Binding(
                                get: { Double(store.uiState.eqBands[row.index]) },
                                set: { store.send(.setBand(row.index, Int($0.rounded()))) }
                            ),
                            display: store.uiState.eqBands[row.index],
                            raw: store.uiState.tenBandEqualizer
                        )
                    }
                    if !store.uiState.tenBandEqualizer {
                        eqBandRow(
                            String(localized: "EqualizerView.clearBass", defaultValue: "Bass"),
                            value: Binding(
                                get: { Double(store.uiState.clearBass) },
                                set: { store.send(.setClearBass(Int($0.rounded()))) }
                            ),
                            display: store.uiState.clearBass,
                            accent: true
                        )
                    }
                }
            }
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private func eqBandRow(
        _ label: String,
        value: Binding<Double>,
        display: Int,
        accent: Bool = false,
        raw: Bool = false
    ) -> some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(accent ? AppTheme.accent : AppTheme.secondaryText)
                .frame(width: 34, alignment: .leading)
            Slider(value: value, in: raw ? 0 ... 12 : -10 ... 10, step: 1)
                .tint(AppTheme.accent)
            Text(raw ? "\(display)" : "\(display > 0 ? "+" : "")\(display)")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(AppTheme.primaryText)
                .frame(width: 26, alignment: .trailing)
                .contentTransition(.numericText())
        }
    }

    private func eqChip(_ preset: EqPreset) -> some View {
        AppChip(
            title: preset.name,
            isSelected: store.uiState.eqPreset == preset.rawValue
        ) {
            store.send(.setEqualizer(preset.rawValue))
        }
    }
}

#Preview {
    EqualizerView(
        store: Store(
            initialState: EqualizerReducer.State(
                uiState: Shared(
                    value: HeadphonesUIState(
                        eqPreset: EqPreset.excited.rawValue,
                        eqBands: [0, 0, 0, 0, 0],
                        clearBass: 0
                    )
                )
            )
        ) {
            EqualizerReducer()
        }
    )
}

#Preview {
    EqualizerView(
        store: Store(
            initialState: EqualizerReducer.State(
                uiState: Shared(
                    value: HeadphonesUIState(
                        eqPreset: EqPreset.manual.rawValue,
                        eqBands: [2, -1, 0, 3, -2],
                        clearBass: 5
                    )
                )
            )
        ) {
            EqualizerReducer()
        }
    )
}
