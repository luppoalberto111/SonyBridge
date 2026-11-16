import Client
import ComposableArchitecture
import Foundation
import SnapshotTesting
@testable import SonyHeadphonesClient
import SwiftUI
import Testing

@MainActor struct ConnectedViewSnapshotTests {
    @Test func fullyFeaturedHeadphones() {
        assertSnapshot(
            of: SnapshotFixtures.hostingController(
                ConnectedView(
                    store: SnapshotFixtures.connectedStore(
                        headphones: SnapshotFixtures.singleBatteryHeadphones()
                    )
                )
            ),
            as: .image(
                precision: 0.95,
                perceptualPrecision: 0.95,
                size: CGSize(width: 440, height: 900)
            )
        )
    }

    @Test func fullyFeaturedHeadphonesInLightAppearance() {
        assertSnapshot(
            of: SnapshotFixtures.hostingController(
                ConnectedView(
                    store: SnapshotFixtures.connectedStore(
                        headphones: SnapshotFixtures.singleBatteryHeadphones()
                    )
                ),
                colorScheme: .light
            ),
            as: .image(
                precision: 0.95,
                perceptualPrecision: 0.95,
                size: CGSize(width: 440, height: 900)
            )
        )
    }

    @Test func minimalHeadphones() {
        let headphones = SonyHeadphones(connected: true, deviceModel: .left(.whCh720N))

        assertSnapshot(
            of: SnapshotFixtures.hostingController(
                ConnectedView(store: SnapshotFixtures.connectedStore(headphones: headphones))
            ),
            as: .image(
                precision: 0.95,
                perceptualPrecision: 0.95,
                size: CGSize(width: 440, height: 900)
            )
        )
    }
}
