import SwiftUI

/// Fairy lights, bunting or a flag ribbon across the top edge of the popover.
struct Garland: View {
    let style: HolidayStyle

    var body: some View {
        Canvas { context, size in
            guard style.garland != .none else { return }
            if style.garland == .ribbon {
                for (stripe, color) in style.garlandColors.enumerated() {
                    context.fill(Path(CGRect(x: 0, y: CGFloat(stripe) * 3, width: size.width, height: 3)),
                                 with: .color(color))
                }
                return
            }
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
    /// Emoji drifting along with the shapes.
    var glyphs: [String] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20, paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                // A handful of emoji; every third piece, so the list stays readable.
                let pictures = glyphs.map { context.resolve(Text(verbatim: $0).font(.system(size: 14))) }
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
                    if !pictures.isEmpty, index.isMultiple(of: 3) {
                        piece.rotate(by: .radians(sin(time * 0.7 + seed) * 0.35))
                        piece.opacity = 0.85
                        piece.draw(pictures[index / 3 % pictures.count], at: .zero)
                        continue
                    }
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

/// Rockets that climb and burst, three on a staggered loop. Small and fading so
/// the list stays readable; not drawn at all when Reduce Motion is on.
struct Fireworks: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let period = 2.7
    /// Share of each period the rocket spends climbing.
    private static let climb = 0.28

    var body: some View {
        if !reduceMotion {
            TimelineView(.animation(minimumInterval: 1.0 / 30)) { timeline in
                Canvas { context, size in
                    let time = timeline.date.timeIntervalSinceReferenceDate
                    for slot in 0..<3 {
                        let clock = time / Self.period + Double(slot) / 3
                        draw(burst: Int(clock) * 3 + slot, progress: clock - clock.rounded(.down),
                             in: &context, size: size)
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private func draw(burst: Int, progress: Double, in context: inout GraphicsContext, size: CGSize) {
        // A new spot, size and colour for every burst, stable while it lasts.
        let seed = Double(burst % 997) + 1
        let a = (seed * 0.6180339887).truncatingRemainder(dividingBy: 1)
        let b = (seed * 0.7548776662).truncatingRemainder(dividingBy: 1)
        let center = CGPoint(x: size.width * (0.15 + 0.7 * a), y: size.height * (0.14 + 0.45 * b))
        let color = colors[burst % colors.count]

        if progress < Self.climb {
            let q = progress / Self.climb
            let y = size.height - (size.height - center.y) * (1 - (1 - q) * (1 - q))
            var trail = Path()
            trail.move(to: CGPoint(x: center.x, y: y))
            trail.addLine(to: CGPoint(x: center.x, y: y + 14 * (1 - q) + 3))
            context.stroke(trail, with: .color(color.opacity(0.7)),
                           style: StrokeStyle(lineWidth: 2, lineCap: .round))
            return
        }

        let q = (progress - Self.climb) / (1 - Self.climb)
        let spread = 1 - pow(1 - q, 3)
        let fade = 1 - q * q
        let radius = 38 + 24 * b
        let sparks = 20
        for spark in 0..<sparks {
            let angle = Double(spark) / Double(sparks) * 2 * .pi + a
            // Alternate long and short sparks for a fuller bloom.
            let reach = radius * spread * (spark.isMultiple(of: 2) ? 1 : 0.62)
            let drop = 22 * q * q
            let head = CGPoint(x: center.x + cos(angle) * reach, y: center.y + sin(angle) * reach + drop)
            let tail = CGPoint(x: center.x + cos(angle) * reach * 0.72,
                               y: center.y + sin(angle) * reach * 0.72 + drop * 0.7)
            var line = Path()
            line.move(to: tail)
            line.addLine(to: head)
            context.stroke(line, with: .color(color.opacity(0.8 * fade)),
                           style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
            context.fill(Path(ellipseIn: CGRect(x: head.x - 1.4, y: head.y - 1.4, width: 2.8, height: 2.8)),
                         with: .color(color.opacity(fade)))
        }
    }
}
