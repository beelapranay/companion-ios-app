import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// The conversation as a Markdown file, for the chat's export button. Built only when the user taps export and
/// shares through the system share sheet, so nothing leaves the phone unless they pick a destination. Memory facts
/// are not included.
struct ChatTranscript: Transferable {
    let messages: [ChatMessage]
    let date: Date

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: UTType(filenameExtension: "md") ?? .plainText) { transcript in
            try transcript.writeFile()
        }
    }

    var fileName: String {
        "stillroom-chat-\(date.formatted(.iso8601.year().month().day())).md"
    }

    var markdown: String {
        var lines = ["# Stillroom chat, \(date.formatted(date: .long, time: .shortened))", ""]
        for m in messages where !(m.isStreaming && m.text.isEmpty) {
            let time = m.date.formatted(date: .omitted, time: .shortened)
            switch m.role {
            case .user:
                lines.append("**you** (\(time)): \(m.text)")
            case .assistant:
                lines.append("**Stillroom** (\(time)): \(m.text)")
                switch m.checkIn {
                case .none: break
                case .asking: lines.append("_check-in asked, not answered_")
                case .okay: lines.append("_check-in answered: okay_")
                }
            case .crisisCard:
                lines.append("_crisis screen shown (\(time))_")
            }
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }

    /// Writes to a fresh folder in the app's temporary directory with complete file protection; older exports are
    /// deleted first so at most one copy sits on disk.
    func writeFile() throws -> SentTransferredFile {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("chat-export", isDirectory: true)
        try? FileManager.default.removeItem(at: root)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let url = root.appendingPathComponent(fileName)
        try Data(markdown.utf8).write(to: url, options: [.atomic, .completeFileProtection])
        return SentTransferredFile(url)
    }
}
