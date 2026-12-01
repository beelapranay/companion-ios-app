import SwiftUI

/// The app's backdrop: plain paper, so solid cards and the glass chrome sit on something calm.
struct AppBackground: View {
    var body: some View {
        Color(.canvas)
            .ignoresSafeArea()
    }
}

/// Still water: soft ripple rings and a few sparkles, drawn behind the pebbles on the Home hero and the splash.
struct StillWater: View {
    var rings = 4

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width * 0.55, y: size.height * 0.76)
            for ring in 0..<rings {
                let step = CGFloat(ring)
                let rect = CGRect(x: center.x - size.width * (0.29 + step * 0.12),
                                  y: center.y - size.height * (0.07 + step * 0.05),
                                  width: size.width * (0.58 + step * 0.24),
                                  height: size.height * (0.14 + step * 0.1))
                context.stroke(Path(ellipseIn: rect), with: .color(Color(.periwinkle).opacity(0.55 - step * 0.09)),
                               lineWidth: 1.2)
            }
            for (x, y, r) in [(0.18, 0.18, 2.6), (0.86, 0.12, 2.2), (0.9, 0.3, 1.6), (0.08, 0.36, 1.8)] {
                let dot = CGRect(x: size.width * x - r, y: size.height * y - r, width: r * 2, height: r * 2)
                context.fill(Path(ellipseIn: dot), with: .color(.white.opacity(0.9)))
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    ZStack {
        AppBackground()
        StillWater()
            .frame(width: 220, height: 180)
            .background(Color(.canvasTint))
    }
}
