import SwiftUI

// MARK: - PanelSurface

/// The glass surface the status panel is drawn on.
///
/// On macOS 26 and later the surface is Liquid Glass, which lets the wallpaper
/// and whatever is behind the panel show through. On earlier systems it is the
/// regular material with a translucent tint of the app's own.
struct PanelSurface: View {
    @Environment(\.colorScheme)
    private var colorScheme
    @Environment(\.accessibilityReduceTransparency)
    private var reduceTransparency

    var body: some View {
        #if compiler(>=6.2)
            if #available(macOS 26.0, *), !reduceTransparency {
                Rectangle()
                    .fill(.clear)
                    .glassEffect(.regular, in: Rectangle())
                    .overlay(Rectangle().fill(baseFill))
            } else {
                standardSurface
            }
        #else
            standardSurface
        #endif
    }

    private var standardSurface: some View {
        Rectangle()
            .fill(.regularMaterial)
            .overlay(Rectangle().fill(baseFill))
    }

    /// The tint that keeps the material readable on a busy wallpaper.
    private var baseFill: Color {
        colorScheme == .light
            ? Color.white.opacity(0.28)
            : Color.black.opacity(0.28)
    }
}

// MARK: - PanelSurface modifiers

extension View {
    /// Puts the view on the panel's glass surface.
    func panelSurface() -> some View {
        background(PanelSurface())
    }
}
