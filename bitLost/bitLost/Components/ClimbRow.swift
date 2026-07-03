import SwiftUI

struct ClimbRow: View {
    let climb: Climb
    @State private var appeared = false

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(climb.name)
                    .font(Theme.mono(14))
                    .foregroundStyle(Theme.mocha)
                    .lineLimit(1)

                if let area = climb.block?.name {
                    Text(area)
                        .font(Theme.mono(11))
                        .foregroundStyle(Theme.mocha.opacity(0.5))
                        .lineLimit(1)
                }
            }

            Spacer()

            if !climb.isVerified {
                Image(systemName: "questionmark.diamond")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.mocha.opacity(0.3))
            }

            if climb.isSent {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.mocha.opacity(0.35))
                    .transition(.scale.combined(with: .opacity))
            }

            if climb.isFavorite {
                Image(systemName: "bookmark.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.mocha.opacity(0.4))
                    .transition(.scale.combined(with: .opacity))
            }

            Text(climb.grade)
                .font(Theme.mono(14))
                .foregroundStyle(Theme.mocha)
                .frame(minWidth: 36, alignment: .trailing)

            Text(climb.blockNumber)
                .font(Theme.mono(14, weight: .bold))
                .foregroundStyle(Theme.mocha)
                .frame(minWidth: 28, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.chartreuse)
        .opacity(appeared ? (climb.isVerified ? 1 : 0.6) : 0)
        .offset(x: appeared ? 0 : 12)
        // Payoff moments: the seal and bookmark pop in with overshoot, and
        // favoriting gives a soft tactile tap wherever the row is visible.
        .animation(Theme.payoffSpring, value: climb.isSent)
        .animation(Theme.payoffSpring, value: climb.isFavorite)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: climb.isFavorite)
        // .task, not .onAppear: when a List reuses an on-screen cell for a
        // different climb (live search re-ranking on every keystroke), the
        // fresh identity resets `appeared` to false but onAppear never fires
        // again — leaving the row permanently invisible. A task is tied to
        // the view's identity, so it runs for every new climb in the cell.
        .task {
            withAnimation(.easeOut(duration: 0.25)) {
                appeared = true
            }
        }
    }
}
