import SwiftUI

/// Five mood tiles in a row, each a soft face over its name. Used on Home (a tap starts a check-in) and in the
/// check-in editor (a tap selects). At accessibility text sizes the names drop and the faces grow, so the row
/// still fits.
struct MoodPicker: View {
    var selection: Mood?
    let pick: (Mood) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var faceSize = 36.0

    var body: some View {
        HStack(spacing: Theme.Spacing.tight) {
            ForEach(Mood.allCases) { mood in
                Button {
                    pick(mood)
                } label: {
                    VStack(spacing: Theme.Spacing.tight) {
                        MoodFace(mood: mood)
                            .frame(width: min(faceSize, 52), height: min(faceSize, 52))
                            .scaleEffect(selection == mood ? 1.08 : 1)
                        if !dynamicTypeSize.isAccessibilitySize {
                            Text(mood.name)
                                .font(.footnote.weight(selection == mood ? .semibold : .regular))
                                .foregroundStyle(Color(.ink))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.small + 2)
                    .frame(maxWidth: .infinity, minHeight: Theme.largeTapTarget)
                    .background(selection == mood ? Color(.soft) : Color(.canvas),
                                in: .rect(cornerRadius: Theme.Radius.tile))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.tile)
                            .strokeBorder(selection == mood ? Color.accentColor.opacity(0.5) : .clear, lineWidth: 1.5)
                    }
                    .contentShape(.rect(cornerRadius: Theme.Radius.tile))
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(Text(mood.name))
                .accessibilityAddTraits(selection == mood ? .isSelected : [])
            }
        }
        .animation(Theme.snappy, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Choose a mood")
    }
}

#Preview {
    @Previewable @State var mood: Mood? = .okay
    MoodPicker(selection: mood) { mood = $0 }
        .padding()
        .background(Color(.surface))
}
