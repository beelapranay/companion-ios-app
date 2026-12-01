import SwiftUI

/// The pebble pair as a hero mark for onboarding, loading and empty screens, with an optional small symbol badge
/// (an onboarding page's topic). While `isBreathing`, the pebbles drift together and apart like a slow breath;
/// under Reduce Motion they stay still.
struct BrandMark: View {
    var systemImage: String?
    var isBreathing = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric private var width = 112.0
    @State private var inhale = false

    var body: some View {
        PebblePair()
            .frame(width: width)
            .scaleEffect(inhale ? 1.05 : 1, anchor: .bottom)
            .overlay(alignment: .bottomTrailing) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: width * 0.16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: width * 0.32, height: width * 0.32)
                        .background(Color(.brand), in: .circle)
                        .overlay { Circle().strokeBorder(Color(.canvas), lineWidth: 3) }
                        .offset(x: width * 0.08, y: width * 0.06)
                }
            }
            .accessibilityHidden(true)
            .onAppear(perform: startBreathing)
    }

    private func startBreathing() {
        guard isBreathing, !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
            inhale = true
        }
    }
}

#Preview {
    HStack(spacing: 32) {
        BrandMark(isBreathing: true)
        BrandMark(systemImage: "hand.raised.fill")
    }
    .padding()
    .background(AppBackground())
}
