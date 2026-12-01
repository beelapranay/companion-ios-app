import SwiftUI

/// Stillroom's two pebbles, traced from the logo: the navy one is the companion, the periwinkle one is the person.
/// They're vector shapes, so they stay crisp at any size and can be tinted, and they line up exactly when drawn
/// together in `PebblePair`.
enum Pebble {
    case companion, person

    /// the logo's frame (width over height); points below are fractions of it
    static let frameAspect: CGFloat = 560.0 / 428.0

    var points: [CGPoint] {
        switch self {
        case .companion: PebblePoints.navy
        case .person: PebblePoints.periwinkle
        }
    }

    /// width over height of this pebble alone
    var aspect: CGFloat {
        let box = PebbleShape.bounds(of: points)
        return box.width / box.height * Self.frameAspect
    }

    var color: Color {
        switch self {
        case .companion: Color(.brand)
        case .person: Color(.periwinkle)
        }
    }
}

/// A smooth closed curve through traced points (Catmull-Rom, drawn as cubic Béziers). With `fitToPoints`, the
/// pebble alone fills the rect; without it, the points keep their place in the logo's frame.
struct PebbleShape: Shape {
    let points: [CGPoint]
    var fitToPoints = true

    func path(in rect: CGRect) -> Path {
        let box = fitToPoints ? Self.bounds(of: points) : CGRect(x: 0, y: 0, width: 1, height: 1)
        let mapped = points.map { p in
            CGPoint(x: rect.minX + (p.x - box.minX) / box.width * rect.width,
                    y: rect.minY + (p.y - box.minY) / box.height * rect.height)
        }
        var path = Path()
        let n = mapped.count
        guard n > 2 else { return path }
        path.move(to: mapped[0])
        for i in 0..<n {
            let p0 = mapped[(i - 1 + n) % n], p1 = mapped[i], p2 = mapped[(i + 1) % n], p3 = mapped[(i + 2) % n]
            let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
            let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
            path.addCurve(to: p2, control1: c1, control2: c2)
        }
        path.closeSubpath()
        return path
    }

    static func bounds(of points: [CGPoint]) -> CGRect {
        let xs = points.map(\.x), ys = points.map(\.y)
        let minX = xs.min() ?? 0, minY = ys.min() ?? 0
        return CGRect(x: minX, y: minY, width: max((xs.max() ?? 1) - minX, 0.001),
                      height: max((ys.max() ?? 1) - minY, 0.001))
    }
}

/// One pebble on its own, in its color: the companion's mark beside replies, the person's beside "You".
struct PebbleMark: View {
    let pebble: Pebble
    var color: Color?

    var body: some View {
        PebbleShape(points: pebble.points)
            .fill(color ?? pebble.color)
            .aspectRatio(pebble.aspect, contentMode: .fit)
            .accessibilityHidden(true)
    }
}

/// The Stillroom logo: both pebbles, side by side as in the mark.
struct PebblePair: View {
    var body: some View {
        ZStack {
            PebbleShape(points: Pebble.companion.points, fitToPoints: false)
                .fill(Pebble.companion.color)
            PebbleShape(points: Pebble.person.points, fitToPoints: false)
                .fill(Pebble.person.color)
        }
        .aspectRatio(Pebble.frameAspect, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// The wordmark: the pebble pair and "Stillroom" set in the serif.
struct Wordmark: View {
    @ScaledMetric(relativeTo: .title2) private var height = 26.0

    var body: some View {
        HStack(spacing: Theme.Spacing.small) {
            PebblePair()
                .frame(height: height)
            Text("Stillroom")
                .font(.system(.title2, design: .serif, weight: .medium))
                .tracking(-0.6)
                .foregroundStyle(Color(.ink))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Stillroom")
        .accessibilityAddTraits(.isHeader)
    }
}

private enum PebblePoints {
    fileprivate static let navy: [CGPoint] = [
        CGPoint(x: 0.4729, y: 0.5253), CGPoint(x: 0.4678, y: 0.5643), CGPoint(x: 0.4697, y: 0.6067), CGPoint(x: 0.4826, y: 0.6641), CGPoint(x: 0.5052, y: 0.7519), CGPoint(x: 0.5072, y: 0.8502), CGPoint(x: 0.4752, y: 0.9248), CGPoint(x: 0.4223, y: 0.9690), CGPoint(x: 0.3616, y: 0.9906), CGPoint(x: 0.2989, y: 0.9978), CGPoint(x: 0.2356, y: 0.9951), CGPoint(x: 0.1718, y: 0.9823), CGPoint(x: 0.1093, y: 0.9549), CGPoint(x: 0.0546, y: 0.9062), CGPoint(x: 0.0167, y: 0.8351), CGPoint(x: 0.0011, y: 0.7503), CGPoint(x: 0.0047, y: 0.6654), CGPoint(x: 0.0184, y: 0.5901), CGPoint(x: 0.0352, y: 0.5253), CGPoint(x: 0.0537, y: 0.4688), CGPoint(x: 0.0729, y: 0.4177), CGPoint(x: 0.0930, y: 0.3698), CGPoint(x: 0.1138, y: 0.3222), CGPoint(x: 0.1374, y: 0.2735), CGPoint(x: 0.1647, y: 0.2212), CGPoint(x: 0.1982, y: 0.1635), CGPoint(x: 0.2419, y: 0.1023), CGPoint(x: 0.2989, y: 0.0469), CGPoint(x: 0.3682, y: 0.0107), CGPoint(x: 0.4434, y: 0.0058), CGPoint(x: 0.5141, y: 0.0376), CGPoint(x: 0.5680, y: 0.1058), CGPoint(x: 0.5893, y: 0.2065), CGPoint(x: 0.5602, y: 0.3279), CGPoint(x: 0.5103, y: 0.4247), CGPoint(x: 0.4847, y: 0.4825)
    ]
    fileprivate static let periwinkle: [CGPoint] = [
        CGPoint(x: 0.9862, y: 0.6541), CGPoint(x: 0.9963, y: 0.7169), CGPoint(x: 0.9966, y: 0.7839), CGPoint(x: 0.9838, y: 0.8504), CGPoint(x: 0.9543, y: 0.9069), CGPoint(x: 0.9117, y: 0.9469), CGPoint(x: 0.8639, y: 0.9713), CGPoint(x: 0.8160, y: 0.9848), CGPoint(x: 0.7694, y: 0.9913), CGPoint(x: 0.7240, y: 0.9944), CGPoint(x: 0.6781, y: 0.9945), CGPoint(x: 0.6309, y: 0.9884), CGPoint(x: 0.5838, y: 0.9716), CGPoint(x: 0.5429, y: 0.9364), CGPoint(x: 0.5085, y: 0.8906), CGPoint(x: 0.5114, y: 0.8146), CGPoint(x: 0.5062, y: 0.7578), CGPoint(x: 0.4930, y: 0.7074), CGPoint(x: 0.4777, y: 0.6541), CGPoint(x: 0.4687, y: 0.5952), CGPoint(x: 0.4718, y: 0.5340), CGPoint(x: 0.4868, y: 0.4749), CGPoint(x: 0.5098, y: 0.4189), CGPoint(x: 0.5389, y: 0.3655), CGPoint(x: 0.5751, y: 0.3168), CGPoint(x: 0.6208, y: 0.2832), CGPoint(x: 0.6722, y: 0.2703), CGPoint(x: 0.7240, y: 0.2776), CGPoint(x: 0.7714, y: 0.3020), CGPoint(x: 0.8126, y: 0.3354), CGPoint(x: 0.8476, y: 0.3738), CGPoint(x: 0.8779, y: 0.4140), CGPoint(x: 0.9047, y: 0.4556), CGPoint(x: 0.9288, y: 0.4994), CGPoint(x: 0.9505, y: 0.5462), CGPoint(x: 0.9697, y: 0.5974)
    ]
}

#Preview {
    VStack(spacing: 24) {
        Wordmark()
        PebblePair().frame(height: 120)
        HStack(spacing: 24) {
            PebbleMark(pebble: .companion).frame(height: 40)
            PebbleMark(pebble: .person).frame(height: 40)
        }
    }
    .padding()
}
