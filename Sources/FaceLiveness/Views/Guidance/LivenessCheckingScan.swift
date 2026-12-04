import SwiftUI

/// What fills the camera window while the result is checked, in place of the face: circles of the
/// location's colour that grow and brighten as a focus wanders over them, so the wait reads as the
/// photo being looked at.
struct LivenessCheckingScan: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The camera window on screen, in the capture screen's coordinates.
    let area: CGRect
    let accent: Color

    var body: some View {
        TimelineView(.animation) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            Canvas { canvas, _ in
                if reduceMotion {
                    // Nothing moves: the circles pulse together instead.
                    let pulse = 0.5 + 0.5 * sin(time * 2)
                    drawCircles(in: canvas, area: area) { _ in pulse }
                } else {
                    let focus = Self.focus(in: area, at: time)
                    let reach = area.width * LivenessCaptureStyle.scanFocusReach
                    drawCircles(in: canvas, area: area) { point in
                        let distance = hypot(point.x - focus.x, point.y - focus.y) / reach
                        return exp(-distance * distance)
                    }
                }
            }
            .mask(alignment: .topLeading) {
                fadeOut(area: area)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Where the focus is: a slow, looping figure-of-eight over the window, so it reaches every part
    /// of it without ever stopping or jumping.
    private static func focus(in area: CGRect, at time: TimeInterval) -> CGPoint {
        let cycle = time * 2 * .pi / LivenessCaptureStyle.scanFocusPeriod
        return CGPoint(
            x: area.midX + area.width * 0.28 * sin(cycle),
            y: area.midY + area.height * 0.3 * sin(cycle * 0.5 + 0.8))
    }

    /// Solid over the middle of the window and fading to nothing at its edge, so the circles never
    /// stop at a hard line.
    private func fadeOut(area: CGRect) -> some View {
        EllipticalGradient(
            stops: [
                .init(color: .white, location: LivenessCaptureStyle.scanFadeStart),
                .init(color: .clear, location: 1)
            ],
            center: .center,
            startRadiusFraction: 0,
            endRadiusFraction: 0.5)
            .frame(width: area.width, height: area.height)
            .offset(x: area.minX, y: area.minY)
    }

    /// A few circles over the window in offset rows, small and faint until `light` (0 to 1, by
    /// position) grows and brightens them.
    private func drawCircles(in canvas: GraphicsContext, area: CGRect, light: (CGPoint) -> Double) {
        let spacing = area.width / LivenessCaptureStyle.scanCirclesAcross
        let rowSpacing = spacing * 0.87
        let rows = Int(area.height / rowSpacing) + 1
        let columns = Int(area.width / spacing) + 2
        let top = area.midY - CGFloat(rows - 1) * rowSpacing / 2
        for row in 0..<rows {
            let shift = row % 2 == 0 ? 0 : spacing / 2
            let left = area.midX - CGFloat(columns - 1) * spacing / 2 + shift
            for column in 0..<columns {
                let point = CGPoint(x: left + CGFloat(column) * spacing, y: top + CGFloat(row) * rowSpacing)
                guard Self.isInside(point, ellipse: area) else { continue }
                let lit = light(point)
                let radius = spacing * (0.06 + 0.14 * lit)
                canvas.fill(
                    Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)),
                    with: .color(accent.opacity(0.3 + 0.7 * lit)))
            }
        }
    }

    private static func isInside(_ point: CGPoint, ellipse: CGRect) -> Bool {
        let x = (point.x - ellipse.midX) / (ellipse.width / 2)
        let y = (point.y - ellipse.midY) / (ellipse.height / 2)
        return x * x + y * y <= 1
    }
}
