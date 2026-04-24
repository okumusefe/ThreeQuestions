//
//  NotificationManager.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 11.04.2026.
//

import Foundation
import Combine
import UserNotifications

@MainActor
final class NotificationManager: ObservableObject {

    static let shared = NotificationManager()
    private let reminderKey = "reminderTime"
    private let notificationID = "dailyReminder"

    @Published var reminderDate: Date {
        didSet {
            saveReminderTime(reminderDate)
            if UserDefaults.standard.bool(forKey: "reminderEnabled") {
                scheduleNotification(at: reminderDate)
            }
        }
    }

    private init() {
        if let saved = UserDefaults.standard.object(forKey: "reminderTime") as? Date {
            reminderDate = saved
        } else {
            var components = DateComponents()
            components.hour = 21
            components.minute = 0
            reminderDate = Calendar.current.date(from: components) ?? Date()
        }
    }

    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    func scheduleNotification(at date: Date) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [notificationID])

        let content = UNMutableNotificationContent()
        content.title = "Time to reflect"
        content.body = "Answer your three questions for today."
        content.sound = .default

        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)

        center.add(request)
    }

    func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }

    private func saveReminderTime(_ date: Date) {
        UserDefaults.standard.set(date, forKey: reminderKey)
    }
}
