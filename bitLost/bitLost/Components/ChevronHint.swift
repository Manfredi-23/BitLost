import SwiftUI

/// A chevron that continuously morphs between pointing up and down instead of
/// swapping symbols: the bend animates through flat, so the flip rides the
/// same spring as the sheet. A slow breathing nudge hints at draggability.
struct ChevronHint: View {
    let pointsUp: Bool
    @State private var breathing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var direction: CGFloat { pointsUp ? 1 : -1 }

    var body: some View {
        ChevronShape(bend: direction)
            .stroke(Theme.mocha, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
            .frame(width: 36, height: 12)
            .frame(width: 44, height: 28)
            .offset(y: direction * (breathing ? -3 : 0))
            .contentShape(Rectangle())
            .accessibilityLabel(pointsUp ? "Open menu" : "Close menu")
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    breathing = true
                }
            }
    }
}

private struct ChevronShape: Shape {
    /// 1 points up, -1 points down; values in between morph through a flat line.
    var bend: CGFloat

    var animatableData: CGFloat {
        get { bend }
        set { bend = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let rise = rect.height / 2 * bend
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY + rise))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.midY - rise))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY + rise))
        return path
    }
}
