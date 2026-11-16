import SwiftUI

// MARK: - AppTheme

/// The app's semantic colors.
///
/// Every value resolves through AppKit's semantic colors, so the interface
/// follows the system appearance (light and dark), the user's accent color and
/// the accessibility settings without any per-view branching.
enum AppTheme {
    /// The window background the cards sit on.
    static var background: Color { Color(nsColor: .windowBackgroundColor) }

    /// The fill of a card.
    static var card: Color { Color(nsColor: .controlBackgroundColor) }

    /// A subtle fill for a control that sits on a card.
    static var controlFill: Color { Color(nsColor: .quaternarySystemFill) }

    /// A slightly stronger fill, for a control that has to stand out on a card.
    static var controlFillStrong: Color { Color(nsColor: .tertiarySystemFill) }

    /// The accent color, following the user's system accent.
    static var accent: Color { Color.accentColor }

    /// The primary label color.
    static var primaryText: Color { Color(nsColor: .labelColor) }

    /// The secondary label color, for supporting copy.
    static var secondaryText: Color { Color(nsColor: .secondaryLabelColor) }

    /// The tertiary label color, for hints and disclaimers.
    static var tertiaryText: Color { Color(nsColor: .tertiaryLabelColor) }

    /// The hairline that separates one row from the next.
    static var separator: Color { Color(nsColor: .separatorColor) }

    /// The color of an error.
    static var danger: Color { Color(nsColor: .systemRed) }
}

// MARK: - AppRadius

/// The corner radii the interface uses, so every surface rounds the same way.
enum AppRadius {
    /// The radius of a card.
    static let card: CGFloat = 12

    /// The radius of a control inside a card.
    static let control: CGFloat = 7

    /// The radius of a chip.
    static let chip: CGFloat = 6
}

// MARK: - AppSpacing

/// The spacing scale the layout is built on.
enum AppSpacing {
    /// The gap between two cards.
    static let card: CGFloat = 14

    /// The padding inside a card.
    static let cardPadding: CGFloat = 14

    /// The gap between two rows inside a card.
    static let row: CGFloat = 10
}

// MARK: - Card surface

extension View {
    /// Puts the view on a card: a rounded surface with a hairline border.
    ///
    /// The card is the app's one container. It uses the system's own control
    /// background, so it lightens and darkens with the appearance instead of
    /// being a fixed color.
    func cardSurface(cornerRadius: CGFloat = AppRadius.card) -> some View {
        background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(AppTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(AppTheme.separator, lineWidth: 0.5)
        )
    }
}

// MARK: - Section title

/// The small, uppercase heading above a group of rows.
func sectionTitle(_ text: LocalizedStringKey) -> some View {
    Text(text)
        .font(.system(size: 10, weight: .semibold))
        .kerning(0.5)
        .textCase(.uppercase)
        .foregroundStyle(AppTheme.secondaryText)
}
