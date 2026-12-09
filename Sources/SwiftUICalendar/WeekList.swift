import SwiftUI

/// The weeks of one month, as a column of ``WeekRow``s.
///
/// Every week that has a day in the month is shown in full, so the first and
/// the last row can hold days of the neighboring months. To tell them apart
/// in `content`, compare the day with the month:
///
/// ```swift
/// WeekList(yearMonth: yearMonth) { date in
///     Text(calendar.component(.day, from: date), format: .number)
///         .opacity(calendar.isDate(date, equalTo: yearMonth, toGranularity: .month) ? 1 : 0.4)
/// }
/// ```
public struct WeekList<Content>: View where Content: View {
    @Environment(\.calendar) private var calendar

    let yearMonth: Date
    let content: (_ date: Date) -> Content

    /// Creates the weeks of the month that contains `yearMonth`.
    ///
    /// - Parameters:
    ///   - yearMonth: Any moment of the month to show.
    ///   - content: Builds the cell for one day.
    public init(
        yearMonth: Date,
        @ViewBuilder content: @escaping (_ date: Date) -> Content
    ) {
        self.yearMonth = yearMonth
        self.content = content
    }

    public var body: some View {
        VStack {
            ForEach(calendar.weekStarts(inMonthOf: yearMonth), id: \.self) { startOfWeek in
                WeekRow(date: startOfWeek) { date in
                    content(date)
                }
            }
        }
    }
}

#Preview {
    WeekList(yearMonth: Date.now) { date in
        Text(Calendar.current.component(.day, from: date), format: .number)
    }
}
