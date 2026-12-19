import Foundation
import Testing
@testable import KeyholdrKit

@Suite struct HolidayThemeTests {
    private let utc = TimeZone(identifier: "UTC")!

    private func date(_ day: String) -> Date {
        ISO8601DateFormatter().date(from: day + "T12:00:00Z")!
    }

    private func holiday(_ day: String, _ region: String?) -> Holiday? {
        HolidayTheme.inSeason(on: date(day), timeZone: utc, region: region)
    }

    @Test func christmasAndNewYearShowEverywhere() {
        #expect(holiday("2026-11-30", nil) == nil)
        #expect(holiday("2026-12-01", nil) == .christmas)
        #expect(holiday("2026-12-30", "IN") == .christmas)
        #expect(holiday("2026-12-31", "US") == .newYear)
        #expect(holiday("2027-01-02", nil) == .newYear)
        #expect(holiday("2027-01-03", nil) == nil)
    }

    @Test func listedAndLunarDates() {
        #expect(holiday("2027-10-27", "IN") == .diwali)
        #expect(holiday("2027-10-31", "IN") == .diwali)
        #expect(holiday("2027-11-01", "IN") == nil)
        #expect(holiday("2027-03-22", "IN") == .holi)
        #expect(holiday("2027-02-05", "SG") == .lunarNewYear)  // eve of 6 February
        #expect(holiday("2027-02-12", "CN") == .lunarNewYear)  // seventh day
        #expect(holiday("2027-02-13", "CN") == nil)
        #expect(holiday("2027-02-06", "US") == nil)
    }

    @Test func indianHolidays() {
        #expect(holiday("2027-01-14", "IN") == .sankranti)
        #expect(holiday("2027-01-26", "IN") == .republicDay)
        #expect(holiday("2027-01-27", "IN") == nil)
        #expect(holiday("2027-08-15", "IN") == .indiaIndependenceDay)
        #expect(holiday("2027-09-04", "IN") == .ganeshChaturthi)
        #expect(holiday("2027-10-09", "IN") == .dussehra)
        #expect(holiday("2027-01-26", "US") == nil)
    }

    @Test func weekdayRules() {
        #expect(holiday("2027-11-21", "US") == nil)
        #expect(holiday("2027-11-22", "US") == .thanksgiving)  // Thursday is the 25th
        #expect(holiday("2027-11-28", "US") == .thanksgiving)
        #expect(holiday("2027-09-17", "DE") == nil)
        #expect(holiday("2027-09-18", "DE") == .oktoberfest)
        #expect(holiday("2027-10-03", "DE") == .oktoberfest)
        #expect(holiday("2027-10-04", "DE") == nil)
    }

    @Test func fixedRegionalDates() {
        #expect(holiday("2027-07-04", "US") == .independenceDay)
        #expect(holiday("2027-10-31", "GB") == .halloween)
        #expect(holiday("2027-04-01", "JP") == .cherryBlossom)
        #expect(holiday("2027-07-14", "FR") == .bastilleDay)
        #expect(holiday("2027-01-06", "ES") == .threeKings)
        #expect(holiday("2027-11-01", "MX") == .dayOfTheDead)
        #expect(holiday("2027-07-04", "FR") == nil)
    }

    @Test func savedChoiceAndEnvironmentOverride() {
        func current(_ day: String, _ preference: String? = nil, env: String? = nil) -> Holiday? {
            HolidayTheme.current(on: date(day), timeZone: utc, region: nil, preference: preference,
                                 environment: env.map { ["KEYHOLDR_THEME": $0] } ?? [:])
        }
        // Nothing chosen (or something unknown): the standard look, whatever the date.
        #expect(current("2026-12-10") == .midnightSnow)
        #expect(current("2026-06-10") == .midnightSnow)
        #expect(current("2026-12-10", "nonsense") == .midnightSnow)
        // "Follow the Calendar" brings the holidays back.
        #expect(current("2026-12-10", HolidayTheme.automatic) == .christmas)
        #expect(current("2026-06-10", HolidayTheme.automatic) == nil)
        #expect(current("2026-12-10", HolidayTheme.off) == nil)
        #expect(current("2026-06-10", "diwali") == .diwali)
        #expect(current("2026-06-10", "midnightSnow") == .midnightSnow)
        #expect(Holiday.allCases.first == .midnightSnow)
        #expect(current("2026-12-10", "diwali", env: "classic") == nil)
        #expect(current("2026-12-10", HolidayTheme.off, env: "lunarNewYear") == .lunarNewYear)
    }
}
