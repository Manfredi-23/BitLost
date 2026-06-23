import SwiftUI

struct ChevronHint: View {
    let pointsUp: Bool

    var body: some View {
        Image(systemName: pointsUp ? "chevron.compact.up" : "chevron.compact.down")
            .font(.system(size: 28, weight: .bold))
            .foregroundStyle(Theme.chartreuse)
            .frame(width: 44, height: 28)
            .contentShape(Rectangle())
    }
}
