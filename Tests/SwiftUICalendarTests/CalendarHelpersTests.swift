import Foundation
import Testing

@testable import SwiftUICalendar

@Suite struct CalendarHelpersTests {
    /// A Gregorian calendar in UTC whose week starts on `firstWeekday`
    /// (1 is Sunday, 2 is Monday).
    private func gregorian(firstWeekday: Int = 1) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private func date(
        _ year: Int, _ month: Int, _ day: Int, hour: Int = 0, in calendar: Calendar
    ) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    // MARK: - startOfMonth

    @Test func startOfMonthIsTheFirstMomentOfTheMonth() {
        let calendar = gregorian()

        #expect(
            calendar.startOfMonth(for: date(2026, 12, 9, hour: 15, in: calendar))
                == date(2026, 12, 1, in: calendar))
        #expect(
            calendar.startOfMonth(for: date(2026, 12, 1, in: calendar))
                == date(2026, 12, 1, in: calendar))
    }

    // MARK: - weekDates

    @Test func weekDatesStartOnSundayByDefault() {
        let calendar = gregorian()

        // 9 December 2026 is a Wednesday.
        let week = calendar.weekDates(containing: date(2026, 12, 9, hour: 15, in: calendar))

        #expect(week == (6...12).map { date(2026, 12, $0, in: calendar) })
    }

    @Test func weekDatesFollowTheFirstWeekday() {
        let calendar = gregorian(firstWeekday: 2)

        let week = calendar.weekDates(containing: date(2026, 12, 9, in: calendar))

        #expect(week == (7...13).map { date(2026, 12, $0, in: calendar) })
    }

    @Test func weekDatesCrossMonthAndYearBoundaries() {
        let calendar = gregorian()

        // 1 January 2026 is a Thursday.
        let week = calendar.weekDates(containing: date(2026, 1, 1, in: calendar))

        #expect(week.first == date(2025, 12, 28, in: calendar))
        #expect(week.last == date(2026, 1, 3, in: calendar))
        #expect(week.count == 7)
    }

    // MARK: - weekStarts

    @Test func monthThatFillsWholeWeeksHasFourWeeks() {
        let calendar = gregorian()

        // February 2026 starts on a Sunday and has 28 days.
        let weeks = calendar.weekStarts(inMonthOf: date(2026, 2, 14, in: calendar))

        #expect(weeks == [1, 8, 15, 22].map { date(2026, 2, $0, in: calendar) })
    }

    @Test func sameMonthHasFiveWeeksWhenTheWeekStartsOnMonday() {
        let calendar = gregorian(firstWeekday: 2)

        let weeks = calendar.weekStarts(inMonthOf: date(2026, 2, 14, in: calendar))

        #expect(
            weeks
                == [date(2026, 1, 26, in: calendar)]
                + [2, 9, 16, 23].map { date(2026, 2, $0, in: calendar) })
    }

    @Test func monthThatStartsOnTheLastDayOfAWeekHasSixWeeks() {
        let calendar = gregorian()

        // August 2026 starts on a Saturday and has 31 days.
        let weeks = calendar.weekStarts(inMonthOf: date(2026, 8, 1, in: calendar))

        #expect(
            weeks
                == [date(2026, 7, 26, in: calendar)]
                + [2, 9, 16, 23, 30].map { date(2026, 8, $0, in: calendar) })
    }

    @Test(arguments: 1...12)
    func everyDayOfAMonthIsInOneOfItsWeeks(month: Int) {
        for firstWeekday in 1...7 {
            let calendar = gregorian(firstWeekday: firstWeekday)
            let start = date(2026, month, 1, in: calendar)
            let days = calendar.range(of: .day, in: .month, for: start)!

            let shown = calendar.weekStarts(inMonthOf: start)
                .flatMap { calendar.weekDates(containing: $0) }

            #expect(shown.count == Set(shown).count)
            #expect(shown == shown.sorted())
            for day in days {
                #expect(shown.contains(date(2026, month, day, in: calendar)))
            }
            // No row lies wholly outside the month.
            #expect(calendar.isDate(shown[6], equalTo: start, toGranularity: .month))
            #expect(calendar.isDate(shown[shown.count - 7], equalTo: start, toGranularity: .month))
        }
    }

    // MARK: - months(around:)

    @Test func monthsAroundAreConsecutiveStartsOfMonths() {
        let calendar = gregorian()

        // The 31st, so that adding a month to the date itself would skip or
        // repeat months.
        let months = calendar.months(around: date(2026, 1, 31, in: calendar), bufferSize: 2)

        #expect(
            months == [
                date(2025, 11, 1, in: calendar),
                date(2025, 12, 1, in: calendar),
                date(2026, 1, 1, in: calendar),
                date(2026, 2, 1, in: calendar),
                date(2026, 3, 1, in: calendar),
            ])
    }

    @Test func monthsAroundWithNoBufferIsTheMonthItself() {
        let calendar = gregorian()

        #expect(
            calendar.months(around: date(2026, 12, 9, in: calendar), bufferSize: 0)
                == [date(2026, 12, 1, in: calendar)])
    }

    // MARK: - Other calendars

    @Test(arguments: [
        Calendar.Identifier.hebrew, .islamicUmmAlQura, .japanese, .buddhist, .chinese,
    ])
    func otherCalendarsGiveWholeWeeksAndDistinctMonths(identifier: Calendar.Identifier) {
        var calendar = Calendar(identifier: identifier)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let now = Date(timeIntervalSince1970: 1_800_000_000)

        let months = calendar.months(around: now, bufferSize: 12)
        #expect(months.count == 25)
        #expect(months == months.sorted())
        #expect(Set(months).count == 25)

        for month in months {
            #expect(calendar.startOfMonth(for: month) == month)

            let weeks = calendar.weekStarts(inMonthOf: month)
            #expect((4...6).contains(weeks.count))
            for week in weeks {
                #expect(calendar.weekDates(containing: week).count == 7)
            }
        }
    }
}
