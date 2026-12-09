import SwiftUI

/// A row with one cell for each day of a week.
///
/// The row shows the week that contains `date`. The week starts on the first
/// weekday of the calendar in the environment, so
/// `.environment(\.calendar, calendar)` changes both the calendar and the day
/// the week starts on.
///
/// Use it for a row of weekday names as well as for a row of days:
///
/// ```swift
/// WeekRow { date in
///     Text(date, format: .dateTime.weekday(.narrow))
/// }
/// ```
public struct WeekRow<Content>: View where Content: View {
    @Environment(\.calendar) private var calendar

    let date: Date
    let content: (_ date: Date) -> Content

    /// Creates a row for the week that contains `date`.
    ///
    /// - Parameters:
    ///   - date: Any moment of the week to show. The default is now.
    ///   - content: Builds the cell for one day of the week.
    public init(
        date: Date = Date.now,
        @ViewBuilder content: @escaping (_ date: Date) -> Content
    ) {
        self.date = date
        self.content = content
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(calendar.weekDates(containing: date), id: \.self) { weekDate in
                content(weekDate)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview {
    WeekRow { date in
        Text(Calendar.current.component(.day, from: date), format: .number)
    }
}

#Preview("Weekday Symbols", traits: .sizeThatFitsLayout) {
    WeekRow { date in
        Text(date, format: .dateTime.weekday(.narrow))
            .font(.system(size: 12, weight: .light))
    }
}

#Preview("Week starting on Monday", traits: .sizeThatFitsLayout) {
    let calendar: Calendar = {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }()

    WeekRow { date in
        Text(date, format: .dateTime.weekday(.narrow))
            .font(.system(size: 12, weight: .light))
    }
    .environment(\.calendar, calendar)
}
