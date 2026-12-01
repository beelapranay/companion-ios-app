import SwiftUI

/// The animated half of launch. Its first frame matches the static launch screen exactly (paper LaunchBackground,
/// the LaunchLogo pebbles centered at their natural size). Then ripples spread out under the pebbles like still
/// water and the wordmark rises, before the whole thing fades away. It plays once per cold launch alongside
/// startup work, so it never delays the app. Under Reduce Motion it simply fades.
struct SplashView: View {
    let finish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var settled = false
    @State private var leaving = false

    var body: some View {
        ZStack {
            Color(.launchBackground)

            Image(.launchLogo)
                .background {
                    Ripples(spread: settled)
                        .frame(width: 320, height: 120)
                        .offset(y: 46)
                        .opacity(settled && !reduceMotion ? 1 : 0)
                }
                .scaleEffect(settled && !reduceMotion ? 0.92 : 1)
                .overlay(alignment: .top) {
                    VStack(spacing: Theme.Spacing.tight) {
                        Text("Stillroom")
                            .font(.serif(.largeTitle))
                            .tracking(-1)
                            .foregroundStyle(Color(.ink))
                        Text("A place to check in")
                            .font(.headline)
                            .foregroundStyle(Color(.muted))
                    }
                    .fixedSize()
                    .offset(y: 132 + (settled || reduceMotion ? 0 : 14))
                    .opacity(settled ? 1 : 0)
                }
        }
        .ignoresSafeArea()
        .opacity(leaving ? 0 : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Stillroom")
        .task { await play() }
    }

    private func play() async {
        withAnimation(reduceMotion ? Theme.motion : .spring(duration: 0.9, bounce: 0.15)) {
            settled = true
        }
        try? await Task.sleep(for: .milliseconds(reduceMotion ? 350 : 950))
        withAnimation(.smooth(duration: 0.45)) {
            leaving = true
        } completion: {
            finish()
        }
    }
}

/// Three thin rings that spread from the pebbles as they settle.
private struct Ripples: View {
    let spread: Bool

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { ring in
                Ellipse()
                    .stroke(Color(.periwinkle).opacity(opacity(of: ring)), lineWidth: 1.2)
                    .scaleEffect(scale(of: ring))
            }
        }
        .accessibilityHidden(true)
    }

    private func opacity(of ring: Int) -> Double {
        0.6 - Double(ring) * 0.15
    }

    private func scale(of ring: Int) -> CGFloat {
        spread ? 0.55 + CGFloat(ring) * 0.22 : 0.3
    }
}

#Preview {
    SplashView {}
}
