import SwiftUI
import SwiftData

struct AllClimbsListView: View {
    @Bindable var appState: AppState
    @Query var allClimbs: [Climb]
    @State private var climbToLog: Climb?

    private var regionClimbs: [Climb] {
        allClimbs.filter { $0.block?.region == appState.selectedArea.id }
    }

    var sortedClimbs: [Climb] {
        switch appState.sortOrder {
        case .alphabetical:
            return regionClimbs.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .gradeAscending:
            return regionClimbs.sorted { $0.grade.localizedCompare($1.grade) == .orderedAscending }
        case .gradeDescending:
            return regionClimbs.sorted { $0.grade.localizedCompare($1.grade) == .orderedDescending }
        }
    }

    private var trimmedQuery: String {
        appState.searchQuery.trimmingCharacters(in: .whitespaces)
    }

    private var isSearching: Bool {
        !trimmedQuery.isEmpty
    }

    /// Region climbs matching the query, closest match first.
    private var searchResults: [Climb] {
        let query = folded(trimmedQuery)

        var scored: [(climb: Climb, score: Int)] = []
        for climb in regionClimbs {
            if let score = matchScore(for: climb, query: query) {
                scored.append((climb: climb, score: score))
            }
        }

        scored.sort { lhs, rhs in
            if lhs.score != rhs.score {
                return lhs.score > rhs.score
            }
            return lhs.climb.name.localizedCompare(rhs.climb.name) == .orderedAscending
        }

        return scored.map { $0.climb }
    }

    private var displayedClimbs: [Climb] {
        isSearching ? searchResults : sortedClimbs
    }

    private func folded(_ string: String) -> String {
        string.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }

    /// Higher scores are closer matches; nil means no match at all.
    private func matchScore(for climb: Climb, query: String) -> Int? {
        let name = folded(climb.name)
        if name == query { return 100 }
        if name.hasPrefix(query) { return 90 }
        if name.split(separator: " ").contains(where: { $0.hasPrefix(query) }) { return 80 }
        if name.contains(query) { return 60 }

        let grade = folded(climb.grade)
        if grade == query { return 55 }

        let number = folded(climb.blockNumber)
        if number == query { return 50 }
        if grade.hasPrefix(query) { return 45 }
        if number.hasPrefix(query) { return 40 }

        if let sector = climb.block?.name {
            let foldedSector = folded(sector)
            if foldedSector.hasPrefix(query) { return 30 }
            if foldedSector.contains(query) { return 20 }
        }

        return nil
    }

    var body: some View {
        let climbs = displayedClimbs

        return VStack(spacing: 0) {
            SectionTitle(title: isSearching ? "Closest Matches" : "All the Bitstemmie")

            if isSearching {
                HStack {
                    Text(climbs.count == 1 ? "1 match" : "\(climbs.count) matches")
                        .font(Theme.mono(12))
                        .foregroundStyle(Theme.mocha.opacity(0.5))
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            } else {
                HStack(spacing: 8) {
                    ForEach(ClimbSortOrder.allCases, id: \.self) { order in
                        Button {
                            withAnimation {
                                appState.sortOrder = order
                            }
                        } label: {
                            Text(order.rawValue)
                                .font(Theme.mono(12, weight: appState.sortOrder == order ? .bold : .regular))
                                .foregroundStyle(appState.sortOrder == order ? Theme.chartreuse : Theme.mocha)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(appState.sortOrder == order ? Theme.mocha : Color.clear)
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(Theme.mocha, lineWidth: 1)
                                )
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }

            if isSearching && climbs.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 28))
                        .foregroundStyle(Theme.mocha.opacity(0.35))

                    Text("Nothing matches \u{201C}\(trimmedQuery)\u{201D}.")
                        .font(Theme.mono(14, weight: .bold))
                        .foregroundStyle(Theme.mocha.opacity(0.7))

                    Text("Try a climb name, grade, block number, or sector.")
                        .font(Theme.mono(12))
                        .foregroundStyle(Theme.mocha.opacity(0.45))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 24)
            } else {
                List {
                    ForEach(climbs) { climb in
                        ClimbRow(climb: climb)
                            .listRowInsets(EdgeInsets())
                            .listRowSeparatorTint(Theme.mocha.opacity(0.3))
                            .listRowBackground(Theme.chartreuse)
                            .onTapGesture {
                                appState.selectClimb(climb)
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    withAnimation {
                                        climb.isFavorite = true
                                    }
                                } label: {
                                    Image(systemName: "bookmark.fill")
                                }
                                .tint(Theme.mocha)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button {
                                    climbToLog = climb
                                } label: {
                                    Image(systemName: "checkmark")
                                }
                                .tint(Theme.mocha)
                            }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .background(Theme.chartreuse)
        .sheet(item: $climbToLog) { climb in
            LogAscentSheet(climb: climb)
                .presentationDetents([.medium])
        }
    }
}
