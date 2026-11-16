import ComposableArchitecture
import SwiftUI

// MARK: - StatusPanelFeature

/// The state of the status panel itself: which section is showing.
///
/// The panel shares the rest of the app's state, so this reducer only holds
/// what belongs to the panel.
@Reducer struct StatusPanelFeature {
    @ObservableState struct State: Equatable {
        /// The section the panel is showing.
        var selectedTab: PanelTab = .sound
    }

    enum Action {
        case tabSelected(PanelTab)
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
                case let .tabSelected(tab):
                    state.selectedTab = tab
                    return .none
            }
        }
    }
}
