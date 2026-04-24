//
//  TodayView.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 11.04.2026.
//

import SwiftUI
import SwiftData

// MARK: – Streak Milestones

struct StreakMilestone {
    let days: Int
    let title: String
    let emoji: String
    var userDefaultsKey: String { "milestone_shown_\(days)" }
}

enum StreakMilestones {
    static let all: [StreakMilestone] = [
        StreakMilestone(days: 3,   title: "Getting Started",  emoji: "🌱"),
        StreakMilestone(days: 7,   title: "One Week Strong",   emoji: "🔥"),
        StreakMilestone(days: 14,  title: "Two Week Warrior",  emoji: "⚡"),
        StreakMilestone(days: 30,  title: "Monthly Master",    emoji: "🏆"),
        StreakMilestone(days: 60,  title: "Unstoppable",       emoji: "💎"),
        StreakMilestone(days: 100, title: "Legendary",         emoji: "🌟"),
    ]

    static func unshownMilestone(for streak: Int) -> StreakMilestone? {
        all
            .filter { streak == $0.days }
            .first { !UserDefaults.standard.bool(forKey: $0.userDefaultsKey) }
    }

    static func markShown(_ milestone: StreakMilestone) {
        UserDefaults.standard.set(true, forKey: milestone.userDefaultsKey)
    }

    static func highestAchieved(for streak: Int) -> StreakMilestone? {
        all.filter { streak >= $0.days }.last
    }
}

// MARK: – Today View

struct TodayView: View {

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyEntry.date, order: .reverse) private var entries: [DailyEntry]

    @State private var answer1 = ""
    @State private var answer2 = ""
    @State private var answer3 = ""
    @State private var isEditing = false
    @State private var showCheckmark = false
    @State private var toastMilestone: StreakMilestone? = nil

    private let questions = [
        "What did I learn today?",
        "What went well today?",
        "What would I do differently?"
    ]

    private var todayEntry: DailyEntry? {
        entries.first { Calendar.current.isDateInToday($0.date) }
    }

    private var currentStreak: Int {
        let cal = Calendar.current
        let sortedDates = entries
            .map { cal.startOfDay(for: $0.date) }
            .sorted(by: >)
        guard !sortedDates.isEmpty else { return 0 }
        var streak = 0
        var checking = cal.startOfDay(for: Date())
        for date in sortedDates {
            if date == checking {
                streak += 1
                checking = cal.date(byAdding: .day, value: -1, to: checking)!
            } else if date < checking {
                break
            }
        }
        return streak
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    headerSection
                    questionsSection
                    actionButton
                    quoteSection
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
            .background(Color("Cream").ignoresSafeArea())
            .onAppear(perform: loadTodayEntry)
            .onChange(of: todayEntry) { _, _ in loadTodayEntry() }

            if showCheckmark {
                checkmarkOverlay
            }

            if let milestone = toastMilestone {
                toastBanner(milestone)
                    .zIndex(10)
            }
        }
    }

    // MARK: – Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date(), format: .dateTime.weekday(.wide))
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color("Terracotta"))
                .textCase(.uppercase)
                .kerning(1)
            Text(Date(), format: .dateTime.month(.wide).day())
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(Color.primary)
            streakLabel
                .padding(.top, 2)
        }
    }

    @ViewBuilder
    private var streakLabel: some View {
        if currentStreak > 0 {
            let badge = StreakMilestones.highestAchieved(for: currentStreak)
            let suffix = badge.map { " \($0.emoji)" } ?? ""
            let label = "🔥 \(currentStreak) day streak\(suffix)"
            Text(verbatim: label)
                .font(.system(size: 13))
                .foregroundStyle(Color.secondary)
        } else {
            Text(verbatim: "Start your streak today")
                .font(.system(size: 13))
                .foregroundStyle(Color.secondary)
        }
    }

    // MARK: – Questions

    private var questionsSection: some View {
        VStack(spacing: 28) {
            questionBlock(index: 0, text: $answer1)
            questionBlock(index: 1, text: $answer2)
            questionBlock(index: 2, text: $answer3)
        }
    }

    @ViewBuilder
    private func questionBlock(index: Int, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(questions[index])
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.primary)

            let isReadOnly = todayEntry != nil && !isEditing

            if isReadOnly {
                Text(text.wrappedValue.isEmpty ? "—" : text.wrappedValue)
                    .font(.system(size: 15))
                    .foregroundStyle(text.wrappedValue.isEmpty ? Color.secondary : Color.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color("Cream"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                    )
            } else {
                TextField("Write your answer…", text: text, axis: .vertical)
                    .font(.system(size: 15))
                    .lineLimit(3...6)
                    .padding(14)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color("Terracotta").opacity(0.4), lineWidth: 1)
                    )
            }
        }
    }

    // MARK: – Action Button

    @ViewBuilder
    private var actionButton: some View {
        if let entry = todayEntry, !isEditing {
            HStack(spacing: 12) {
                Spacer()
                Button {
                    isEditing = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color("Terracotta"))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color("Terracotta"), lineWidth: 1.5)
                        )
                }
                Spacer()
                let _ = entry // silence unused warning
            }
        } else {
            Button(action: saveEntry) {
                Text("Save")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color("Terracotta"))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(answer1.trimmingCharacters(in: .whitespaces).isEmpty &&
                      answer2.trimmingCharacters(in: .whitespaces).isEmpty &&
                      answer3.trimmingCharacters(in: .whitespaces).isEmpty)
            .opacity(answer1.isEmpty && answer2.isEmpty && answer3.isEmpty ? 0.5 : 1)
        }
    }

    // MARK: – Toast Banner

    private func toastBanner(_ milestone: StreakMilestone) -> some View {
        let message = "Achievement unlocked: \(milestone.emoji) \(milestone.title)"
        return VStack {
            Text(verbatim: message)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color("Terracotta"))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .transition(.move(edge: .top).combined(with: .opacity))
            Spacer()
        }
    }

    // MARK: – Checkmark Overlay

    private var checkmarkOverlay: some View {
        Image(systemName: "checkmark.circle.fill")
            .font(.system(size: 72))
            .foregroundStyle(Color("Terracotta"))
            .transition(.asymmetric(
                insertion: .scale(scale: 0.4).combined(with: .opacity),
                removal: .scale(scale: 1.2).combined(with: .opacity)
            ))
    }

    // MARK: – Quote

    private var quoteSection: some View {
        let quote = QuoteProvider.today
        let quoteText = "\u{201C}\(quote.text)\u{201D}"
        let attribution = "— \(quote.author)"
        return VStack(spacing: 4) {
            Text(verbatim: quoteText)
                .font(.system(size: 13, weight: .regular).italic())
                .foregroundStyle(Color.secondary.opacity(0.8))
                .multilineTextAlignment(.center)
            Text(verbatim: attribution)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Color.secondary.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: – Logic

    private func loadTodayEntry() {
        if let entry = todayEntry {
            answer1 = entry.answer1
            answer2 = entry.answer2
            answer3 = entry.answer3
            isEditing = false
        } else {
            answer1 = ""
            answer2 = ""
            answer3 = ""
            isEditing = false
        }
    }

    private func saveEntry() {
        if let entry = todayEntry {
            entry.answer1 = answer1
            entry.answer2 = answer2
            entry.answer3 = answer3
        } else {
            let entry = DailyEntry(
                date: Date(),
                answer1: answer1,
                answer2: answer2,
                answer3: answer3
            )
            modelContext.insert(entry)
        }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
        let streakAfterSave = currentStreak + (todayEntry == nil ? 1 : 0)
        let milestone = StreakMilestones.unshownMilestone(for: streakAfterSave)
        if let milestone {
            StreakMilestones.markShown(milestone)
            let unlockDateKey = "milestone_unlock_date_\(milestone.days)"
            if UserDefaults.standard.object(forKey: unlockDateKey) == nil {
                UserDefaults.standard.set(Date(), forKey: unlockDateKey)
            }
        }
        withAnimation(.spring(duration: 0.35)) {
            showCheckmark = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation(.easeOut(duration: 0.25)) { showCheckmark = false }
            isEditing = false
            if let milestone {
                withAnimation(.spring(duration: 0.4)) { toastMilestone = milestone }
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    withAnimation(.easeOut(duration: 0.3)) { toastMilestone = nil }
                }
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: DailyEntry.self, configurations: config)
    TodayView()
        .modelContainer(container)
}
