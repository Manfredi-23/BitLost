import SwiftUI

struct GradePyramid: View {
    let ascents: [Ascent]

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
        let maxCount = data.map(\.count).max() ?? 1

        VStack(alignment: .leading, spacing: 4) {
            ForEach(data, id: \.grade) { item in
                HStack(spacing: 8) {
                    Text(item.grade)
                        .font(Theme.mono(11, weight: .bold))
                        .foregroundStyle(Theme.mocha)
                        .frame(width: 36, alignment: .trailing)

                    GeometryReader { geo in
                        let barWidth = max(4, geo.size.width * CGFloat(item.count) / CGFloat(maxCount))

                        RoundedRectangle(cornerRadius: 3)
                            .fill(Theme.mocha)
                            .frame(width: barWidth, height: geo.size.height)
                    }
                    .frame(height: 16)

                    Text("\(item.count)")
                        .font(Theme.mono(11))
                        .foregroundStyle(Theme.mocha.opacity(0.5))
                }
            }
        }
    }
}
