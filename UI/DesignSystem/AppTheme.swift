import AppKit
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

// MARK: - CardStyle

/// How a card is filled.
enum CardStyle {
    /// An opaque card, for the window.
    case opaque
    /// A translucent card, for the glass surface of the status panel.
    case glass
}

// MARK: - CardStyleKey

private struct CardStyleKey: EnvironmentKey {
    static let defaultValue: CardStyle = .opaque
}

extension EnvironmentValues {
    /// The fill the cards use.
    var cardStyle: CardStyle {
        get { self[CardStyleKey.self] }
        set { self[CardStyleKey.self] = newValue }
    }
}

// MARK: - CardSurface

/// Puts the view on a card: a rounded surface with a hairline border.
///
/// The card is the app's one container. In the window it uses the system's own
/// control background, so it lightens and darkens with the appearance; on the
/// status panel it is translucent, so the glass behind it shows through.
struct CardSurface: ViewModifier {
    @Environment(\.cardStyle)
    private var cardStyle
    @Environment(\.colorScheme)
    private var colorScheme

    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(border, lineWidth: 0.5)
            )
    }

    private var fill: Color {
        switch cardStyle {
            case .opaque:
                AppTheme.card
            case .glass:
                glassColor(dark: Color.white.opacity(0.075), light: Color.white.opacity(0.38))
        }
    }

    private var border: Color {
        // Someone who cannot see a hairline at a tenth of an opacity needs a
        // stronger one, so the outlines that separate one card from the next
        // are the ones that answer.
        let raised = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
        switch cardStyle {
            case .opaque:
                return AppTheme.separator
            case .glass:
                return glassColor(
                    dark: Color.white.opacity(raised ? 0.28 : 0.11),
                    light: Color.black.opacity(raised ? 0.24 : 0.09)
                )
        }
    }

    /// Picks the color that fits the current appearance.
    private func glassColor(dark: Color, light: Color) -> Color {
        colorScheme == .light ? light : dark
    }
}

extension View {
    /// Puts the view on a card.
    func cardSurface(cornerRadius: CGFloat = AppRadius.card) -> some View {
        modifier(CardSurface(cornerRadius: cornerRadius))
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
