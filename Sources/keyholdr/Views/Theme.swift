import SwiftUI
import AppKit
import KeyholdrKit

/// Monochrome palette matching the Keyholdr website: warm paper + near-black ink
/// in light mode, inverted (coal + bone) in dark mode. Around a holiday the
/// same tokens take that holiday's colours (see `HolidayStyle`).
enum KHTheme {
    /// Read on every colour lookup, so a change of setting applies at once.
    static var holiday: Holiday? { HolidayTheme.current() }
    /// The look to draw now, or nil for the usual monochrome.
    static var festive: HolidayStyle? { holiday.map(HolidayStyle.of) }

    /// Window / popover background.
    static var paper: Color { festive?.paper ?? classicPaper }
    private static let classicPaper = dynamicColor(
        light: NSColor(srgbRed: 244/255, green: 243/255, blue: 239/255, alpha: 1),
        dark: NSColor(srgbRed: 18/255, green: 18/255, blue: 18/255, alpha: 1)
    )

    /// Slightly recessed surface (hovered rows, footer).
    static var paperSoft: Color { festive?.paperSoft ?? classicPaperSoft }
    private static let classicPaperSoft = dynamicColor(
        light: NSColor(srgbRed: 236/255, green: 235/255, blue: 230/255, alpha: 1),
        dark: NSColor(srgbRed: 26/255, green: 26/255, blue: 26/255, alpha: 1)
    )

    /// Primary foreground; flips with appearance so opacity tiers work in both modes.
    static var ink: Color { festive?.ink ?? classicInk }
    private static let classicInk = dynamicColor(
        light: NSColor(srgbRed: 18/255, green: 18/255, blue: 18/255, alpha: 1),
        dark: NSColor(srgbRed: 244/255, green: 243/255, blue: 239/255, alpha: 1)
    )

    /// Raised field background (search, form inputs).
    static let field = dynamicColor(
        light: NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.6),
        dark: NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.06)
    )

    /// Raised pill behind the selected segment of the KEYS | NOTES switcher.
    static let segment = dynamicColor(
        light: NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.9),
        dark: NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.17)
    )

    /// System "Increase contrast": lift the faint tiers so small text and hairlines stay legible.
    private static var highContrast: Bool { NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast }
    static var ink60: Color { ink.opacity(highContrast ? 0.85 : 0.66) }
    static var ink40: Color { ink.opacity(highContrast ? 0.72 : 0.5) }
    static var ink12: Color { ink.opacity(highContrast ? 0.4 : 0.12) }
    static var ink06: Color { ink.opacity(highContrast ? 0.16 : 0.06) }

    /// Fill of primary buttons, badges and selected pills, and what sits on it.
    static var accent: Color { festive?.accent ?? ink }
    static var onAccent: Color { festive?.onAccent ?? paper }

    static func dynamicColor(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
        })
    }
}

extension Font {
    /// Small uppercase monospaced label, as used for COPY / footer text on the site.
    static let khMonoLabel = Font.system(size: 10, weight: .medium, design: .monospaced)
    /// Monospaced secondary line under each platform name.
    static let khMonoSub = Font.system(size: 11, design: .monospaced)
}

extension View {
    /// A raised control surface: Liquid Glass on macOS 26+, and the flat
    /// `field` fill with a hairline stroke everywhere else — which is exactly
    /// how these controls looked before glass, so older systems are unchanged.
    @ViewBuilder
    func khGlass<S: InsettableShape>(_ shape: S, interactive: Bool = false) -> some View {
        if #available(macOS 26, *) {
            self.glassEffect(interactive ? .regular.interactive() : .regular, in: shape)
        } else {
            self
                .background(KHTheme.field, in: shape)
                .overlay(shape.strokeBorder(KHTheme.ink12, lineWidth: 1).allowsHitTesting(false))
        }
    }
}
