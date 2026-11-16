import Client
import ComposableArchitecture
import SwiftUI

// MARK: - DeviceHeroReducer

@Reducer struct DeviceHeroReducer {
    @ObservableState struct State: Equatable {
        @Shared
        var uiState: HeadphonesUIState
        var showAbout = false
    }

    enum Action {
        case showAboutChanged(Bool)
        case disconnectTapped
        case delegate(Delegate)
    }

    enum Delegate {
        case disconnectRequested
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
                case let .showAboutChanged(show):
                    state.showAbout = show
                    return .none

                case .disconnectTapped:
                    return .send(.delegate(.disconnectRequested))

                case .delegate:
                    return .none
            }
        }
    }
}

// MARK: - DeviceHeroView

struct DeviceHeroView: View {
    /// Render bundle derived from `HeadphonesState` (see `deviceHeroModel`).
    /// Separate from `DeviceHeroReducer.State`, which owns behavior state.
    struct Model {
        let deviceName: String
        let deviceImage: Image?
        let hasDualBattery: Bool
        let batteryLeft: Int
        let batteryRight: Int
        let batteryLeftCharging: Bool
        let batteryRightCharging: Bool
        let batteryLevel: Int
        let batteryImage: Image
        let codec: String
        let about: AboutView.Model
    }

    let store: StoreOf<DeviceHeroReducer>

    var body: some View {
        let model = store.uiState.deviceHeroModel
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Spacer()
                Button(action: { store.send(.showAboutChanged(true)) }) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(AppTheme.controlFill))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("AboutView.title")
                .popover(
                    isPresented: Binding(
                        get: { store.showAbout },
                        set: { store.send(.showAboutChanged($0)) }
                    ),
                    arrowEdge: .bottom
                ) {
                    AboutView(model: model.about)
                }
                Button(action: { store.send(.disconnectTapped) }) {
                    Image(systemName: "power")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(AppTheme.controlFill))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("DisconnectedView.disconnect")
            }

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                AppTheme.accent.opacity(0.22),
                                AppTheme.accent.opacity(0.0)
                            ]),
                            center: .center,
                            startRadius: 4,
                            endRadius: 104
                        )
                    )
                    .frame(width: 210, height: 210)

                if let image = model.deviceImage {
                    // Background-removed product cutout floating on the UI.
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 190, height: 190)
                } else {
                    Image(systemName: "headphones")
                        .font(.system(size: 92, weight: .thin))
                        .foregroundStyle(AppTheme.primaryText)
                }
            }

            Text(model.deviceName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText)

            HStack(spacing: 6) {
                if model.hasDualBattery {
                    Image(systemName: "battery.100")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.accent)
                    Text(String(
                        format: String(
                            localized: "DeviceHeroView.batteryDual.value",
                            defaultValue: "L %@  R %@"
                        ),
                        model.batteryLeft.percentFormatted,
                        model.batteryRight.percentFormatted
                    ))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    if model.batteryLeftCharging || model.batteryRightCharging {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AppTheme.accent)
                    }
                } else if model.batteryLevel >= 0 {
                    model.batteryImage
                        .font(.system(size: 12))
                        .foregroundStyle(model.batteryLevel <= 20 ? AppTheme.danger : AppTheme
                            .accent)
                    Text(model.batteryLevel.percentFormatted)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppTheme.secondaryText)
                } else {
                    Circle().fill(AppTheme.accent).frame(width: 6, height: 6)
                    Text("DeviceHeroView.status.connected")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                if !model.codec.isEmpty {
                    Text("·").foregroundStyle(AppTheme.tertiaryText)
                    Text(model.codec)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
        }
        .padding(.bottom, 2)
    }
}

private func previewHeadphones() -> SonyHeadphones {
    SonyHeadphones(
        connected: true,
        deviceModel: .left(.wh1000Xm5),
        batteryLevel: 80,
        firmware: "2.0.0",
        codec: "LDAC",
        deviceMac: "AA:BB:CC:DD:EE:FF",
        protocolVersion: "v2"
    )
}

#Preview {
    DeviceHeroView(
        store: Store(
            initialState: .init(uiState: .init(value: HeadphonesUIState(previewHeadphones()))),
            reducer: DeviceHeroReducer.init
        )
    )
}
