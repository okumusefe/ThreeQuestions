//
//  DailyEntry.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 11.04.2026.
//

import Foundation
import SwiftData

@Model
final class DailyEntry {
    var id: UUID
    var date: Date
    var answer1: String
    var answer2: String
    var answer3: String

    init(date: Date, answer1: String = "", answer2: String = "", answer3: String = "") {
        self.id = UUID()
        self.date = date
        self.answer1 = answer1
        self.answer2 = answer2
        self.answer3 = answer3
    }
}
