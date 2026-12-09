# swiftui-calendar 📆

Build your own calendars with SwiftUI.

[![Swift Version](https://img.shields.io/badge/Swift-6.1-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS%20|%20macOS%20|%20tvOS%20|%20watchOS%20|%20visionOS-lightgrey.svg)](https://developer.apple.com)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![CI](https://github.com/Chiji1108/swiftui-calendar/actions/workflows/ci.yml/badge.svg)](https://github.com/Chiji1108/swiftui-calendar/actions/workflows/ci.yml)

## Requirements 🔧

All versions listed are minimum required (or later versions).

| Platform | Version |
| -------- | ------- |
| Swift    | 6.1     |
| iOS      | 17.0    |
| macOS    | 14.0    |
| tvOS     | 17.0    |
| watchOS  | 10.0    |
| visionOS | 1.0     |

## Features ✨

Many calendar libraries wrap UIKit or bring their own layout engine. This one is plain SwiftUI: `ScrollView`, lazy stacks and the scroll APIs of iOS 17, with no dependencies. The rest follows from that:

- 🎨 Every cell is your own SwiftUI view, so there is no styling API to learn and no limit on the design
- 🔄 Infinite scrolling, sideways (paged) or up and down (scrollable)
- 📊 Month and week views from the same building blocks
- 🌍 Any calendar, not only the Gregorian one, and any first day of the week
- 🗣️ Weekday and month names in the user's language
- 🌓 Dark mode, Dynamic Type and accessibility work as in the rest of your app, because the cells are yours
- 📈 Months are built lazily, as they scroll into view

## Installation 💻

### Swift Package Manager

Add the following to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/Chiji1108/swiftui-calendar.git", from: "2.0.0")
]
```

In Xcode, choose **File > Add Package Dependencies…** and enter the same URL.

## Usage 🚀

The package gives you four views. You decide what a day looks like; they lay the days out.

| View                     | What it lays out                                              |
| ------------------------ | ------------------------------------------------------------- |
| `WeekRow`                | The seven days of one week, in a row                          |
| `WeekList`               | The weeks of one month, as a column of `WeekRow`s             |
| `PagedCalendarList`      | Months without end, one per page, swiped sideways             |
| `ScrollableCalendarList` | Months without end, one below the other, scrolled up and down |

A month view with a row of weekday names takes this much:

```swift
import SwiftUI
import SwiftUICalendar

struct MonthView: View {
    @Environment(\.calendar) private var calendar
    @State private var selectedYearMonth = Date.now

    var body: some View {
        PagedCalendarList(selectedYearMonth: $selectedYearMonth) { yearMonth in
            VStack {
                WeekRow { date in
                    Text(date, format: .dateTime.weekday(.narrow))
                }

                WeekList(yearMonth: yearMonth) { date in
                    Text(calendar.component(.day, from: date), format: .number)
                        .opacity(
                            calendar.isDate(date, equalTo: yearMonth, toGranularity: .month)
                                ? 1 : 0.4
                        )
                }
            }
        }
    }
}
```

- `selectedYearMonth` follows the month on screen. Set it to scroll to another month.
- `yearMonth` is the first moment of the month being built.
- `date` is the start of one day. A `WeekList` shows whole weeks, so its first and last rows can hold days of the neighboring months; the example above dims them.

The package adds nothing to `Date` or `Calendar`. Inside your cells, use Foundation as usual: `calendar.isDateInToday(date)`, `calendar.isDateInWeekend(date)`, `calendar.component(.day, from: date)`, `date.formatted(...)`.

### Calendar and first day of the week

The views read the calendar from the SwiftUI environment. By default that is the one the user chose in Settings, including their first day of the week. To choose yourself, set it on any view above the calendar:

```swift
var calendar = Calendar(identifier: .gregorian)
calendar.firstWeekday = 2  // Monday

MonthView()
    .environment(\.calendar, calendar)
```

Read the same calendar in your cells with `@Environment(\.calendar)`, as the example above does, so that your cells and the layout agree.

Formatting is the one place where that takes an extra step. `date.formatted(...)` and `Text(date, format:)` use the calendar of the format, which is the user's unless you set it. With another calendar in the environment, give it to the format, or a month title can name a month of a different calendar than the one laid out:

```swift
var monthTitle = Date.FormatStyle.dateTime.month(.wide)
monthTitle.calendar = calendar

Text(yearMonth, format: monthTitle)
```

### Documentation

Every public type has documentation comments. In Xcode, Option-click a type, or choose **Product > Build Documentation**.

## Example 📝

The [Example](Example/SwiftUICalendarExample) app contains both calendars below. It uses the package from this checkout, so changes you make to the package show up in the app.

### ScrollableCalendar

![Simulator Screen Recording - iPhone 16 Pro - 2025-04-11 at 14 59 30](https://github.com/user-attachments/assets/7e6f6272-57be-46d9-a867-348374704067)

<details>
<summary>code</summary>

```swift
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
```

</details>

### PagedCalendar

![Simulator Screen Recording - iPhone 16 Pro - 2025-04-11 at 14 56 57](https://github.com/user-attachments/assets/671b7f39-63b4-4491-a5ad-ddc6738c5d81)

<details>
<summary>code</summary>

```swift
import SwiftUI
import SwiftUICalendar

struct PagedCalendar: View {
    @Environment(\.calendar) private var calendar

    @Binding var selectedYearMonth: Date

    var body: some View {
        NavigationStack {
            PagedCalendarList(selectedYearMonth: $selectedYearMonth) { yearMonth in
                VStack(spacing: 0) {
                    // MARK: Weekday Symbols
                    WeekRow { date in
                        Text(date, format: .dateTime.weekday(.narrow))
                            .font(.system(size: 12, weight: .light))
                    }

                    // MARK: Calendar Body
                    WeekList(yearMonth: yearMonth) { date in
                        ZStack {
                            if calendar.isDateInToday(date) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.gray.opacity(0.2))
                            }

                            Text(calendar.component(.day, from: date), format: .number)
                                .padding(4)
                                .font(.system(size: 12, weight: .light))
                                .frame(maxHeight: .infinity, alignment: .top)
                        }
                        .frame(height: 80)
                        .opacity(isSameMonth(date, yearMonth) ? 1 : 0.4)
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.horizontal, 8)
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
}

#Preview {
    @Previewable @State var selectedYearMonth = Date.now
    PagedCalendar(selectedYearMonth: $selectedYearMonth)
}
```

</details>

## Migrating from 1.x 🔀

2.0 removes the public extension on `Date`. Its short names (`year`, `day`, `isToday`, …) could collide with an app's own extensions, and they always used `Calendar.current`. Replace them with Foundation, using the calendar from the environment:

| 1.x                                  | 2.0                                                                |
| ------------------------------------ | ------------------------------------------------------------------ |
| `date.year`, `date.month`, `date.day` | `calendar.component(.year, from: date)`, and so on                 |
| `date.weekday`, `date.weekOfMonth`   | `calendar.component(.weekday, from: date)`                         |
| `date.isToday`                       | `calendar.isDateInToday(date)`                                     |
| `date.isWeekend`                     | `calendar.isDateInWeekend(date)`                                   |
| `date.isInSameYearMonth(other)`      | `calendar.isDate(date, equalTo: other, toGranularity: .month)`     |
| `date.startOfMonth`                  | `calendar.dateInterval(of: .month, for: date)?.start`              |
| `date.startOfWeek`                   | `calendar.dateInterval(of: .weekOfYear, for: date)?.start`         |
| `date.monthSymbol(.full)`            | `date.formatted(.dateTime.month(.wide))`                           |
| `date.weekdaySymbol(.veryShort)`     | `date.formatted(.dateTime.weekday(.narrow))`                       |
| `date.weekDates`, `date.weeksInMonth`, `date.monthsAround(bufferSize:)` | No replacement; the views do this for you |

Two things behave differently:

- The views follow `\.calendar` from the environment instead of `Calendar.current`. Unless you set it, the two are the same.
- `PagedCalendarList` and `ScrollableCalendarList` pass the first moment of the month to `content`. In 1.x the day and time were those of `selectedYearMonth`.

## License 📄

This project is available under the MIT license. See the [LICENSE](LICENSE) file for more info.

## Support and Contribution 🤝

If you find a bug or have a feature request, please open an issue. Pull requests are welcome!

---

Made with ❤️ in Swift
