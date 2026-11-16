import Bridge
import Foundation

// MARK: - SHCAmbientMode

extension SHCAmbientMode {
    /// The modes in the order the user meets them: noise cancelling first,
    /// then ambient sound, then off.
    static let displayOrder: [SHCAmbientMode] = [.noiseCanceling, .ambientSound, .off]

    /// The name of the mode, as shown in the interface.
    var label: String {
        switch self {
            case .noiseCanceling: String(
                    localized: "AmbientMode.noiseCanceling",
                    defaultValue: "Noise Canceling"
                )
            case .ambientSound: String(
                    localized: "AmbientMode.ambientSound",
                    defaultValue: "Ambient Sound"
                )
            case .off: String(localized: "AmbientMode.off", defaultValue: "Off")
            @unknown default:
                ""
        }
    }

    /// The name of the mode on one line, for a control that cannot wrap.
    ///
    /// The localized names carry a line break (and, in German, a hyphen) from
    /// when the mode was picked with a two-line button. A segmented control
    /// cannot wrap, so the break becomes a space and the hyphen goes away.
    var singleLineLabel: String {
        label
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "- ", with: "")
    }
}
