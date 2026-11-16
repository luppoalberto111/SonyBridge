import SwiftUI

// MARK: - PanelTab

/// The sections the status panel is divided into.
enum PanelTab: String, CaseIterable, Identifiable {
    case sound
    case equalizer
    case audio
    case settings
    case device

    var id: String { rawValue }

    /// The symbol on the panel's tab bar.
    var symbol: String {
        switch self {
            case .sound: "ear"
            case .equalizer: "slider.vertical.3"
            case .audio: "sparkles"
            case .settings: "gearshape"
            case .device: "info.circle"
            @unknown default:
                ""
        }
    }

    /// The name of the section.
    ///
    /// The tab bar shows symbols only, so the name is read out by VoiceOver and
    /// shown in the tooltip.
    var title: String {
        switch self {
            case .sound: String(
                    localized: "PanelTab.sound.title",
                    defaultValue: "Sound"
                )
            case .equalizer: String(
                    localized: "PanelTab.equalizer.title",
                    defaultValue: "Equalizer"
                )
            case .audio: String(
                    localized: "PanelTab.audio.title",
                    defaultValue: "Audio"
                )
            case .settings: String(
                    localized: "PanelTab.settings.title",
                    defaultValue: "Settings"
                )
            case .device: String(
                    localized: "PanelTab.device.title",
                    defaultValue: "Device"
                )
            @unknown default:
                ""
        }
    }
}

// MARK: - PanelMetrics

/// The measurements of the status panel.
enum PanelMetrics {
    /// The width of the panel.
    static let width: CGFloat = 360

    /// The padding around the panel's content.
    static let padding: CGFloat = 10

    /// The height of the panel's content area for a section.
    ///
    /// Every section gets the room it needs, so the panel is as tall as the
    /// section it shows and no taller.
    static func contentHeight(for tab: PanelTab) -> CGFloat {
        switch tab {
            case .sound: 210
            case .equalizer: 330
            case .audio: 90
            case .settings: 190
            case .device: 230
            @unknown default: 210
        }
    }
}
