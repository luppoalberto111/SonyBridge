import Client
import ComposableArchitecture
import Foundation
import SnapshotTesting
@testable import SonyHeadphonesClient
import SwiftUI
import Testing

@MainActor struct StatusPanelSnapshotTests {
    private func panelStore(tab: PanelTab = .sound) -> StoreOf<AppFeature> {
        Store(
            initialState: AppFeature.State(
                mainScreen: .connected(
                    ConnectedReducer.State(
                        headphones: SnapshotFixtures.singleBatteryHeadphones(),
                        showAbout: false
                    )
                ),
                panel: StatusPanelFeature.State(selectedTab: tab)
            ),
            reducer: AppFeature.init
        ) {
            $0.continuousClock = TestClock<Duration>()
            $0.headphonesClient = HeadphonesTestClient(
                state: SnapshotFixtures.singleBatteryHeadphones()
            )
        }
    }

    @Test func soundSection() {
        assertSnapshot(
            of: SnapshotFixtures.hostingController(
                StatusPanelView(store: panelStore(tab: .sound))
            ),
            as: .image(
                precision: 0.95,
                perceptualPrecision: 0.95,
                size: CGSize(width: PanelMetrics.width, height: 470)
            )
        )
    }

    @Test func equalizerSection() {
        assertSnapshot(
            of: SnapshotFixtures.hostingController(
                StatusPanelView(store: panelStore(tab: .equalizer))
            ),
            as: .image(
                precision: 0.95,
                perceptualPrecision: 0.95,
                size: CGSize(width: PanelMetrics.width, height: 470)
            )
        )
    }

    @Test func deviceSection() {
        assertSnapshot(
            of: SnapshotFixtures.hostingController(
                StatusPanelView(store: panelStore(tab: .device))
            ),
            as: .image(
                precision: 0.95,
                perceptualPrecision: 0.95,
                size: CGSize(width: PanelMetrics.width, height: 470)
            )
        )
    }

    @Test func disconnected() {
        let store = Store(
            initialState: AppFeature.State(
                mainScreen: .disconnected(
                    DisconnectedReducer.State(
                        uiState: HeadphonesUIState(connecting: false),
                        devices: [
                            DiscoveredDevice(name: "WH-1000XM5", address: "AA:BB:CC:DD:EE:FF")
                        ]
                    )
                )
            ),
            reducer: AppFeature.init
        )

        assertSnapshot(
            of: SnapshotFixtures.hostingController(StatusPanelView(store: store)),
            as: .image(
                precision: 0.95,
                perceptualPrecision: 0.95,
                size: CGSize(width: PanelMetrics.width, height: 470)
            )
        )
    }
}
