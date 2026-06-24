import SwiftUI
import SwiftData

struct UserProfileView: View {
    @Bindable var appState: AppState
    @Query(sort: \Ascent.date, order: .reverse) var allAscents: [Ascent]
    @Query var allClimbs: [Climb]

    private var regionAscents: [Ascent] {
        allAscents.filter { $0.climb?.block?.region == appState.selectedArea.id }
    }

    private var regionClimbs: [Climb] {
        allClimbs.filter { $0.block?.region == appState.selectedArea.id }
    }

    private var uniqueSends: Int {
        Set(regionAscents.compactMap { $0.climb?.id }).count
    }

    private var totalClimbs: Int {
        regionClimbs.count
    }

    private var hardestSend: String? {
        regionAscents
            .compactMap { $0.climb?.grade }
            .sorted { $0.localizedCompare($1) == .orderedDescending }
            .first
    }

    private var flashCount: Int {
        regionAscents.filter { $0.sendStyle == .flash }.count
    }

    private var recentAscents: [Ascent] {
        Array(regionAscents.prefix(8))
    }

    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "Logbook")

            if regionAscents.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        statsGrid
                        pyramidSection
                        recentSection
                    }
                    .padding(.vertical, 16)
                }
            }
        }
        .background(Theme.chartreuse)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()

            Image(systemName: "figure.climbing")
                .font(.system(size: 40))
                .foregroundStyle(Theme.mocha.opacity(0.3))

            Text("No sends yet.")
                .font(Theme.mono(16, weight: .bold))
                .foregroundStyle(Theme.mocha)

            Text("Select a climb and tap the\ncheckmark to log your first ascent.")
                .font(Theme.mono(12))
                .foregroundStyle(Theme.mocha.opacity(0.5))
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity)
    }

    private var statsGrid: some View {
        HStack(spacing: 12) {
            statCard(value: "\(uniqueSends)/\(totalClimbs)", label: "Sends")
            if let hardest = hardestSend {
                statCard(value: hardest, label: "Hardest")
            }
            statCard(value: "\(flashCount)", label: "Flashes")
            statCard(
                value: totalClimbs > 0
                    ? "\(Int(Double(uniqueSends) / Double(totalClimbs) * 100))%"
                    : "0%",
                label: "Complete"
            )
        }
        .padding(.horizontal, 16)
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Theme.ojuju(20))
                .foregroundStyle(Theme.mocha)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(Theme.mono(10))
                .foregroundStyle(Theme.mocha.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Theme.mocha.opacity(0.2), lineWidth: 1)
        )
    }

    private var pyramidSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("GRADE PYRAMID")
                .font(Theme.mono(11, weight: .bold))
                .foregroundStyle(Theme.mocha.opacity(0.5))
                .padding(.horizontal, 16)

            GradePyramid(ascents: regionAscents)
                .padding(.horizontal, 16)
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("RECENT")
                .font(Theme.mono(11, weight: .bold))
                .foregroundStyle(Theme.mocha.opacity(0.5))
                .padding(.horizontal, 16)

            ForEach(recentAscents) { ascent in
                ascentRow(ascent)
            }
        }
    }

    private func ascentRow(_ ascent: Ascent) -> some View {
        HStack(spacing: 10) {
            Image(systemName: ascent.sendStyle.icon)
                .font(.system(size: 14))
                .foregroundStyle(Theme.mocha.opacity(0.6))
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(ascent.climb?.name ?? "Unknown")
                    .font(Theme.mono(13, weight: .bold))
                    .foregroundStyle(Theme.mocha)
                    .lineLimit(1)

                Text("\(ascent.climb?.grade ?? "–") · \(ascent.date.formatted(.dateTime.month(.abbreviated).day()))")
                    .font(Theme.mono(11))
                    .foregroundStyle(Theme.mocha.opacity(0.5))
            }

            Spacer()

            if ascent.attempts > 1 {
                Text("×\(ascent.attempts)")
                    .font(Theme.mono(12))
                    .foregroundStyle(Theme.mocha.opacity(0.4))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }
}
