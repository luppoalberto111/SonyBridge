import ComposableArchitecture
import SwiftUI

// MARK: - DevicePanelView

/// The device details, the way macOS lists them.
struct DevicePanelView: View {
    let model: AboutView.Model

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionTitle("PanelTab.device.title")
                .padding(.bottom, 6)
            StatRow(
                label: "AboutView.row.status",
                value: model.connected
                    ? String(localized: "AboutView.status.connected", defaultValue: "Connected")
                    : String(
                        localized: "AboutView.status.disconnected",
                        defaultValue: "Disconnected"
                    )
            )
            if model.hasDualBattery {
                StatRow(
                    label: "AboutView.row.batteryDual",
                    value: String(
                        format: String(
                            localized: "AboutView.batteryDual.value",
                            defaultValue: "%@ / %@"
                        ),
                        model.batteryLeft.percentFormatted,
                        model.batteryRight.percentFormatted
                    )
                )
                if model.batteryCase >= 0 {
                    StatRow(
                        label: "AboutView.row.batteryCase",
                        value: model.batteryCase.percentFormatted
                    )
                }
            } else if model.batteryLevel >= 0 {
                StatRow(
                    label: "AboutView.row.batterySingle",
                    value: model.batteryLevel.percentFormatted
                )
            }
            if !model.codec.isEmpty {
                StatRow(label: "AboutView.row.codec", value: model.codec)
            }
            if !model.firmware.isEmpty {
                StatRow(label: "AboutView.row.firmware", value: model.firmware)
            }
            if !model.protocolVersion.isEmpty {
                StatRow(label: "AboutView.row.protocol", value: model.protocolVersion)
            }
            if !model.deviceMac.isEmpty {
                StatRow(label: "AboutView.row.bluetooth", value: model.deviceMac)
            }
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

#Preview("Headphones") {
    DevicePanelView(model: HeadphonesUIState(
        deviceModel: .left(.wh1000Xm5),
        batteryLevel: 80,
        firmware: "2.0.0",
        codec: "LDAC",
        deviceMac: "AA:BB:CC:DD:EE:FF",
        protocolVersion: "v2"
    ).aboutModel)
}

#Preview("TWS earbuds") {
    DevicePanelView(model: HeadphonesUIState(
        deviceModel: .left(.wf1000Xm5),
        batteryLevel: -1,
        hasDualBattery: true,
        batteryLeft: 80,
        batteryRight: 75,
        batteryCase: 50
    ).aboutModel)
}
