import SwiftUI

// MARK: - IconTabBar

/// The panel's tab bar: one symbol per section.
struct IconTabBar: View {
    let tabs: [PanelTab]
    let selected: PanelTab
    let action: (PanelTab) -> Void

    var body: some View {
        HStack(spacing: 2) {
            ForEach(tabs) { tab in
                Button {
                    action(tab)
                } label: {
                    Image(systemName: tab.symbol)
                        .font(.system(size: 12, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 26)
                        .contentShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
                .foregroundStyle(tab == selected ? AppTheme.accent : AppTheme.secondaryText)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(tab == selected ? AppTheme.accent.opacity(0.16) : .clear)
                )
                .help(tab.title)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(tab == selected ? [.isSelected] : [])
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color.primary.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(AppTheme.separator, lineWidth: 0.5)
        )
    }
}

#Preview {
    IconTabBar(
        tabs: PanelTab.allCases,
        selected: PanelTab.sound
    ) { _ in }
}
