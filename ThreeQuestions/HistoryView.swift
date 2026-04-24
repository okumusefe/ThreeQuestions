//
//  HistoryView.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 11.04.2026.
//

import SwiftUI
import SwiftData

// MARK: – Monthly Calendar Grid (no navigation — owned by parent)

struct MonthCalendarView: View {

    let entries: [DailyEntry]
    let displayedMonth: Date
    let onSelectEntry: (DailyEntry) -> Void

    private let cal = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    private let weekdayHeaders = ["S", "M", "T", "W", "T", "F", "S"]
    private let terracotta = Color(red: 0.757, green: 0.478, blue: 0.353)

    private var daysInGrid: [Date?] {
        guard let monthInterval = cal.dateInterval(of: .month, for: displayedMonth),
              let firstWeekday = cal.dateComponents([.weekday], from: monthInterval.start).weekday
        else { return [] }
        let leadingBlanks = (firstWeekday - cal.firstWeekday + 7) % 7
        let range = cal.range(of: .day, in: .month, for: displayedMonth)!
        var days: [Date?] = Array(repeating: nil, count: leadingBlanks)
        for day in range {
            days.append(cal.date(bySetting: .day, value: day, of: displayedMonth))
        }
        let trailing = (7 - days.count % 7) % 7
        days += Array(repeating: nil, count: trailing)
        return days
    }

    private func entry(for date: Date) -> DailyEntry? {
        entries.first { cal.isDate($0.date, inSameDayAs: date) }
    }

    var body: some View {
        VStack(spacing: 12) {
            weekdayRow
            daysGrid
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 14)
    }

    private var weekdayRow: some View {
        LazyVGrid(columns: columns, spacing: 0) {
            ForEach(weekdayHeaders, id: \.self) { label in
                Text(verbatim: label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.secondary.opacity(0.6))
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 6)
            }
        }
    }

    private var daysGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Array(daysInGrid.enumerated()), id: \.offset) { _, date in
                if let date {
                    dayCell(date)
                } else {
                    Color.clear.frame(height: 34)
                }
            }
        }
    }

    @ViewBuilder
    private func dayCell(_ date: Date) -> some View {
        let isFuture = date > cal.startOfDay(for: Date())
        let isToday  = cal.isDateInToday(date)
        let e        = entry(for: date)
        let hasFill  = e != nil && !isFuture

        if let e, hasFill {
            Button { onSelectEntry(e) } label: {
                circle(day: date, hasFill: true, isToday: isToday, isFuture: false)
            }
            .buttonStyle(.plain)
        } else {
            circle(day: date, hasFill: false, isToday: isToday, isFuture: isFuture)
        }
    }

    private func circle(day: Date, hasFill: Bool, isToday: Bool, isFuture: Bool) -> some View {
        let dayNumber = cal.component(.day, from: day)
        return ZStack {
            Circle()
                .fill(hasFill ? terracotta : Color.clear)
                .frame(width: 34, height: 34)
            if !hasFill && !isFuture {
                Circle()
                    .strokeBorder(
                        isToday ? terracotta : Color.secondary.opacity(0.2),
                        lineWidth: isToday ? 1.5 : 1
                    )
                    .frame(width: 34, height: 34)
            }
            Text(verbatim: "\(dayNumber)")
                .font(.system(size: 13, weight: hasFill ? .semibold : .regular))
                .foregroundStyle(
                    hasFill  ? .white :
                    isFuture ? Color.secondary.opacity(0.3) :
                    isToday  ? terracotta : Color.primary
                )
        }
        .frame(height: 34)
    }
}

// MARK: – History View

struct HistoryView: View {

    @Query(sort: \DailyEntry.date, order: .reverse) private var entries: [DailyEntry]
    @State private var displayedMonth: Date = Calendar.current.startOfMonth(for: Date())
    @State private var selectedEntry: DailyEntry?

    private let cal = Calendar.current
    private let terracotta = Color(red: 0.757, green: 0.478, blue: 0.353)

    private var isCurrentMonth: Bool {
        cal.isDate(displayedMonth, equalTo: Date(), toGranularity: .month)
    }

    private var monthTitle: String {
        displayedMonth.formatted(.dateTime.month(.wide).year())
    }

    private var monthEntries: [DailyEntry] {
        entries.filter { cal.isDate($0.date, equalTo: displayedMonth, toGranularity: .month) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                monthNavigator
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color("Cream"))

                List {
                    Section {
                        MonthCalendarView(
                            entries: entries,
                            displayedMonth: displayedMonth,
                            onSelectEntry: { selectedEntry = $0 }
                        )
                        .listRowBackground(Color("Cream"))
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets())
                    }

                    if monthEntries.isEmpty {
                        Section {
                            Text(verbatim: "No entries this month.")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 20)
                                .listRowBackground(Color("Cream"))
                                .listRowSeparator(.hidden)
                        }
                    } else {
                        Section {
                            ForEach(monthEntries) { entry in
                                NavigationLink(destination: EntryDetailView(entry: entry)) {
                                    entryRow(entry)
                                }
                                .listRowBackground(Color("Cream"))
                                .listRowSeparatorTint(Color.secondary.opacity(0.2))
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .background(Color("Cream"))
                .scrollContentBackground(.hidden)
            }
            .background(Color("Cream").ignoresSafeArea())
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(item: $selectedEntry) { entry in
                EntryDetailView(entry: entry)
            }
        }
    }

    private var monthNavigator: some View {
        HStack {
            Button {
                displayedMonth = cal.date(byAdding: .month, value: -1, to: displayedMonth)!
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(terracotta)
                    .frame(width: 36, height: 36)
            }
            Spacer()
            Text(verbatim: monthTitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.primary)
            Spacer()
            Button {
                displayedMonth = cal.date(byAdding: .month, value: 1, to: displayedMonth)!
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isCurrentMonth ? terracotta.opacity(0.3) : terracotta)
                    .frame(width: 36, height: 36)
            }
            .disabled(isCurrentMonth)
        }
    }

    private func entryRow(_ entry: DailyEntry) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(entry.date, format: .dateTime.weekday(.wide).month(.wide).day().year())
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color("Terracotta"))
            let preview = entry.answer1.trimmingCharacters(in: .whitespacesAndNewlines)
            Text(verbatim: preview.isEmpty ? "No answer recorded." : preview)
                .font(.system(size: 14))
                .foregroundStyle(Color.secondary)
                .lineLimit(1)
        }
        .padding(.vertical, 6)
    }
}

// MARK: – Calendar extension

extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let comps = dateComponents([.year, .month], from: date)
        return self.date(from: comps) ?? date
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: DailyEntry.self, configurations: config)
    HistoryView()
        .modelContainer(container)
}
