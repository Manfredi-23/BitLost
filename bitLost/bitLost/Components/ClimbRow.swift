import SwiftUI

struct ClimbRow: View {
    let climb: Climb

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
    }
}
