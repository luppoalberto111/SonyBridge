import SwiftUI

// MARK: - UnsupportedPanelNotice

/// Stands in for a section the headset does not have.
struct UnsupportedPanelNotice: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(AppTheme.secondaryText)
            Text(message)
                .font(.system(size: 11))
                .foregroundStyle(AppTheme.tertiaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 12)
        .cardSurface()
    }
}

#Preview {
    UnsupportedPanelNotice(
        title: "PanelTab.equalizer.title",
        message: "PanelTab.unsupported.message"
    )
}
