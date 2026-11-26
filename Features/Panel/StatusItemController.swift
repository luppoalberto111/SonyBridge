import AppKit
import ComposableArchitecture
import SwiftUI

// MARK: - StatusItemController

/// The status item in the menu bar and the panel it opens.
///
/// The panel is a view over the app's own store, so it always shows the same
/// state as the window and sends the same commands.
@MainActor final class StatusItemController: NSObject {
    private let store: StoreOf<AppFeature>
    private let isPanelOnly: Bool
    private let statusItem: NSStatusItem
    private let popover: NSPopover

    init(store: StoreOf<AppFeature>, isPanelOnly: Bool = false) {
        self.store = store
        self.isPanelOnly = isPanelOnly
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        self.popover = NSPopover()
        super.init()

        configureStatusItem()
        configurePopover()
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else { return }
        button.image = NSImage(
            systemSymbolName: "headphones",
            accessibilityDescription: String(
                localized: "StatusItem.title",
                defaultValue: "SonyBridge"
            )
        )
        button.imagePosition = .imageOnly
        button.target = self
        button.action = #selector(togglePanel)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        observeState()
    }

    /// Keeps the status item in step with the headset.
    ///
    /// The item shows the battery level next to its symbol while a headset is
    /// connected, so the level is readable without opening the panel.
    private func observeState() {
        withObservationTracking {
            let state = uiState
            _ = state.connected
            _ = state.batteryLevel
        } onChange: { [weak self] in
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                updateButton()
                observeState()
            }
        }
    }

    private func updateButton() {
        guard let button = statusItem.button else { return }
        let state = uiState
        guard state.connected, state.batteryLevel >= 0 else {
            button.title = ""
            button.imagePosition = .imageOnly
            return
        }
        button.title = "\(state.batteryLevel)%"
        button.imagePosition = .imageLeading
    }

    /// The state of the headset, wherever it lives in the app's state.
    private var uiState: HeadphonesUIState {
        switch store.state.mainScreen {
            case let .connected(state): state.uiState
            case let .disconnected(state): state.uiState
        }
    }

    private func configurePopover() {
        popover.behavior = .transient
        popover.animates = true
        let hostingController = NSHostingController(
            rootView: StatusPanelView(store: store)
                .environment(\.isPanelOnly, isPanelOnly)
        )
        // The panel follows its content: it grows and shrinks with the section
        // it shows, the way a native menu bar panel does.
        hostingController.sizingOptions = [.preferredContentSize]
        popover.contentViewController = hostingController
    }

    /// Opens the panel under the status item, or closes it when it is open.
    @objc func togglePanel() {
        if popover.isShown {
            popover.performClose(nil)
            return
        }
        openPanel()
    }

    /// Opens the panel under the status item.
    func openPanel() {
        guard let button = statusItem.button else { return }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }
}
