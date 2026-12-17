import SwiftUI

/// The Keyholdr logo (a balloon lifting a key), drawn as vectors and swinging from the
/// balloon like the animated mark on the website, but at the display's frame rate and with
/// no GIF banding. The balloon stays put; the key and its cords swing as one pendulum.
///
/// The motion is three sine waves of different periods (1.2 s, 2 s, 3.4 s), so it never
/// visibly repeats. It holds still, slightly off-centre, when Reduce Motion is on, and
/// costs nothing while the popover is closed (the view is torn down with it).
///
/// Shapes are the same coordinates as `branding/export/keyholdr-icon.svg`, so the mark
/// stays in step with the app icon.
struct BalloonKey: View {
    /// Height of the mark in points; the width follows the artwork's aspect ratio.
    var height: CGFloat = 64
    var animated: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Artwork box (the SVG viewBox) and the point the key hangs from.
    private static let box = CGRect(x: 20, y: 10, width: 450, height: 970)
    private static let pivot = CGPoint(x: 246, y: 433)
    private static let attach = CGPoint(x: 250, y: 512)
    private static let lean = -7.0  // degrees: the key's resting tilt

    var body: some View {
        let still = reduceMotion || !animated
        TimelineView(.animation(paused: still)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                Self.draw(&context, size: size, swing: still ? -3 : Self.swing(at: t))
            }
        }
        .frame(width: height * Self.box.width / Self.box.height, height: height)
        .accessibilityHidden(true)
    }

    /// Swing angle in degrees at `t` seconds.
    static func swing(at t: Double) -> Double {
        let tau = 2 * Double.pi
        return 8.0 * sin(tau * t / 1.2)
            + 4.5 * sin(tau * t / 2.0 + 1.3)
            + 2.5 * sin(tau * t / 3.4 + 0.4)
    }

    private static func draw(_ context: inout GraphicsContext, size: CGSize, swing: Double) {
        let ink = KHTheme.ink
        let scale = size.height / box.height
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -box.minX, y: -box.minY)

        // Cords and key, hanging from the balloon's knot.
        var hanging = context
        hanging.translateBy(x: pivot.x, y: pivot.y)
        hanging.rotate(by: .degrees(swing))
        hanging.translateBy(x: -pivot.x, y: -pivot.y)

        let dash = StrokeStyle(lineWidth: 7, dash: [15, 9])
        var cords = Path()
        cords.move(to: CGPoint(x: 202, y: 424)); cords.addLine(to: CGPoint(x: 238.7, y: 518.4))
        cords.move(to: CGPoint(x: 289.5, y: 424)); cords.addLine(to: CGPoint(x: 262.5, y: 515.5))
        hanging.stroke(cords, with: .color(ink), style: dash)

        hanging.translateBy(x: attach.x, y: attach.y)
        hanging.rotate(by: .degrees(lean))
        hanging.translateBy(x: -attach.x, y: -attach.y)
        hanging.fill(ring, with: .color(ink), style: FillStyle(eoFill: true))
        hanging.fill(shaft, with: .color(ink))

        // Balloon on top so the cords tuck into it.
        let balloon = Path(ellipseIn: CGRect(x: 243 - 205, y: 228 - 205, width: 410, height: 410))
        context.fill(
            balloon,
            with: .radialGradient(
                Gradient(colors: [ink.opacity(0.30), ink.opacity(0.46)]),
                center: CGPoint(x: 243 - 0.14 * 410, y: 228 - 0.20 * 410),
                startRadius: 0, endRadius: 0.85 * 410))
    }

    /// The key's round head: an outer ring, then a disc with a hole in it.
    private static let ring: Path = {
        var p = Path()
        for (cx, cy, r) in [(243.0, 601.0, 110.0), (243, 601, 92), (243, 601, 82), (245, 572, 32)] {
            p.addEllipse(in: CGRect(x: cx - r, y: cy - r, width: 2 * r, height: 2 * r))
        }
        return p
    }()

    private static let shaft: Path = {
        let pts: [(Double, Double)] = [
            (186, 690), (186, 727.5), (205, 730), (205, 756), (226, 766), (226, 788.5),
            (196, 807.5), (196, 820), (220, 834), (220, 854), (204, 862.5), (204, 871),
            (219, 881), (219, 897.5), (195, 912.5), (195, 930), (256, 959), (259, 735),
            (275, 736), (272, 965), (292, 940), (295, 690),
        ]
        var p = Path()
        p.move(to: CGPoint(x: pts[0].0, y: pts[0].1))
        for q in pts.dropFirst() { p.addLine(to: CGPoint(x: q.0, y: q.1)) }
        p.closeSubpath()
        return p
    }()
}
