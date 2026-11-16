import ComposableArchitecture
import Dependencies

// MARK: - AppFeature

/// Root of the app: the main window content, the status panel and the app's
/// own preferences.
@Reducer struct AppFeature {
    @ObservableState struct State: Equatable {
        var mainScreen: MainScreenFeature.State = .disconnected(.init())
        var panel = StatusPanelFeature.State()
        var launchAtLogin = LaunchAtLoginFeature.State()

        /// Whether the app lives in the menu bar only, without a Dock icon.
        @Shared(.appStorage("menuBarOnly"))
        var menuBarOnly = false
    }

    enum Action {
        case mainScreen(MainScreenFeature.Action)
        case panel(StatusPanelFeature.Action)
        case launchAtLogin(LaunchAtLoginFeature.Action)
        case menuBarOnlyChanged(Bool)
        case openMainWindowRequested
    }

    @Dependency(\.appActivationClient)
    var activationClient

    var body: some ReducerOf<Self> {
        Scope(state: \.mainScreen, action: \.mainScreen, child: MainScreenFeature.init)
        Scope(state: \.panel, action: \.panel, child: StatusPanelFeature.init)
        Scope(state: \.launchAtLogin, action: \.launchAtLogin, child: LaunchAtLoginFeature.init)
        Reduce { state, action in
            switch action {
                case let .menuBarOnlyChanged(enabled):
                    state.$menuBarOnly.withLock { $0 = enabled }
                    let activationClient = activationClient
                    return .run { _ in
                        await activationClient.setMenuBarOnly(enabled)
                    }

                case .openMainWindowRequested:
                    let activationClient = activationClient
                    return .run { _ in
                        await activationClient.openMainWindow()
                    }

                case .launchAtLogin, .mainScreen, .panel:
                    return .none
            }
        }
    }
}
