import ComposableArchitecture
import SwiftUI

// MARK: - DseeReducer

@Reducer struct DseeReducer {
    @ObservableState struct State: Equatable {
        @Shared
        var uiState: HeadphonesUIState
    }

    enum Action {
        case setDsee(Bool)
        case delegate(Delegate)
    }

    enum Delegate {
        case setDsee(Bool)
    }

    var body: some ReducerOf<Self> {
        Reduce { _, action in
            switch action {
                case let .setDsee(on):
                    return .send(.delegate(.setDsee(on)))

                case .delegate:
                    return .none
            }
        }
    }
}

// MARK: - DseeView

struct DseeView: View {
    let store: StoreOf<DseeReducer>

    var body: some View {
        ToggleRow(
            title: "DseeView.title",
            subtitle: "DseeView.subtitle",
            isOn: store.uiState.dsee,
            isLoading: store.uiState.dseeLoading
        ) { store.send(.setDsee($0)) }
            .padding(AppSpacing.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface()
    }
}

#Preview {
    DseeView(
        store: Store(
            initialState: .init(
                uiState: .init(value: HeadphonesUIState(dsee: true))
            ),
            reducer: DseeReducer.init
        )
    )
}

#Preview {
    DseeView(
        store: Store(
            initialState: .init(
                uiState: .init(value: HeadphonesUIState(dsee: false))
            ),
            reducer: DseeReducer.init
        )
    )
}
