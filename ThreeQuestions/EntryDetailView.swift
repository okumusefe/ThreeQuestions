//
//  EntryDetailView.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 11.04.2026.
//

import SwiftUI
import SwiftData

struct EntryDetailView: View {

    let entry: DailyEntry

    private let questions = [
        "What did I learn today?",
        "What went well today?",
        "What would I do differently?"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                headerSection
                answersSection
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
        .background(Color("Cream").ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: – Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.date, format: .dateTime.weekday(.wide))
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color("Terracotta"))
                .textCase(.uppercase)
                .kerning(1)
            Text(entry.date, format: .dateTime.month(.wide).day().year())
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(Color.primary)
        }
    }

    // MARK: – Answers

    private var answersSection: some View {
        VStack(spacing: 28) {
            answerBlock(question: questions[0], answer: entry.answer1)
            answerBlock(question: questions[1], answer: entry.answer2)
            answerBlock(question: questions[2], answer: entry.answer3)
        }
    }

    private func answerBlock(question: String, answer: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.primary)

            Text(answer.isEmpty ? "—" : answer)
                .font(.system(size: 15))
                .foregroundStyle(answer.isEmpty ? Color.secondary : Color.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Color("Cream"))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                )
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: DailyEntry.self, configurations: config)
    NavigationStack {
        EntryDetailView(entry: DailyEntry(
            date: Date(),
            answer1: "I learned SwiftData is powerful.",
            answer2: "My morning routine went smoothly.",
            answer3: "I would sleep earlier."
        ))
    }
    .modelContainer(container)
}
