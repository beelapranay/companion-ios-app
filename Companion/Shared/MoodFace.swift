import SwiftUI

/// A mood's soft face from the Stillroom mockup: a colored blob with a simple drawn expression, on a 48-point grid.
struct MoodFace: View {
    let mood: Mood

    var body: some View {
        let style = Self.styles[mood.rawValue]
        ZStack {
            SVGPathShape(data: style.shape)
                .fill(style.fill)
            SVGPathShape(data: style.expression)
                .stroke(style.stroke, style: StrokeStyle(lineWidth: 2.25 / 48 * 40, lineCap: .round, lineJoin: .round))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private struct Style {
        let fill: Color
        let stroke: Color
        let shape: String
        let expression: String
    }

    private static let styles: [Style] = [
        Style(fill: Color(red: 0.784, green: 0.718, blue: 0.843), stroke: Color(red: 0.286, green: 0.224, blue: 0.306),
              shape: "M9 22Q4 15 13 10Q15 3 23 7Q33 3 36 11Q45 12 42 21Q47 29 39 34Q37 44 27 40Q18 46 13 38Q3 38 7 29Z",
              expression: "M15 22l5 1m9 0 5-1M20 32q4-5 8 0"),
        Style(fill: Color(red: 0.898, green: 0.702, blue: 0.643), stroke: Color(red: 0.349, green: 0.227, blue: 0.204),
              shape: "M8 27q0-8 8-16 9-11 17 0 11 13 8 21-4 11-18 9Q7 42 8 27Z",
              expression: "M15 23q2 2 5 0m8 0q3 2 5 0M21 32q3-3 6 0"),
        Style(fill: Color(red: 0.918, green: 0.796, blue: 0.506), stroke: Color(red: 0.349, green: 0.271, blue: 0.165),
              shape: "M7 16q1-9 11-9h12q11 0 12 10v14q-1 10-12 10H18Q6 41 7 30Z",
              expression: "M17 21v2m14-2v2m-10 8h6"),
        Style(fill: Color(red: 0.675, green: 0.780, blue: 0.631), stroke: Color(red: 0.204, green: 0.298, blue: 0.216),
              shape: "M7 24C7 10 15 6 24 6s18 7 18 18-8 18-18 18S7 36 7 24Z",
              expression: "M15 22q2-4 5 0m8 0q3-4 5 0m-14 7q5 6 11-1"),
        Style(fill: Color(red: 0.906, green: 0.710, blue: 0.310), stroke: Color(red: 0.349, green: 0.282, blue: 0.153),
              shape: "M24 8c3-7 12-5 12 2 7-2 12 6 6 11 7 4 4 12-3 13 1 8-7 12-13 6-5 6-14 4-14-4-8 1-12-7-6-13-6-6-2-13 6-13 0-8 9-10 12-2Z",
              expression: "M15 21q2-4 5 0m8 0q2-4 5 0m-14 7q5 8 12 0"),
    ]
}

/// A shape from SVG path data on a 48-point grid, scaled to fit its rect. Supports the commands the mood faces use:
/// M L H V Q C S Z, absolute and relative, with implicit repeats.
struct SVGPathShape: Shape {
    let data: String
    var grid: CGFloat = 48

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / grid
        let transform = CGAffineTransform(translationX: rect.minX, y: rect.minY).scaledBy(x: scale, y: scale)
        return Self.parse(data).applying(transform)
    }

    static func parse(_ data: String) -> Path {
        var path = Path()
        var tokens = tokenize(data)[...]
        var command: Character = "M"
        var current = CGPoint.zero, start = CGPoint.zero, lastControl: CGPoint?

        func number() -> CGFloat {
            if let first = tokens.first, case .number(let n) = first {
                tokens.removeFirst()
                return n
            }
            return 0
        }
        func point(relative: Bool) -> CGPoint {
            let x = number(), y = number()
            return relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
        }

        while let token = tokens.first {
            if case .command(let c) = token {
                command = c
                tokens.removeFirst()
                if c == "Z" || c == "z" {
                    path.closeSubpath()
                    current = start
                    lastControl = nil
                    continue
                }
            }
            guard let next = tokens.first, case .number = next else { continue }
            let relative = command.isLowercase
            switch command.uppercased() {
            case "M":
                current = point(relative: relative)
                start = current
                path.move(to: current)
                command = relative ? "l" : "L"  // later pairs are line-tos
                lastControl = nil
            case "L":
                current = point(relative: relative)
                path.addLine(to: current)
                lastControl = nil
            case "H":
                let x = number()
                current.x = relative ? current.x + x : x
                path.addLine(to: current)
                lastControl = nil
            case "V":
                let y = number()
                current.y = relative ? current.y + y : y
                path.addLine(to: current)
                lastControl = nil
            case "Q":
                let control = point(relative: relative), end = point(relative: relative)
                path.addQuadCurve(to: end, control: control)
                current = end
                lastControl = nil
            case "C":
                let c1 = point(relative: relative), c2 = point(relative: relative), end = point(relative: relative)
                path.addCurve(to: end, control1: c1, control2: c2)
                current = end
                lastControl = c2
            case "S":
                let c1 = lastControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                let c2 = point(relative: relative), end = point(relative: relative)
                path.addCurve(to: end, control1: c1, control2: c2)
                current = end
                lastControl = c2
            default:
                tokens.removeFirst()  // unsupported command: skip its numbers
            }
        }
        return path
    }

    private enum Token {
        case command(Character)
        case number(CGFloat)
    }

    private static func tokenize(_ data: String) -> [Token] {
        var tokens: [Token] = []
        var buffer = ""
        func flush() {
            if let value = Double(buffer) { tokens.append(.number(CGFloat(value))) }
            buffer = ""
        }
        for char in data {
            if char.isLetter {
                flush()
                tokens.append(.command(char))
            } else if char == "-" {
                flush()
                buffer = "-"
            } else if char == "." && buffer.contains(".") {
                flush()
                buffer = "."
            } else if char.isNumber || char == "." {
                buffer.append(char)
            } else {
                flush()
            }
        }
        flush()
        return tokens
    }
}

#Preview {
    HStack {
        ForEach(Mood.allCases) { mood in
            MoodFace(mood: mood).frame(width: 44)
        }
    }
    .padding()
}
