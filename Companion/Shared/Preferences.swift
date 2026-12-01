import SwiftUI
import UserNotifications

/// The `@AppStorage` keys for the person's preferences. All of them stay on this phone.
enum StorageKey {
    static let displayName = "displayName"
    static let appearance = "appearance"
    static let reminders = "checkInReminders"
    /// minutes after midnight
    static let reminderMinutes = "checkInReminderMinutes"
}

/// Light, dark, or follow the system.
enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// The optional daily check-in reminder: one quiet local notification at the chosen time. No badge, no streaks, no
/// sound beyond the default, and it only exists while the person keeps the switch on.
enum CheckInReminder {
    private static let id = "daily-check-in"

    /// Asks for permission if needed, then schedules the daily reminder. Returns false when notifications aren't
    /// allowed, so the switch can turn itself back off.
    static func enable(atMinutes minutes: Int) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }

        let content = UNMutableNotificationContent()
        content.title = String(localized: "Stillroom")
        content.body = String(localized: "A moment to check in, if you'd like.")
        var time = DateComponents()
        time.hour = minutes / 60
        time.minute = minutes % 60
        let request = UNNotificationRequest(identifier: id, content: content,
                                            trigger: UNCalendarNotificationTrigger(dateMatching: time, repeats: true))
        center.removePendingNotificationRequests(withIdentifiers: [id])
        return (try? await center.add(request)) != nil
    }

    static func disable() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
}

extension Date {
    /// This date's time of day, in minutes after midnight.
    var minutesAfterMidnight: Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: self)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// Today at the given minutes after midnight.
    static func today(atMinutes minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }
}
