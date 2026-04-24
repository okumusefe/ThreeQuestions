//
//  AchievementsView.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 12.04.2026.
//

import SwiftUI
import SwiftData

struct AchievementsView: View {

    @Query(sort: \DailyEntry.date, order: .reverse) private var entries: [DailyEntry]

    private var currentStreak: Int {
        let cal = Calendar.current
        let sorted = entries.map { cal.startOfDay(for: $0.date) }.sorted(by: >)
        guard !sorted.isEmpty else { return 0 }
        var streak = 0
        var checking = cal.startOfDay(for: Date())
        for date in sorted {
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
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    let streakLabel = "Current streak: \(currentStreak) day\(currentStreak == 1 ? "" : "s")"
                    Text(verbatim: streakLabel)
                        .font(.system(size: 14))
                        .foregroundStyle(Color.secondary)
                        .padding(.top, 4)

                    ForEach(StreakMilestones.all, id: \.days) { milestone in
                        BadgeCard(milestone: milestone, currentStreak: currentStreak)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(Color("Cream").ignoresSafeArea())
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: – Badge Card

private struct BadgeCard: View {

    let milestone: StreakMilestone
    let currentStreak: Int

    private let terracotta = Color(red: 0.757, green: 0.478, blue: 0.353)

    private var isUnlocked: Bool { currentStreak >= milestone.days }

    private var unlockDate: Date? {
        guard isUnlocked else { return nil }
        let key = "milestone_unlock_date_\(milestone.days)"
        return UserDefaults.standard.object(forKey: key) as? Date
    }

    private var daysToGo: Int { milestone.days - currentStreak }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Text(verbatim: milestone.emoji)
                    .font(.system(size: 40))
                    .opacity(isUnlocked ? 1 : 0.25)

                if !isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.secondary.opacity(0.6))
                        .offset(x: 12, y: 12)
                }
            }
            .frame(width: 52, height: 52)

            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: milestone.title)
                    .font(.system(size: 16, weight: isUnlocked ? .semibold : .regular))
                    .foregroundStyle(isUnlocked ? Color.primary : Color.secondary.opacity(0.5))

                let subtitle = "\(milestone.days) day streak"
                Text(verbatim: subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.secondary.opacity(isUnlocked ? 0.7 : 0.4))

                if isUnlocked {
                    if let date = unlockDate {
                        let dateStr = date.formatted(.dateTime.month(.wide).day().year())
                        Text(verbatim: "Unlocked \(dateStr)")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.secondary.opacity(0.5))
                    }
                } else {
                    let remaining = "\(daysToGo) day\(daysToGo == 1 ? "" : "s") to go"
                    Text(verbatim: remaining)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.secondary.opacity(0.4))
                }
            }

            Spacer()

            if isUnlocked {
                VStack(spacing: 2) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                    Text(verbatim: "Unlocked")
                        .font(.system(size: 10, weight: .medium))
                }
                .foregroundStyle(terracotta)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isUnlocked ? Color.white : Color.secondary.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    isUnlocked ? terracotta.opacity(0.25) : Color.secondary.opacity(0.12),
                    lineWidth: 1
                )
        )
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: DailyEntry.self, configurations: config)
    AchievementsView()
        .modelContainer(container)
}
