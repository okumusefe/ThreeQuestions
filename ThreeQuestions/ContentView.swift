//
//  ContentView.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 11.04.2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {

    @State private var selectedTab: Tab = .today

    enum Tab {
        case today, history, achievements, settings
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem {
                    Label("Today", systemImage: "sun.horizon")
                }
                .tag(Tab.today)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "calendar")
                }
                .tag(Tab.history)

            AchievementsView()
                .tabItem {
                    Label("Achievements", systemImage: "trophy.fill")
                }
                .tag(Tab.achievements)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "bell")
                }
                .tag(Tab.settings)
        }
        .tint(Color("Terracotta"))
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: DailyEntry.self, configurations: config)
    ContentView()
        .modelContainer(container)
}
