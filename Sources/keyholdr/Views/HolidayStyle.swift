import SwiftUI
import AppKit
import KeyholdrKit

/// How one holiday looks: palette, the string along the top, and what drifts past.
struct HolidayStyle: Sendable {
    enum Garland: Sendable { case none, lights, bunting, ribbon }
    enum Shape: Sendable { case dot, confetti, petal, kite }

    struct Drift: Sendable {
        var shape: Shape
        var colors: [Color]
        var count = 24
        var rises = false
    }

    let paper, paperSoft, ink, accent: Color
    /// What is drawn on `accent`: white for the holidays, ink-dark on Midnight Snow's snow-white one.
    var onAccent: Color = .white
    /// SF Symbol for the footer switch.
    let symbol: String
    let garland: Garland
    let garlandColors: [Color]
    let drift: Drift
    /// Colours of the fireworks bursting behind the drift; empty for none.
    let fireworks: [Color]

    static func of(_ holiday: Holiday) -> HolidayStyle { all[holiday]! }

    private static let all = Dictionary(uniqueKeysWithValues: Holiday.allCases.map { ($0, make($0)) })

    private static func rgb(_ hex: Int) -> NSColor {
        NSColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255,
                green: CGFloat(hex >> 8 & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }

    private static func colors(_ hex: Int...) -> [Color] { hex.map { Color(nsColor: rgb($0)) } }

    /// (light, dark) pairs: fireworks need to be brighter against a night sky.
    private static func glowing(_ pairs: (Int, Int)...) -> [Color] {
        pairs.map { KHTheme.dynamicColor(light: rgb($0.0), dark: rgb($0.1)) }
    }

    /// `light` and `dark` are (paper, recessed paper, ink). White must read on `accent`.
    private static func style(
        light: (Int, Int, Int), dark: (Int, Int, Int), accent: Int, accentDark: Int? = nil,
        onAccent: (light: Int, dark: Int)? = nil,
        symbol: String, garland: Garland, garlandColors: [Color] = [], drift: Drift,
        fireworks: [Color] = []
    ) -> HolidayStyle {
        func pair(_ l: Int, _ d: Int) -> Color { KHTheme.dynamicColor(light: rgb(l), dark: rgb(d)) }
        return HolidayStyle(
            paper: pair(light.0, dark.0), paperSoft: pair(light.1, dark.1), ink: pair(light.2, dark.2),
            accent: accentDark.map { pair(accent, $0) } ?? Color(nsColor: rgb(accent)),
            onAccent: onAccent.map { pair($0.light, $0.dark) } ?? .white,
            symbol: symbol,
            garland: garland, garlandColors: garlandColors, drift: drift, fireworks: fireworks)
    }

    private static func make(_ holiday: Holiday) -> HolidayStyle {
        let snow = KHTheme.dynamicColor(
            light: NSColor(srgbRed: 120/255, green: 150/255, blue: 180/255, alpha: 0.35),
            dark: NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.4))
        let party = colors(0xDB383D, 0xF2B838, 0x33A661, 0x458CE6)

        switch holiday {
        case .midnightSnow:
            // Coal-black with a cool snow glow; "Snow" (cool white paper, ink-blue text) in light mode.
            return style(light: (0xF5F7FA, 0xE9EDF3, 0x0B0E14), dark: (0x07080B, 0x0E1016, 0xF4F8FF),
                         accent: 0x0B0E14, accentDark: 0xEAF2FF, onAccent: (light: 0xFFFFFF, dark: 0x07080B),
                         symbol: "sparkles", garland: .none,
                         drift: Drift(shape: .dot, colors: [snow], count: 22))
        case .christmas:
            return style(light: (0xF9F5ED, 0xF0EADE, 0x123B2A), dark: (0x0B1B15, 0x12261E, 0xF6F1E6),
                         accent: 0xB02834, symbol: "snowflake", garland: .lights, garlandColors: party,
                         drift: Drift(shape: .dot, colors: [snow], count: 28))
        case .newYear:
            return style(light: (0xF7F5EF, 0xEDEAE0, 0x141A33), dark: (0x0C1024, 0x151A33, 0xF4EFE0),
                         accent: 0x8A6A12, symbol: "sparkles", garland: .lights,
                         garlandColors: colors(0xE0B23C, 0xC9CDD6),
                         drift: Drift(shape: .confetti, colors: colors(0xE0B23C, 0xB9BFCC, 0xE36A8D, 0x4FA8D8), count: 14),
                         fireworks: glowing((0xD99A12, 0xFFD45C), (0xD9457A, 0xFF7BAC), (0x2F8FD0, 0x6CC4FF), (0x8A5CD0, 0xC29BFF)))
        case .diwali:
            return style(light: (0xFDF4E6, 0xF7E9D3, 0x3D1636), dark: (0x1D0B22, 0x2A1230, 0xFBEBCB),
                         accent: 0xA8460F, symbol: "flame", garland: .lights,
                         garlandColors: colors(0xF6A21C, 0xF7D154, 0xE4572E),
                         drift: Drift(shape: .dot, colors: colors(0xF6A21C, 0xF7C948), count: 14, rises: true),
                         fireworks: glowing((0xE8870C, 0xFFB03A), (0xD6336C, 0xFF6FA3), (0x1FA37A, 0x55E0B0), (0xC99A06, 0xFFE066)))
        case .holi:
            return style(light: (0xFDF7FA, 0xF6ECF3, 0x2C1B4E), dark: (0x171024, 0x221834, 0xF7ECF8),
                         accent: 0xB4216B, symbol: "paintpalette", garland: .bunting,
                         garlandColors: colors(0xE8368F, 0xF9A620, 0x2FB86B, 0x3A8DDE, 0x8D4FD0),
                         drift: Drift(shape: .dot, colors: colors(0xE8368F, 0xF9A620, 0x2FB86B, 0x3A8DDE)))
        case .lunarNewYear:
            return style(light: (0xFCF3E8, 0xF5E6D3, 0x5A1210), dark: (0x22090A, 0x311011, 0xF8DFA6),
                         accent: 0xB3201B, symbol: "moon.stars", garland: .lights,
                         garlandColors: colors(0xD62B1F, 0xE8B33F),
                         drift: Drift(shape: .confetti, colors: colors(0xD62B1F, 0xE8B33F)))
        case .halloween:
            return style(light: (0xF8F2EA, 0xEFE5D8, 0x2B1B3D), dark: (0x120C1A, 0x1C1328, 0xF6E6CF),
                         accent: 0xB1500A, symbol: "moon.stars", garland: .bunting,
                         garlandColors: colors(0xE8730C, 0x6B3FA0),
                         drift: Drift(shape: .petal, colors: colors(0xE8730C, 0x6B3FA0), count: 16))
        case .independenceDay:
            return style(light: (0xF8F7F4, 0xECEDF0, 0x14264D), dark: (0x0B1228, 0x131C38, 0xF3F4F8),
                         accent: 0xB22234, symbol: "star", garland: .bunting,
                         garlandColors: colors(0xB22234, 0xD9DCE3, 0x3C5BA9),
                         drift: Drift(shape: .confetti, colors: colors(0xB22234, 0x3C5BA9)))
        case .thanksgiving:
            return style(light: (0xF9F2E5, 0xF0E6D2, 0x45270F), dark: (0x1C1209, 0x291B0E, 0xF5E4C6),
                         accent: 0x99480F, symbol: "leaf", garland: .bunting,
                         garlandColors: colors(0xB5530F, 0xD99B28, 0x7A2E1D),
                         drift: Drift(shape: .petal, colors: colors(0xC4621A, 0xD99B28, 0x8F3A22), count: 18))
        case .cherryBlossom:
            return style(light: (0xFDF5F6, 0xF8EAED, 0x4A2432), dark: (0x1F1117, 0x2C1921, 0xFAE3E9),
                         accent: 0xB0426A, symbol: "camera.macro", garland: .none,
                         drift: Drift(shape: .petal, colors: colors(0xF4A9C0, 0xF7C6D4)))
        case .oktoberfest:
            return style(light: (0xF6F7F5, 0xEAEEF2, 0x10305C), dark: (0x0A1626, 0x112238, 0xEEF3FA),
                         accent: 0x1F66B0, symbol: "mug", garland: .bunting,
                         garlandColors: colors(0x2F7FD0, 0xDCE8F5),
                         drift: Drift(shape: .confetti, colors: colors(0x2F7FD0, 0xC99A2E), count: 16))
        case .bastilleDay:
            return style(light: (0xF8F7F4, 0xECEDF0, 0x0F2150), dark: (0x0A1128, 0x121B38, 0xF3F4F8),
                         accent: 0x1F46A0, symbol: "sparkles", garland: .bunting,
                         garlandColors: colors(0x2A52BE, 0xD9DCE3, 0xE1343F),
                         drift: Drift(shape: .confetti, colors: colors(0x2A52BE, 0xE1343F)))
        case .dayOfTheDead:
            return style(light: (0xFCF4EA, 0xF6E8D8, 0x35163F), dark: (0x170A1E, 0x23102C, 0xFBE9D2),
                         accent: 0xA81F6A, symbol: "camera.macro", garland: .bunting,
                         garlandColors: colors(0xE23E8C, 0xF39C12, 0x16A59A, 0x7D3C98),
                         drift: Drift(shape: .petal, colors: colors(0xF39C12, 0xF7B731)))
        case .threeKings:
            return style(light: (0xF8F4EC, 0xEFE8DA, 0x24184A), dark: (0x100C24, 0x1A1434, 0xF5EBD2),
                         accent: 0x5B3A9E, symbol: "crown", garland: .lights,
                         garlandColors: colors(0xE0B23C, 0x7B5CC4),
                         drift: Drift(shape: .dot, colors: colors(0xE0B23C), count: 18))
        case .sankranti:
            return style(light: (0xF3F8FC, 0xE6F0F8, 0x12314F), dark: (0x0A1826, 0x112437, 0xF2F6FA),
                         accent: 0xB4501A, symbol: "sun.max", garland: .bunting,
                         garlandColors: colors(0xF28C28, 0xE23E57, 0x2FA36B, 0x3A7BD5),
                         drift: Drift(shape: .kite, colors: colors(0xF28C28, 0xE23E57, 0x2FA36B, 0x3A7BD5),
                                      count: 12, rises: true))
        case .republicDay:
            // The flag: saffron, white and green, with chakra navy for controls.
            return style(light: (0xFDFDFB, 0xF4F4F0, 0x0A1A5C), dark: (0x0C1024, 0x141A33, 0xF7F7F2),
                         accent: 0x1C2C8C, symbol: "flag", garland: .ribbon,
                         garlandColors: colors(0xFF9933, 0xFFFFFF, 0x138808),
                         drift: Drift(shape: .confetti, colors: colors(0xFF9933, 0x138808), count: 18))
        case .indiaIndependenceDay:
            // The flag: saffron, white and green, with chakra navy for controls.
            return style(light: (0xFDFDFB, 0xF4F4F0, 0x0A1A5C), dark: (0x0C1024, 0x141A33, 0xF7F7F2),
                         accent: 0x1C2C8C, symbol: "flag", garland: .ribbon,
                         garlandColors: colors(0xFF9933, 0xFFFFFF, 0x138808),
                         drift: Drift(shape: .kite, colors: colors(0xFF9933, 0x138808), count: 10, rises: true))
        case .ganeshChaturthi:
            return style(light: (0xFDF3EC, 0xF7E6DA, 0x4A1C14), dark: (0x1F0D0A, 0x2D1410, 0xFAE6D2),
                         accent: 0xB3321E, symbol: "camera.macro", garland: .lights,
                         garlandColors: colors(0xF39C12, 0xF7D154, 0xD6452B),
                         drift: Drift(shape: .petal, colors: colors(0xF39C12, 0xF7B731, 0xD6452B)))
        case .dussehra:
            return style(light: (0xFCF4E8, 0xF5E7D2, 0x46180F), dark: (0x1E0C08, 0x2C130C, 0xF9E5C4),
                         accent: 0xA3360F, symbol: "flame", garland: .bunting,
                         garlandColors: colors(0xF08A1D, 0xC0301C, 0xF2C14E),
                         drift: Drift(shape: .dot, colors: colors(0xF08A1D, 0xF2C14E), rises: true))
        }
    }
}
