import SwiftUI

/// "Today", "Yesterday", or a short date ("Nov 18", with the year when it isn't this year).
func journalDay(_ date: Date) -> String {
    let calendar = Calendar.current
    if calendar.isDateInToday(date) { return String(localized: "Today") }
    if calendar.isDateInYesterday(date) { return String(localized: "Yesterday") }
    return calendar.isDate(date, equalTo: .now, toGranularity: .year)
        ? date.formatted(.dateTime.month(.abbreviated).day())
        : date.formatted(.dateTime.month(.abbreviated).day().year())
}

/// An entry's mark: its mood face for a check-in, a pen in a soft pebble-cornered tile for a reflection.
struct EntryMark: View {
    let entry: JournalEntry
    @ScaledMetric private var size = 44.0

    var body: some View {
        Group {
            if entry.kind == .checkIn, let mood = entry.mood {
                MoodFace(mood: mood)
                    .padding(size * 0.1)
            } else {
                Image(systemName: "pencil.line")
                    .font(.system(size: size * 0.42, weight: .medium))
                    .foregroundStyle(.tint)
            }
        }
        .frame(width: size, height: size)
        .background(Color(.soft), in: UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 10,
                                                              bottomTrailingRadius: 14, topTrailingRadius: 20))
        .accessibilityHidden(true)
    }
}

/// One entry in the journal's timeline: its mark, kind and time, title and the start of its text.
struct EntryRow: View {
    let entry: JournalEntry

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.medium) {
            EntryMark(entry: entry)
            VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                Text("\(entry.kind == .checkIn ? String(localized: "Check-in") : String(localized: "Reflection")) · \(entry.date.formatted(date: .omitted, time: .shortened))")
                    .font(.footnote)
                    .foregroundStyle(Color(.muted))
                Text(entry.displayTitle)
                    .font(.serif(.title3))
                    .foregroundStyle(Color(.ink))
                if !entry.body.isEmpty {
                    Text(entry.body)
                        .font(.subheadline)
                        .foregroundStyle(Color(.muted))
                        .lineLimit(2)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card(padding: Theme.Spacing.medium + 2)
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
    }
}

#Preview {
    VStack {
        ForEach(JournalSamples.entries()) { entry in
            EntryRow(entry: entry)
        }
    }
    .padding()
    .background(AppBackground())
}
