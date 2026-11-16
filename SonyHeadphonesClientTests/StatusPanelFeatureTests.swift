import ComposableArchitecture
@testable import SonyHeadphonesClient
import Testing

@MainActor struct StatusPanelFeatureTests {
    @Test func tabSelectedShowsThatSection() async {
        let store = TestStore(initialState: StatusPanelFeature.State()) {
            StatusPanelFeature()
        }

        await store.send(.tabSelected(.equalizer)) {
            $0.selectedTab = .equalizer
        }
    }

    @Test func thePanelOpensOnTheSoundSection() {
        #expect(StatusPanelFeature.State().selectedTab == .sound)
    }

    @Test func everySectionHasASymbolAndAName() {
        for tab in PanelTab.allCases {
            #expect(!tab.symbol.isEmpty)
            #expect(!tab.title.isEmpty)
        }
    }
}
