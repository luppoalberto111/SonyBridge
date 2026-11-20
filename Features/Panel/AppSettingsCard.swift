import SwiftUI

// MARK: - AppSettingsCard

/// The app's own settings, next to the headset's.
struct AppSettingsCard: View {
    let isMenuBarOnly: Bool
    let onMenuBarOnlyChanged: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("PanelTab.app.title")
            ToggleRow(
                title: "AppSettings.menuBarOnly.title",
                subtitle: "AppSettings.menuBarOnly.subtitle",
                isOn: isMenuBarOnly
            ) { onMenuBarOnlyChanged($0) }
        }
        .padding(AppSpacing.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

#Preview {
    AppSettingsCard(isMenuBarOnly: false) { _ in }
}

#Preview("On") {
    AppSettingsCard(isMenuBarOnly: true) { _ in }
}
