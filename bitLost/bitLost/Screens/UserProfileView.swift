import SwiftUI
import SwiftData

struct UserProfileView: View {
    @Bindable var appState: AppState
    @Environment(\.modelContext) private var context
    @Query(sort: \Ascent.date, order: .reverse) var allAscents: [Ascent]
    @Query var allClimbs: [Climb]

    @State private var ascentToEdit: Ascent?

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

    private var sendsThisMonth: Int {
        let calendar = Calendar.current
        return regionAscents.filter {
            calendar.isDate($0.date, equalTo: .now, toGranularity: .month)
        }.count
    }

    private var sessionGroups: [(date: Date, ascents: [Ascent])] {
        let grouped = Dictionary(grouping: regionAscents) { ascent in
            Calendar.current.startOfDay(for: ascent.date)
        }
        return grouped
            .sorted { $0.key > $1.key }
            .map { (date: $0.key, ascents: $0.value) }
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
                        sessionsSection
                    }
                    .padding(.vertical, 16)
                }
            }
        }
        .background(Theme.chartreuse)
        .sheet(item: $ascentToEdit) { ascent in
            if let climb = ascent.climb {
                LogAscentSheet(climb: climb, ascent: ascent)
                    .presentationDetents([.medium])
            }
        }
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
            // "This month" is always earnable — unlike a completion % that
            // reads ~0% against thousands of climbs and only demotivates.
            statCard(value: "\(sendsThisMonth)", label: "This Month")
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

    private var sessionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("SESSIONS")
                .font(Theme.mono(11, weight: .bold))
                .foregroundStyle(Theme.mocha.opacity(0.5))
                .padding(.horizontal, 16)

            ForEach(sessionGroups, id: \.date) { group in
                sessionCard(group)
            }
        }
    }

    private func sessionCard(_ group: (date: Date, ascents: [Ascent])) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(group.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                    .font(Theme.mono(12, weight: .bold))
                    .foregroundStyle(Theme.mocha)

                Spacer()

                Text("\(group.ascents.count) send\(group.ascents.count == 1 ? "" : "s")")
                    .font(Theme.mono(11))
                    .foregroundStyle(Theme.mocha.opacity(0.5))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            ForEach(group.ascents) { ascent in
                ascentRow(ascent)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.mocha.opacity(0.04))
        )
        .padding(.horizontal, 12)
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

                Text(ascent.climb?.grade ?? "–")
                    .font(Theme.mono(11))
                    .foregroundStyle(Theme.mocha.opacity(0.5))
            }

            Spacer()

            if ascent.attempts > 1 {
                Text("×\(ascent.attempts)")
                    .font(Theme.mono(12))
                    .foregroundStyle(Theme.mocha.opacity(0.4))
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 10))
                .foregroundStyle(Theme.mocha.opacity(0.25))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            ascentToEdit = ascent
        }
        .contextMenu {
            Button(role: .destructive) {
                withAnimation {
                    context.delete(ascent)
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }

            Button {
                ascentToEdit = ascent
            } label: {
                Label("Edit", systemImage: "pencil")
            }
        }
    }
}
