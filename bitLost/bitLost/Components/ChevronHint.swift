import SwiftUI

struct ChevronHint: View {
    let pointsUp: Bool
    @State private var nudge = false

    var body: some View {
        Image(systemName: pointsUp ? "chevron.compact.up" : "chevron.compact.down")
            .font(.system(size: 28, weight: .bold))
            .foregroundStyle(Theme.mocha)
            .frame(width: 44, height: 28)
            .offset(y: nudge ? (pointsUp ? -3 : 3) : 0)
            .contentShape(Rectangle())
            .onAppear {
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    nudge = true
                }
            }
            .onChange(of: pointsUp) {
                nudge = false
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    nudge = true
                }
            }
    }
}
