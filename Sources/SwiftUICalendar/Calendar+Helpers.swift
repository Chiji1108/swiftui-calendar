import Foundation

// The date arithmetic behind the views. It stays internal so that importing
// the package adds nothing to `Date` or `Calendar` in the app that uses it.
extension Calendar {
    /// Returns the first moment of the month that contains `date`.
    func startOfMonth(for date: Date) -> Date {
        dateInterval(of: .month, for: date)?.start ?? date
    }

    /// Returns the first moment of the week that contains `date`.
    ///
    /// The week starts on this calendar's `firstWeekday`.
    func startOfWeek(for date: Date) -> Date {
        dateInterval(of: .weekOfYear, for: date)?.start ?? date
    }

    /// Returns every day of the week that contains `date`, starting with the
    /// first day of that week.
    func weekDates(containing date: Date) -> [Date] {
        let start = startOfWeek(for: date)

        return (0..<weekdaySymbols.count).compactMap { day in
            self.date(byAdding: .day, value: day, to: start)
        }
    }

    /// Returns the start of every week that has at least one day in the month
    /// that contains `date`, in order.
    func weekStarts(inMonthOf date: Date) -> [Date] {
        guard let month = dateInterval(of: .month, for: date) else { return [] }

        var weeks: [Date] = []
        var week = startOfWeek(for: month.start)

        while week < month.end {
            weeks.append(week)

            guard let next = self.date(byAdding: .weekOfYear, value: 1, to: week), next > week
            else { break }

            week = next
        }

        return weeks
    }

    /// Returns the start of the month that contains `date`, of the
    /// `bufferSize` months before it and of the `bufferSize` months after it,
    /// in order.
    func months(around date: Date, bufferSize: Int) -> [Date] {
        let start = startOfMonth(for: date)

        return (-bufferSize...bufferSize).compactMap { month in
            self.date(byAdding: .month, value: month, to: start)
        }
    }
}
