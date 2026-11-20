import SwiftUI

// MARK: - PanelFooterButton

/// A small button in the panel's footer.
struct PanelFooterButton: View {
    let title: LocalizedStringKey
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 11, weight: .medium))
                .labelStyle(.titleAndIcon)
                .lineLimit(1)
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.horizontal, 8)
                .frame(minHeight: 24)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.primary.opacity(0.06))
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PanelFooterButton(title: "PanelTab.quit.title", systemImage: "power") {}
    PanelFooterButton(title: "PanelTab.window.title", systemImage: "macwindow") {}
}
