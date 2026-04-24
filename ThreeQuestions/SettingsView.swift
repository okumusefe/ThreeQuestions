//
//  SettingsView.swift
//  ThreeQuestions
//
//  Created by Efe Okumuş on 11.04.2026.
//

import SwiftUI
import UserNotifications
import MessageUI

struct SettingsView: View {

    @StateObject private var notificationManager = NotificationManager.shared
    @State private var permissionDenied = false
    @State private var reminderEnabled: Bool = UserDefaults.standard.bool(forKey: "reminderEnabled")
    @State private var showShareSheet = false
    @State private var showMailComposer = false
    @State private var mailError = false

    private let terracotta = Color(red: 0.757, green: 0.478, blue: 0.353)
    private let appStoreURL = "https://apps.apple.com/app/id#"
    private let privacyURL  = "https://www.efeokumus.com/threequestions-privacy"
    private let supportEmail = "is.efeokumus@gmail.com"

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            Form {
                // MARK: Notifications
                Section {
                    settingsRow(icon: "bell.fill") {
                        Toggle("Daily Reminder", isOn: $reminderEnabled)
                            .tint(terracotta)
                            .onChange(of: reminderEnabled) { _, enabled in
                                handleReminderToggle(enabled)
                            }
                    }
                    if reminderEnabled {
                        settingsRow(icon: "clock.fill") {
                            DatePicker(
                                "Reminder Time",
                                selection: $notificationManager.reminderDate,
                                displayedComponents: .hourAndMinute
                            )
                            .tint(terracotta)
                        }
                    }
                } header: {
                    Text("Notifications")
                } footer: {
                    if permissionDenied {
                        Text("Notifications are disabled. Enable them in Settings > Three Questions.")
                            .foregroundStyle(.red)
                    }
                }

                // MARK: About
                Section("About") {
                    settingsRow(icon: "info.circle.fill") {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text(verbatim: appVersion)
                                .foregroundStyle(Color.secondary)
                        }
                    }

                    Button {
                        if let url = URL(string: appStoreURL) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        settingsRow(icon: "star.fill") {
                            HStack {
                                Text("Rate Three Questions")
                                    .foregroundStyle(Color.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Color.secondary.opacity(0.5))
                            }
                        }
                    }

                    Button { showShareSheet = true } label: {
                        settingsRow(icon: "square.and.arrow.up.fill") {
                            HStack {
                                Text("Share App")
                                    .foregroundStyle(Color.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Color.secondary.opacity(0.5))
                            }
                        }
                    }
                }

                // MARK: Support
                Section("Support") {
                    Button {
                        if let url = URL(string: privacyURL) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        settingsRow(icon: "lock.shield.fill") {
                            HStack {
                                Text("Privacy Policy")
                                    .foregroundStyle(Color.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Color.secondary.opacity(0.5))
                            }
                        }
                    }

                    Button {
                        if MFMailComposeViewController.canSendMail() {
                            showMailComposer = true
                        } else {
                            let subject = "Three Questions App Support"
                            let urlStr = "mailto:\(supportEmail)?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
                            if let url = URL(string: urlStr) {
                                UIApplication.shared.open(url)
                            }
                        }
                    } label: {
                        settingsRow(icon: "envelope.fill") {
                            HStack {
                                Text("Contact Us")
                                    .foregroundStyle(Color.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Color.secondary.opacity(0.5))
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("Cream").ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear(perform: checkPermission)
        .sheet(isPresented: $showShareSheet) {
            let message = "I've been using Three Questions for daily reflection. Check it out: \(appStoreURL)"
            ShareSheet(items: [message])
        }
        .sheet(isPresented: $showMailComposer) {
            MailComposer(
                recipient: supportEmail,
                subject: "Three Questions App Support"
            )
        }
    }

    // MARK: – Row helper

    private func settingsRow<Content: View>(icon: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(terracotta)
                .frame(width: 20)
            content()
        }
    }

    // MARK: – Logic

    private func handleReminderToggle(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: "reminderEnabled")
        if enabled {
            NotificationManager.shared.requestPermission { granted in
                if granted {
                    NotificationManager.shared.scheduleNotification(at: notificationManager.reminderDate)
                    permissionDenied = false
                } else {
                    permissionDenied = true
                    reminderEnabled = false
                    UserDefaults.standard.set(false, forKey: "reminderEnabled")
                }
            }
        } else {
            NotificationManager.shared.cancelNotification()
        }
    }

    private func checkPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                if settings.authorizationStatus == .denied {
                    permissionDenied = true
                    if reminderEnabled {
                        reminderEnabled = false
                        UserDefaults.standard.set(false, forKey: "reminderEnabled")
                    }
                }
            }
        }
    }
}

// MARK: – Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: – Mail Composer

struct MailComposer: UIViewControllerRepresentable {
    let recipient: String
    let subject: String

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.setToRecipients([recipient])
        vc.setSubject(subject)
        vc.mailComposeDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        func mailComposeController(_ controller: MFMailComposeViewController,
                                   didFinishWith result: MFMailComposeResult,
                                   error: Error?) {
            controller.dismiss(animated: true)
        }
    }
}

#Preview {
    SettingsView()
}
