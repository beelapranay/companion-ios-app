import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// The journal as a JSON file, for Account's "Export my entries". Built only when the person taps export and shares
/// through the system share sheet, so nothing leaves the phone unless they pick a destination. Memory notes and
/// chats are not included.
struct JournalExport: Transferable {
    let entries: [JournalEntry]
    let date: Date

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .json) { export in
            try export.writeFile()
        }
    }

    private struct Row: Encodable {
        let type: String
        let mood: String?
        let title: String?
        let text: String
        let date: Date
    }

    var fileName: String {
        "stillroom-entries-\(date.formatted(.iso8601.year().month().day())).json"
    }

    func data() throws -> Data {
        let rows = entries.map { entry in
            Row(type: entry.kind == .checkIn ? "check-in" : "reflection",
                mood: entry.mood.map { String(localized: $0.name) },
                title: entry.kind == .reflection && !entry.title.isEmpty ? entry.title : nil,
                text: entry.body,
                date: entry.date)
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(["entries": rows])
    }

    /// Writes to a fresh folder in the temporary directory with complete file protection; older exports are deleted
    /// first so at most one copy sits on disk.
    func writeFile() throws -> SentTransferredFile {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("journal-export", isDirectory: true)
        try? FileManager.default.removeItem(at: root)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let url = root.appendingPathComponent(fileName)
        try data().write(to: url, options: [.atomic, .completeFileProtection])
        return SentTransferredFile(url)
    }
}
