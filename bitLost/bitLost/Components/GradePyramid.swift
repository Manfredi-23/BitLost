import SwiftUI

struct GradePyramid: View {
    let ascents: [Ascent]
    @State private var grown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var gradeCounts: [(grade: String, count: Int)] {
        var counts: [String: Int] = [:]
        for ascent in ascents {
            if let grade = ascent.climb?.grade {
                counts[grade, default: 0] += 1
            }
        }
        return counts
            .map { (grade: $0.key, count: $0.value) }
            .sorted { $0.grade.localizedCompare($1.grade) == .orderedAscending }
    }

    var body: some View {
        let data = gradeCounts
        let maxCount = data.map { $0.count }.max() ?? 1

        VStack(alignment: .leading, spacing: 4) {
            ForEach(data.indices, id: \.self) { index in
                let item = data[index]

                HStack(spacing: 8) {
                    Text(item.grade)
                        .font(Theme.mono(11, weight: .bold))
                        .foregroundStyle(Theme.mocha)
                        .frame(width: 36, alignment: .trailing)

                    GeometryReader { geo in
                        let fullWidth = max(4, geo.size.width * CGFloat(item.count) / CGFloat(maxCount))

                        // Bars grow out from the axis, bottom-up stagger, when
                        // the logbook opens. Reduce Motion shows them at size.
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Theme.mocha)
                            .frame(width: grown ? fullWidth : 4, height: geo.size.height)
                            .animation(
                                reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.04),
                                value: grown
                            )
                    }
                    .frame(height: 16)

                    Text("\(item.count)")
                        .font(Theme.mono(11))
                        .foregroundStyle(Theme.mocha.opacity(0.5))
                }
            }
        }
        .onAppear {
            grown = true
        }
    }
}
