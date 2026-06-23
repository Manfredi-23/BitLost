import SwiftUI

struct ClimbRow: View {
    let climb: Climb

    var body: some View {
        HStack {
            Text(climb.name)
                .font(Theme.mono(15))
                .foregroundStyle(Theme.mocha)
                .lineLimit(1)

            Spacer()

            Text(climb.grade)
                .font(Theme.mono(15))
                .foregroundStyle(Theme.mocha)
                .frame(width: 40, alignment: .trailing)

            Text(climb.blockNumber)
                .font(Theme.mono(15, weight: .bold))
                .foregroundStyle(Theme.mocha)
                .frame(width: 32, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Theme.chartreuse)
    }
}
