import SwiftUI

/// A calendar that shows one month at a time and pages sideways between months,
/// without end in either direction.
///
/// `content` builds one month. It receives the first moment of that month, so
/// it can be passed on to ``WeekList`` and formatted as the month's title.
///
/// `selectedYearMonth` follows the month on screen, and setting it scrolls to
/// the month that contains the new date.
///
/// The months and weeks follow the calendar in the environment.
public struct PagedCalendarList<Content>: View where Content: View {
    @Environment(\.calendar) private var calendar

    @Binding var selectedYearMonth: Date
    let content: (_ yearMonth: Date) -> Content

    @State private var yearMonths: [Date] = []
    @State private var isInitialRendering = true

    /// Creates a calendar that starts on the month of `selectedYearMonth`.
    ///
    /// - Parameters:
    ///   - selectedYearMonth: The month on screen. Any moment of the month
    ///     selects it; the calendar sets it to the first moment of a month.
    ///   - content: Builds one month from the first moment of that month.
    public init(
        selectedYearMonth: Binding<Date>,
        @ViewBuilder content: @escaping (_ yearMonth: Date) -> Content
    ) {
        self._selectedYearMonth = selectedYearMonth
        self.content = content
    }

    public var body: some View {
        GeometryReader { geometry in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(yearMonths, id: \.self) { yearMonth in
                        content(yearMonth)
                            .onAppear {
                                appendMonthsIfNeeded(for: yearMonth)
                                if isInitialRendering,
                                    isSameMonth(yearMonth, selectedYearMonth)
                                {
                                    isInitialRendering = false
                                }
                            }
                            .frame(width: geometry.size.width)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .defaultScrollAnchor(.center)
            .scrollPosition(
                id: isInitialRendering ? initialScrolledID : scrolledID, anchor: .center
            )
            .onAppear {
                loadMonthsIfNeeded()
            }
            .onChange(of: selectedYearMonth) {
                loadMonthsIfNeeded()
            }
            .onDisappear {
                isInitialRendering = true
                yearMonths.removeAll()
            }
        }
    }

    // MARK: - Private Methods
    private var scrolledID: Binding<Date?> {
        Binding {
            calendar.startOfMonth(for: selectedYearMonth)
        } set: { newValue in
            if let newValue {
                selectedYearMonth = newValue
            }
        }
    }

    private var initialScrolledID: Binding<Date?> {
        Binding(get: { nil }, set: { _ in })
    }

    private func isSameMonth(_ date: Date, _ other: Date) -> Bool {
        calendar.isDate(date, equalTo: other, toGranularity: .month)
    }

    private func loadMonthsIfNeeded() {
        let bufferSize = 10
        let isCurrentMonthLoaded = yearMonths.contains { isSameMonth($0, selectedYearMonth) }

        guard !isCurrentMonthLoaded else { return }

        yearMonths = calendar.months(around: selectedYearMonth, bufferSize: bufferSize)
    }

    private func appendMonthsIfNeeded(for yearMonth: Date) {
        if yearMonths.first == yearMonth,
            let previousMonth = calendar.date(byAdding: .month, value: -1, to: yearMonth)
        {
            yearMonths.insert(previousMonth, at: 0)
        }

        if yearMonths.last == yearMonth,
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: yearMonth)
        {
            yearMonths.append(nextMonth)
        }
    }
}

#Preview {
    @Previewable @State var selectedYearMonth: Date = Date.now
    let calendar = Calendar.current

    NavigationStack {
        PagedCalendarList(selectedYearMonth: $selectedYearMonth) { yearMonth in
            VStack(spacing: 0) {
                WeekRow { date in
                    Text(date, format: .dateTime.weekday(.narrow))
                        .font(.system(size: 12, weight: .light))
                }

                WeekList(yearMonth: yearMonth) { date in
                    Text(calendar.component(.day, from: date), format: .number)
                        .font(.system(size: 12, weight: .light))
                        .frame(height: 80, alignment: .top)
                        .opacity(
                            calendar.isDate(date, equalTo: yearMonth, toGranularity: .month)
                                ? 1 : 0.4
                        )
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.horizontal, 8)
        }
        .navigationTitle(selectedYearMonth.formatted(.dateTime.year().month(.wide)))
    }
}
