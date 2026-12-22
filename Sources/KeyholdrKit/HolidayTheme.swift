import Foundation

/// A theme Keyholdr can wear: a holiday, or `midnightSnow`, which is never chosen by
/// the calendar, only by hand in the Themes menu (or `KEYHOLDR_THEME=midnightSnow`).
/// The raw value is what `KEYHOLDR_THEME` takes.
public enum Holiday: String, CaseIterable, Sendable {
    case midnightSnow,
         christmas, newYear, diwali, holi, lunarNewYear, halloween, independenceDay,
         thanksgiving, cherryBlossom, oktoberfest, bastilleDay, dayOfTheDead, threeKings,
         sankranti, republicDay, indiaIndependenceDay, ganeshChaturthi, dussehra
}

/// Picks the holiday look shared by the app and the CLI. Christmas and New Year
/// show everywhere; the rest follow the Region chosen in System Settings —
/// never the user's physical location, and nothing leaves the Mac.
public enum HolidayTheme {
    /// `UserDefaults` key for the choice made in the app: `automatic`, `off`, or a
    /// `Holiday` raw value to keep that theme on. The app and the sandboxed CLI
    /// share these defaults.
    public static let preferenceKey = "holidayTheme"
    /// Follow the calendar for the holiday looks.
    public static let automatic = "automatic"
    /// What Keyholdr wears until a choice is made, and for an unknown saved value.
    public static let standard = Holiday.midnightSnow
    public static let off = "off"

    /// The holiday to draw, if any. `KEYHOLDR_THEME=classic` (off) or
    /// `KEYHOLDR_THEME=<holiday>` overrides the saved choice.
    public static func current(
        on date: Date = Date(),
        timeZone: TimeZone = .current,
        region: String? = Locale.current.region?.identifier,
        preference: String? = UserDefaults.standard.string(forKey: preferenceKey),
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Holiday? {
        let override = environment["KEYHOLDR_THEME"]?.lowercased()
        if override == "classic" { return nil }
        if let forced = Holiday.allCases.first(where: { $0.rawValue.lowercased() == override }) { return forced }

        if preference == off { return nil }
        if preference == automatic { return inSeason(on: date, timeZone: timeZone, region: region) }
        return preference.flatMap(Holiday.init(rawValue:)) ?? standard
    }

    /// What the calendar says, ignoring the opt-out and the environment.
    public static func inSeason(on date: Date, timeZone: TimeZone, region: String?) -> Holiday? {
        // Always Gregorian, whatever calendar the Mac is set to.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day, .weekday], from: date)
        let day = Day(year: parts.year!, month: parts.month!, day: parts.day!, weekday: parts.weekday!)

        if day.isWithin((12, 31), (12, 31)) || day.isWithin((1, 1), (1, 2)) { return .newYear }
        if let region, let regional = regionalHoliday(day, region: region) { return regional }
        return day.month == 12 ? .christmas : nil
    }

    private struct Day {
        let year, month, day, weekday: Int   // weekday: 1 is Sunday

        /// Inclusive (month, day) range within one year.
        func isWithin(_ first: (Int, Int), _ last: (Int, Int)) -> Bool {
            (month, day) >= first && (month, day) <= last
        }
    }

    private static func regionalHoliday(_ day: Day, region: String) -> Holiday? {
        switch region {
        case "IN":
            // Sankranti (Pongal) falls on 14 or 15 January.
            if day.isWithin((1, 13), (1, 15)) { return .sankranti }
            if day.isWithin((1, 24), (1, 26)) { return .republicDay }
            if day.isWithin((8, 13), (8, 15)) { return .indiaIndependenceDay }
            if isNear(day, ganeshDates, before: 1, after: 2) { return .ganeshChaturthi }
            if isNear(day, dussehraDates, before: 2, after: 1) { return .dussehra }
            // Diwali: two days either side. Holi: wider before, as almanacs differ by a day.
            if isNear(day, diwaliDates, before: 2, after: 2) { return .diwali }
            if isNear(day, holiDates, before: 2, after: 1) { return .holi }
        case "CN", "HK", "MO", "TW", "SG", "MY":
            if isLunarNewYear(day) { return .lunarNewYear }
        case "US":
            if day.isWithin((7, 1), (7, 4)) { return .independenceDay }
            if isThanksgivingWeek(day) { return .thanksgiving }
            if day.isWithin((10, 25), (10, 31)) { return .halloween }
        case "CA", "GB", "IE":
            if day.isWithin((10, 25), (10, 31)) { return .halloween }
        case "JP":
            if day.isWithin((3, 25), (4, 10)) { return .cherryBlossom }
        case "DE":
            if isOktoberfest(day) { return .oktoberfest }
        case "FR":
            if day.isWithin((7, 13), (7, 14)) { return .bastilleDay }
        case "ES":
            if day.isWithin((1, 3), (1, 6)) { return .threeKings }
        case "MX":
            if day.isWithin((1, 3), (1, 6)) { return .threeKings }
            if day.isWithin((10, 31), (11, 2)) { return .dayOfTheDead }
        default:
            break
        }
        return nil
    }

    // Hindu lunisolar dates have no system calendar, so they are listed
    // (Lakshmi Puja, the day colours are played, Ganesh Chaturthi and
    // Vijayadashami). Extend before 2032.
    private static let diwaliDates = [
        (2026, 11, 8), (2027, 10, 29), (2028, 10, 17), (2029, 11, 5), (2030, 10, 26), (2031, 11, 14)
    ]
    private static let holiDates = [
        (2027, 3, 22), (2028, 3, 11), (2029, 3, 1), (2030, 3, 20), (2031, 3, 9)
    ]

    private static let ganeshDates = [
        (2027, 9, 4), (2028, 8, 23), (2029, 9, 11), (2030, 9, 1), (2031, 9, 20)
    ]
    private static let dussehraDates = [
        (2027, 10, 9), (2028, 9, 27), (2029, 10, 16), (2030, 10, 6), (2031, 10, 24)
    ]

    /// Noon UTC on a Gregorian date, for whole-day arithmetic free of time zones.
    private static func noon(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private static func isNear(_ day: Day, _ dates: [(Int, Int, Int)], before: Int, after: Int) -> Bool {
        let today = noon(day.year, day.month, day.day)
        return dates.contains { date in
            let offset = Int((today.timeIntervalSince(noon(date.0, date.1, date.2)) / 86_400).rounded())
            return offset >= -before && offset <= after
        }
    }

    /// New Year's Eve through the seventh day of the first lunar month.
    private static func isLunarNewYear(_ day: Day) -> Bool {
        var chinese = Calendar(identifier: .chinese)
        chinese.timeZone = TimeZone(identifier: "Asia/Shanghai")!
        // 04:00 UTC is noon in China, on the same calendar date.
        let today = noon(day.year, day.month, day.day).addingTimeInterval(-8 * 3600)

        let lunar = chinese.dateComponents([.month, .day], from: today)
        if lunar.month == 1, lunar.isLeapMonth != true, lunar.day! <= 7 { return true }
        let tomorrow = chinese.dateComponents([.month, .day], from: today.addingTimeInterval(86_400))
        return tomorrow.month == 1 && tomorrow.day == 1 && tomorrow.isLeapMonth != true
    }

    /// Monday to Sunday around the fourth Thursday of November.
    private static func isThanksgivingWeek(_ day: Day) -> Bool {
        guard day.month == 11 else { return false }
        // 1 = Sunday … 5 = Thursday.
        let firstWeekday = (day.weekday - 1 - (day.day - 1) % 7 + 7) % 7 + 1
        let thanksgiving = 1 + (5 - firstWeekday + 7) % 7 + 21
        return (thanksgiving - 3...thanksgiving + 3).contains(day.day)
    }

    /// Opens the first Saturday after 15 September and closes on the first
    /// Sunday of October, or on 3 October if that Sunday comes before it.
    private static func isOktoberfest(_ day: Day) -> Bool {
        func weekday(_ month: Int, _ date: Int) -> Int {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = TimeZone(secondsFromGMT: 0)!
            return calendar.component(.weekday, from: noon(day.year, month, date))
        }
        let opening = 16 + (7 - weekday(9, 16)) % 7
        let closing = max(1 + (8 - weekday(10, 1)) % 7, 3)
        return day.isWithin((9, opening), (10, closing))
    }
}
