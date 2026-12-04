import SwiftUI
import AppKit
import KeyholdrKit

/// What makes each holiday recognisable: a faint emblem behind the list, a few
/// things set along the bottom, and what drifts past.
struct HolidayScene: Sendable {
    /// Large and faint in the middle; nil for none, or where the backdrop draws its own.
    var emblem: String?
    /// Stood along the bottom, above the footer.
    var row: [String] = []
    /// Drifts among the shapes of the style's `drift`.
    var drifting: [String] = []

    static func of(_ holiday: Holiday) -> HolidayScene {
        #if MAS_BUILD
        // App Review rejects Apple's emoji used as artwork, so the App Store
        // build keeps only the lettering. Colours and drawn shapes carry the rest.
        switch holiday {
        case .ganeshChaturthi: HolidayScene(emblem: "ॐ")
        case .lunarNewYear: HolidayScene(emblem: "福")
        default: HolidayScene()
        }
        #else
        switch holiday {
        case .christmas: HolidayScene(emblem: "🎄", row: ["🎁", "🎄", "⛄️", "🦌", "🎅"], drifting: ["❄️"])
        case .newYear: HolidayScene(emblem: "🥂", row: ["🎉", "🍾", "🕛", "🥂", "🎊"])
        case .sankranti: HolidayScene(emblem: "🪁", row: ["🌾", "🌾", "☀️", "🌾", "🌾"])
        case .republicDay: HolidayScene(emblem: nil)
        case .indiaIndependenceDay: HolidayScene(emblem: nil, row: ["🕊️", "🪁", "🕊️"])
        case .holi: HolidayScene(emblem: nil, row: ["🎨", "🥁", "💦", "🥁", "🎨"])
        case .ganeshChaturthi: HolidayScene(emblem: "ॐ", row: ["🌺", "🪔", "🥟", "🪔", "🌺"], drifting: ["🌺"])
        case .dussehra: HolidayScene(emblem: "🏹", row: ["🔥", "🏹", "🔥", "🏹", "🔥"])
        case .diwali: HolidayScene(emblem: "🪔", row: ["🪔", "🪔", "🪔", "🪔", "🪔", "🪔", "🪔"])
        case .lunarNewYear: HolidayScene(emblem: "福", row: ["🏮", "🧧", "🐉", "🧧", "🏮"], drifting: ["🧧"])
        case .halloween: HolidayScene(emblem: "🎃", row: ["🕸️", "🎃", "👻", "🎃", "🕸️"], drifting: ["🦇"])
        case .independenceDay: HolidayScene(emblem: "🗽", row: ["🇺🇸", "🎆", "🦅", "🎆", "🇺🇸"], drifting: ["⭐️"])
        case .thanksgiving: HolidayScene(emblem: "🦃", row: ["🌽", "🎃", "🥧", "🍎", "🌽"], drifting: ["🍁", "🍂"])
        case .cherryBlossom: HolidayScene(emblem: "🌸", row: ["🌸", "🍡", "🗻", "🍵", "🌸"], drifting: ["🌸"])
        case .oktoberfest: HolidayScene(emblem: "🥨", row: ["🍺", "🥨", "🎡", "🥨", "🍺"], drifting: ["🥨"])
        case .bastilleDay: HolidayScene(emblem: "🗼", row: ["🇫🇷", "🥖", "🎆", "🥖", "🇫🇷"])
        case .dayOfTheDead: HolidayScene(emblem: "💀", row: ["🕯️", "🌼", "💀", "🌼", "🕯️"], drifting: ["🌼"])
        case .threeKings: HolidayScene(emblem: "🌟", row: ["🐪", "👑", "👑", "👑", "🎁"], drifting: ["✨"])
        }
        #endif
    }
}

/// Everything holiday-specific that sits behind the content.
struct HolidayBackdrop: View {
    let holiday: Holiday
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let scene = HolidayScene.of(holiday)
        ZStack {
            if holiday == .republicDay || holiday == .indiaIndependenceDay { TricolourBackdrop() }
            if holiday == .holi { ColourSplashes() }
            if let emblem = scene.emblem {
                Text(verbatim: emblem)
                    .font(.system(size: 150))
                    .foregroundColor(KHTheme.accent)
                    // Pictures sink into a dark background, so show more of them there.
                    .opacity(colorScheme == .dark ? 0.24 : 0.13)
            }
            VStack {
                Spacer()
                HStack {
                    ForEach(Array(scene.row.enumerated()), id: \.offset) { _, item in
                        Text(verbatim: item)
                            .font(.system(size: 26))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 16)
                // Clear of the footer.
                .padding(.bottom, 44)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The tricolour for India's national days: a saffron wash from the top, a green
/// one from the bottom, and a faint Ashoka Chakra on the white between.
private struct TricolourBackdrop: View {
    private static let saffron = Color(red: 1, green: 153 / 255, blue: 51 / 255)
    private static let green = Color(red: 19 / 255, green: 136 / 255, blue: 8 / 255)
    private static let navy = KHTheme.dynamicColor(
        light: NSColor(srgbRed: 6 / 255, green: 3 / 255, blue: 141 / 255, alpha: 0.13),
        dark: NSColor(srgbRed: 140 / 255, green: 160 / 255, blue: 1, alpha: 0.17))

    var body: some View {
        ZStack {
            LinearGradient(stops: [
                .init(color: Self.saffron.opacity(0.36), location: 0),
                .init(color: Self.saffron.opacity(0), location: 0.36),
                .init(color: Self.green.opacity(0), location: 0.64),
                .init(color: Self.green.opacity(0.32), location: 1)
            ], startPoint: .top, endPoint: .bottom)

            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = size.width / 2 - 3
                func circle(_ r: CGFloat) -> Path {
                    Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
                }
                context.stroke(circle(radius), with: .color(Self.navy), lineWidth: 6)
                context.fill(circle(radius * 0.16), with: .color(Self.navy))
                for spoke in 0..<24 {
                    let angle = CGFloat(spoke) / 24 * 2 * .pi
                    var line = Path()
                    line.move(to: center)
                    line.addLine(to: CGPoint(x: center.x + cos(angle) * radius,
                                             y: center.y + sin(angle) * radius))
                    context.stroke(line, with: .color(Self.navy), lineWidth: 2.5)
                }
            }
            .frame(width: 210, height: 210)
        }
    }
}

/// Splashes of thrown colour for Holi.
private struct ColourSplashes: View {
    var body: some View {
        Canvas { context, size in
            // (x, y) as shares of the popover, radius, colour.
            let splashes: [(Double, Double, Double, Color)] = [
                (0.10, 0.20, 48, .pink), (0.92, 0.34, 40, .blue), (0.20, 0.66, 38, .green),
                (0.84, 0.78, 52, .orange), (0.55, 0.47, 34, .purple), (0.62, 0.10, 28, .yellow)
            ]
            for (x, y, radius, color) in splashes {
                let center = CGPoint(x: size.width * x, y: size.height * y)
                var blot = Path()
                func dot(_ dx: Double, _ dy: Double, _ r: Double) {
                    blot.addEllipse(in: CGRect(x: center.x + dx - r, y: center.y + dy - r, width: r * 2, height: r * 2))
                }
                dot(0, 0, radius * 0.6)
                for drop in 0..<11 {
                    let angle = Double(drop) * 2 * .pi / 11 + x
                    // Uneven reach and size, so it reads as a splash rather than a flower.
                    let uneven = (Double(drop) * 0.618 + y).truncatingRemainder(dividingBy: 1)
                    let reach = radius * (0.55 + 0.7 * uneven)
                    dot(cos(angle) * reach, sin(angle) * reach, radius * (0.09 + 0.2 * (1 - uneven)))
                }
                context.fill(blot, with: .color(color.opacity(0.2)))
            }
        }
    }
}
