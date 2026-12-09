import SwiftUI
import SwiftUICalendar

struct ScrollableCalendar: View {
    @Environment(\.calendar) private var calendar

    @Binding var selectedYearMonth: Date

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // MARK: Weekday Symbols
                WeekRow { date in
                    Text(date, format: .dateTime.weekday(.narrow))
                        .font(.system(size: 12, weight: .light))
                        .foregroundStyle(calendar.isDateInWeekend(date) ? .secondary : .primary)
                }
                .background(.gray.opacity(0.1))

                Divider()

                ScrollableCalendarList(selectedYearMonth: $selectedYearMonth) { yearMonth in
                    VStack(spacing: 4) {
                        // MARK: YearMonth Symbol
                        WeekRow { date in
                            // `yearMonth` is the first day of the month, so this puts
                            // the title above the column that day falls in.
                            if weekday(of: date) == weekday(of: yearMonth) {
                                VStack {
                                    Text(yearMonth.formatted(inCalendar(.dateTime.year())))
                                        .font(.system(size: 12, weight: .bold))
                                    Text(yearMonth.formatted(inCalendar(.dateTime.month())))
                                        .font(.system(size: 24, weight: .bold))
                                }
                                .foregroundStyle(
                                    isSameMonth(yearMonth, Date.now) ? Color.accentColor : Color.primary
                                )
                            } else {
                                Spacer()
                            }
                        }

                        // MARK: Calendar Body
                        WeekList(yearMonth: yearMonth) { date in
                            let isToday = calendar.isDateInToday(date)
                            let isWeekend = calendar.isDateInWeekend(date)

                            VStack {
                                Divider()

                                ZStack {
                                    if isToday {
                                        Circle()
                                            .frame(width: 24, height: 24)
                                            .foregroundStyle(.tint)
                                    }

                                    Text(calendar.component(.day, from: date), format: .number)
                                        .font(.system(size: 12, weight: isToday ? .bold : .light))
                                        .frame(width: 24, height: 24)
                                        .foregroundStyle(
                                            isToday ? .white : isWeekend ? .secondary : .primary
                                        )
                                }
                                .frame(maxHeight: .infinity, alignment: .top)
                            }
                            .frame(height: 96)
                            .opacity(isSameMonth(date, yearMonth) ? 1 : 0)
                        }
                    }
                }
            }
            .navigationTitle(selectedYearMonth.formatted(inCalendar(.dateTime.month(.wide))))
            .toolbar {
                if !isSameMonth(selectedYearMonth, Date.now) {
                    Button("Today") {
                        withAnimation {
                            selectedYearMonth = Date.now
                        }
                    }
                }
            }
        }
    }

    private func isSameMonth(_ date: Date, _ other: Date) -> Bool {
        calendar.isDate(date, equalTo: other, toGranularity: .month)
    }

    /// Makes a format follow the calendar in the environment, as the layout does.
    private func inCalendar(_ style: Date.FormatStyle) -> Date.FormatStyle {
        var style = style
        style.calendar = calendar
        return style
    }

    private func weekday(of date: Date) -> Int {
        calendar.component(.weekday, from: date)
    }
}

#Preview {
    @Previewable @State var selectedYearMonth = Date.now
    ScrollableCalendar(selectedYearMonth: $selectedYearMonth)
}
