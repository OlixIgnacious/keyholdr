import SwiftUI

/// Fairy lights or bunting drooping across the top edge of the popover.
struct Garland: View {
    let style: HolidayStyle

    var body: some View {
        Canvas { context, size in
            guard style.garland != .none else { return }
            let spans = 6
            let width = size.width / CGFloat(spans)
            var wire = Path()
            wire.move(to: CGPoint(x: 0, y: 1))
            for span in 0..<spans {
                let start = CGFloat(span) * width
                wire.addQuadCurve(to: CGPoint(x: start + width, y: 1),
                                  control: CGPoint(x: start + width / 2, y: 9))
            }
            context.stroke(wire, with: .color(KHTheme.ink.opacity(0.35)), lineWidth: 1)

            for item in 0..<(spans * 2) {
                // Two per span, a quarter and three quarters of the way along.
                let x = (CGFloat(item) + 0.5) * width / 2
                let color = style.garlandColors[item % style.garlandColors.count]
                var shape = Path()
                if style.garland == .lights {
                    shape.addEllipse(in: CGRect(x: x - 2.5, y: 4, width: 5, height: 7))
                } else {
                    shape.addLines([CGPoint(x: x - 6, y: 4), CGPoint(x: x + 6, y: 4), CGPoint(x: x, y: 12)])
                    shape.closeSubpath()
                }
                context.fill(shape, with: .color(color))
            }
        }
        .frame(height: 12)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Snow, confetti, petals, kites or sparks drifting over a screen. Holds still when
/// Reduce Motion is on, and costs nothing while the popover is closed (the view
/// is torn down).
struct Drifting: View {
    let drift: HolidayStyle.Drift
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20, paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                for index in 0..<drift.count {
                    // Cheap, stable pseudo-random numbers in 0..<1 for each piece.
                    let seed = Double(index) + 1
                    let a = (seed * 0.6180339887).truncatingRemainder(dividingBy: 1)
                    let b = (seed * 0.7548776662).truncatingRemainder(dividingBy: 1)

                    let speed = 12 + 18 * b
                    let travel = size.height + 10
                    let fallen = (b * travel + time * speed).truncatingRemainder(dividingBy: travel) - 5
                    let y = drift.rises ? size.height - fallen : fallen
                    let x = a * size.width + sin(time * 0.6 + seed) * 8
                    let radius = 1 + 1.6 * a

                    var piece = context
                    piece.translateBy(x: x, y: y)
                    let path: Path
                    switch drift.shape {
                    case .dot:
                        path = Path(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2))
                    case .confetti:
                        piece.rotate(by: .radians(time * (0.5 + a) + seed))
                        piece.opacity = 0.7
                        path = Path(CGRect(x: -radius - 1, y: -radius / 2, width: radius * 2 + 2, height: radius))
                    case .petal:
                        piece.rotate(by: .radians(sin(time * (0.4 + b) + seed) + seed))
                        piece.opacity = 0.75
                        path = Path(ellipseIn: CGRect(x: -radius - 2, y: -radius, width: radius * 2 + 4, height: radius * 2))
                    case .kite:
                        piece.rotate(by: .radians(sin(time * (0.8 + b) + seed) * 0.3))
                        piece.opacity = 0.75
                        let half = radius + 3
                        var diamond = Path()
                        diamond.addLines([CGPoint(x: 0, y: -half), CGPoint(x: half * 0.75, y: 0),
                                          CGPoint(x: 0, y: half), CGPoint(x: -half * 0.75, y: 0)])
                        diamond.closeSubpath()
                        path = diamond
                    }
                    piece.fill(path, with: .color(drift.colors[index % drift.colors.count]))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
