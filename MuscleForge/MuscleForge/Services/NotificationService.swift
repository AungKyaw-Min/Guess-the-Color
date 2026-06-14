import Foundation
import UserNotifications

/// Thin wrapper over `UNUserNotificationCenter` for streak and daily-challenge reminders.
enum NotificationService {

    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    /// Schedule a daily reminder at the given hour to protect the user's streak.
    static func scheduleDailyStreakReminder(hour: Int = 19, minute: Int = 0) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["daily_streak_reminder"])

        let content = UNMutableNotificationContent()
        content.title = "Keep your streak alive 🔥"
        content.body = "A quick session today keeps your streak — and your gains — going."
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_streak_reminder", content: content, trigger: trigger)
        center.add(request)
    }
}
