import Foundation
import Observation
import SwiftUI

/// How the person said they feel in a check-in. Five soft faces, never a score.
enum Mood: Int, Codable, CaseIterable, Identifiable, Sendable {
    case rough, low, okay, good, great

    var id: Int { rawValue }

    var name: LocalizedStringResource {
        switch self {
        case .rough: "Rough"
        case .low: "Low"
        case .okay: "Okay"
        case .good: "Good"
        case .great: "Great"
        }
    }
}

/// One journal entry: a mood check-in (a mood and an optional note) or a written reflection.
struct JournalEntry: Codable, Identifiable, Hashable, Sendable {
    enum Kind: String, Codable, Sendable { case checkIn, reflection }

    var id = UUID()
    var kind: Kind
    var mood: Mood?
    var title = ""
    var body = ""
    var date = Date.now

    /// "Okay check-in", the reflection's title, or "Untitled reflection".
    var displayTitle: String {
        switch kind {
        case .checkIn: String(localized: "\(mood.map { String(localized: $0.name) } ?? "") check-in")
        case .reflection: title.isEmpty ? String(localized: "Untitled reflection") : title
        }
    }
}

/// The journal: check-ins and reflections, newest first, saved as JSON in Application Support with complete file
/// protection (unreadable while the phone is locked). Nothing here is sent anywhere; the chat model never reads it.
@MainActor @Observable
final class JournalStore {
    private(set) var entries: [JournalEntry] = []
    private let url: URL?

    /// `url: nil` keeps everything in memory (previews and the demo).
    init(url: URL?, entries: [JournalEntry] = []) {
        self.url = url
        if let url, let data = try? Data(contentsOf: url),
           let saved = try? JSONDecoder().decode([JournalEntry].self, from: data) {
            self.entries = saved.sorted { $0.date > $1.date }
        } else {
            self.entries = entries.sorted { $0.date > $1.date }
        }
    }

    static var defaultURL: URL {
        let folder = URL.applicationSupportDirectory.appending(path: "Journal", directoryHint: .isDirectory)
        return folder.appending(path: "journal.json")
    }

    /// An in-memory journal with a few sample entries, for previews and the demo.
    static func preview(empty: Bool = false) -> JournalStore {
        JournalStore(url: nil, entries: empty ? [] : JournalSamples.entries())
    }

    // MARK: reading

    func entry(_ id: UUID) -> JournalEntry? {
        entries.first { $0.id == id }
    }

    /// Today's check-in, if there is one (the latest, should there be several).
    var todayCheckIn: JournalEntry? {
        entries.first { $0.kind == .checkIn && Calendar.current.isDateInToday($0.date) }
    }

    // MARK: writing

    /// Saves a check-in: updates `id` if given, otherwise today's check-in, otherwise adds a new one.
    func saveCheckIn(id: UUID? = nil, mood: Mood, note: String) {
        let note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let target = id ?? todayCheckIn?.id
        if let target, let i = entries.firstIndex(where: { $0.id == target }) {
            entries[i].mood = mood
            entries[i].body = note
        } else {
            entries.insert(JournalEntry(kind: .checkIn, mood: mood, body: note), at: 0)
        }
        save()
    }

    /// Saves a reflection: updates `id` if given, otherwise adds a new one.
    func saveReflection(id: UUID? = nil, title: String, body: String) {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let body = body.trimmingCharacters(in: .whitespacesAndNewlines)
        if let id, let i = entries.firstIndex(where: { $0.id == id }) {
            entries[i].title = title
            entries[i].body = body
        } else {
            entries.insert(JournalEntry(kind: .reflection, title: title, body: body), at: 0)
        }
        save()
    }

    func delete(_ id: UUID) {
        entries.removeAll { $0.id == id }
        save()
    }

    /// Deletes every entry, and the file.
    func wipe() {
        entries = []
        if let url { try? FileManager.default.removeItem(at: url) }
    }

    private func save() {
        guard let url else { return }
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(entries)
            try data.write(to: url, options: [.atomic, .completeFileProtection])
        } catch {
            assertionFailure("journal save failed: \(error)")
        }
    }
}

/// A few gentle sample entries, dated relative to today.
enum JournalSamples {
    static func entries(now: Date = .now) -> [JournalEntry] {
        func at(_ daysAgo: Int, _ hour: Int) -> Date {
            let day = Calendar.current.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            return Calendar.current.date(bySettingHour: hour, minute: 15, second: 0, of: day) ?? day
        }
        return [
            JournalEntry(kind: .reflection, title: "The long way home",
                         body: "I took the long way home after work. For a few minutes, all I had to do was notice the trees and put one foot in front of the other.",
                         date: at(1, 17)),
            JournalEntry(kind: .checkIn, mood: .okay,
                         body: "A busy morning. Sitting by the window helped me slow down a little.",
                         date: at(2, 11)),
            JournalEntry(kind: .reflection, title: "A familiar voice",
                         body: "My sister called while I was making dinner. We mostly talked about soup. I liked how ordinary it felt.",
                         date: at(3, 18)),
            JournalEntry(kind: .checkIn, mood: .low, body: "", date: at(4, 9)),
        ]
    }
}
