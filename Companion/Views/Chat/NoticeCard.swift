import SwiftUI

/// One section of the first-launch notice as a card, for `AboutView`.
struct NoticeCard: View {
    let page: OnboardingPage

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
            Label {
                Text(page.title)
                    .font(.serif(.title3))
            } icon: {
                Image(systemName: page.systemImage)
                    .foregroundStyle(.tint)
            }
            .font(.headline)
            .accessibilityAddTraits(.isHeader)

            if let important = page.important {
                Text(important)
                    .bold()
            }
            ForEach(page.paragraphs.indices, id: \.self) { index in
                Text(page.paragraphs[index])
                    .foregroundStyle(Color(.muted))
            }
        }
        .card()
    }
}

#Preview {
    NoticeCard(page: OnboardingPage.all[2])
        .padding()
        .background(Color(.canvas))
}
