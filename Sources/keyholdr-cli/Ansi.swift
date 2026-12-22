import Darwin
import Foundation
import KeyholdrKit

/// Minimal ANSI styling for terminal output. Colors are skipped when stderr
/// isn't a tty (piped/redirected output stays plain), or when NO_COLOR is set.
enum Ansi {
    static let enabled = isatty(STDERR_FILENO) != 0 && ProcessInfo.processInfo.environment["NO_COLOR"] == nil

    static let reset = "\u{1B}[0m"
    static let dim = "\u{1B}[2m"
    static let bold = "\u{1B}[1m"

    /// Around a holiday the full-screen UI and picker take its colours.
    private static let holiday = HolidayTheme.current()

    /// Claude's warm terracotta accent, used the rest of the year.
    private static let terracotta = (215, 119, 87)
    static let classicAccent = "\u{1B}[38;2;215;119;87m"

    /// (accent text, selection bar). Text must read on dark and light terminals,
    /// and white must read on the bar.
    private static let palette: (text: (Int, Int, Int), bar: (Int, Int, Int)) = {
        switch holiday {
        case nil: return (terracotta, terracotta)
        case .midnightSnow: return ((143, 176, 224), (234, 242, 255))
        case .christmas: return ((62, 166, 104), (176, 40, 52))
        case .newYear: return ((196, 154, 46), (138, 106, 18))
        case .diwali: return ((226, 135, 28), (168, 70, 15))
        case .holi: return ((222, 70, 148), (180, 33, 107))
        case .lunarNewYear: return ((214, 148, 40), (179, 32, 27))
        case .halloween: return ((232, 115, 12), (107, 63, 160))
        case .independenceDay: return ((84, 124, 214), (178, 34, 52))
        case .thanksgiving: return ((204, 124, 40), (153, 72, 15))
        case .cherryBlossom: return ((220, 110, 150), (176, 66, 106))
        case .oktoberfest: return ((62, 140, 214), (31, 102, 176))
        case .bastilleDay: return ((84, 124, 214), (31, 70, 160))
        case .dayOfTheDead: return ((232, 140, 20), (168, 31, 106))
        case .threeKings: return ((150, 118, 214), (91, 58, 158))
        case .sankranti: return ((232, 126, 40), (180, 80, 26))
        case .republicDay, .indiaIndependenceDay: return ((232, 135, 30), (28, 44, 140))
        case .ganeshChaturthi: return ((226, 120, 40), (179, 50, 30))
        case .dussehra: return ((230, 126, 30), (163, 54, 15))
        }
    }()

    static let accent = "\u{1B}[38;2;\(palette.text.0);\(palette.text.1);\(palette.text.2)m"
    static let accentBg = "\u{1B}[48;2;\(palette.bar.0);\(palette.bar.1);\(palette.bar.2)m"
    /// Text drawn on `accentBg`.
    static let onAccent = holiday == nil ? "\u{1B}[38;2;38;38;38m"
        : holiday == .midnightSnow ? "\u{1B}[38;2;7;8;11m" : "\u{1B}[38;2;255;255;255m"
    static let green = "\u{1B}[38;5;108m"
    static let red = "\u{1B}[38;5;167m"

    static func style(_ s: String, _ codes: String...) -> String {
        guard enabled, !s.isEmpty else { return s }
        return codes.joined() + s + reset
    }
}
