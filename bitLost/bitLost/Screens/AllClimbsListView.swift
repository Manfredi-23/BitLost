import SwiftUI
import SwiftData

struct AllClimbsListView: View {
    @Bindable var appState: AppState
    @Query var allClimbs: [Climb]
    @State private var climbToLog: Climb?
    @Namespace private var sortPill
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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

    // MARK: - Search ranking

    /// One entry in the ranked results: a climb, or a block/sector entity
    /// that acts as a shortcut onto the map.
    private struct RankedResult: Identifiable {
        enum Kind {
            case sector(name: String, blocks: [Block], climbCount: Int)
            case block(Block)
            case climb(Climb)
        }

        let id: String
        let kind: Kind
        let score: Int
        let priority: Int
        let sortName: String
    }

    /// Everything matching the query — sectors, blocks, climbs — closest
    /// match first.
    private var rankedResults: [RankedResult] {
        let query = folded(trimmedQuery)
        var results: [RankedResult] = []

        for climb in regionClimbs {
            if let score = matchScore(for: climb, query: query) {
                let result = RankedResult(
                    id: "climb-\(climb.id.uuidString)",
                    kind: .climb(climb),
                    score: score,
                    priority: 0,
                    sortName: climb.name
                )
                results.append(result)
            }
        }

        var blocksById: [UUID: Block] = [:]
        for climb in regionClimbs {
            if let block = climb.block {
                blocksById[block.id] = block
            }
        }
        let regionBlocks = Array(blocksById.values)

        // Block entities match on their number only; sector rows cover
        // sector-name matches so a sector query doesn't flood the list with
        // every one of its blocks.
        for block in regionBlocks {
            let number = folded(block.number)
            var score: Int?
            if number == query {
                score = 100
            } else if number.hasPrefix(query) {
                score = 75
            }
            if let score {
                let result = RankedResult(
                    id: "block-\(block.id.uuidString)",
                    kind: .block(block),
                    score: score,
                    priority: 1,
                    sortName: block.number
                )
                results.append(result)
            }
        }

        let sectorGroups = Dictionary(grouping: regionBlocks) { $0.name ?? "" }
        for (name, blocks) in sectorGroups where !name.isEmpty {
            let sector = folded(name)
            var score: Int?
            if sector == query {
                score = 100
            } else if sector.hasPrefix(query) {
                score = 90
            } else if sector.split(separator: " ").contains(where: { $0.hasPrefix(query) }) {
                score = 80
            } else if sector.contains(query) {
                score = 60
            }
            if let score {
                let climbCount = blocks.reduce(0) { $0 + $1.climbs.count }
                let result = RankedResult(
                    id: "sector-\(name)",
                    kind: .sector(name: name, blocks: blocks, climbCount: climbCount),
                    score: score,
                    priority: 2,
                    sortName: name
                )
                results.append(result)
            }
        }

        results.sort { lhs, rhs in
            if lhs.score != rhs.score { return lhs.score > rhs.score }
            if lhs.priority != rhs.priority { return lhs.priority > rhs.priority }
            return lhs.sortName.localizedCompare(rhs.sortName) == .orderedAscending
        }

        // Entities are shortcuts, not the content — keep only the few best.
        var sectorsKept = 0
        var blocksKept = 0
        results = results.filter { result in
            switch result.kind {
            case .sector:
                sectorsKept += 1
                return sectorsKept <= 3
            case .block:
                blocksKept += 1
                return blocksKept <= 5
            case .climb:
                return true
            }
        }

        return results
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

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: isSearching ? "Closest Matches" : "All the Bitstemmie")

            if isSearching {
                searchContent
            } else {
                browseContent
            }
        }
        .background(Theme.chartreuse)
        .sheet(item: $climbToLog) { climb in
            LogAscentSheet(climb: climb)
                .presentationDetents([.medium])
        }
    }

    @ViewBuilder
    private var searchContent: some View {
        let results = rankedResults

        HStack {
            Text(results.count == 1 ? "1 match" : "\(results.count) matches")
                .font(Theme.mono(12))
                .foregroundStyle(Theme.mocha.opacity(0.5))
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)

        if results.isEmpty {
            VStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 28))
                    .foregroundStyle(Theme.mocha.opacity(0.35))

                Text("Nothing matches \u{201C}\(trimmedQuery)\u{201D}\nin \(appState.selectedArea.name).")
                    .font(Theme.mono(14, weight: .bold))
                    .foregroundStyle(Theme.mocha.opacity(0.7))
                    .multilineTextAlignment(.center)

                Text("Search covers this area only. Try a climb name, grade, block number, or sector — or switch areas from the logo.")
                    .font(Theme.mono(12))
                    .foregroundStyle(Theme.mocha.opacity(0.45))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 24)
        } else {
            List {
                ForEach(results) { result in
                    resultRow(result)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    @ViewBuilder
    private var browseContent: some View {
        HStack(spacing: 8) {
            ForEach(ClimbSortOrder.allCases, id: \.self) { order in
                let isActive = appState.sortOrder == order
                Button {
                    withAnimation(reduceMotion ? nil : Theme.pillSpring) {
                        appState.sortOrder = order
                    }
                } label: {
                    Text(order.rawValue)
                        .font(Theme.mono(12, weight: isActive ? .bold : .regular))
                        .foregroundStyle(isActive ? Theme.chartreuse : Theme.mocha)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background {
                            // One pill slides between the chips.
                            if isActive {
                                Capsule()
                                    .fill(Theme.mocha)
                                    .matchedGeometryEffect(id: "sort-pill", in: sortPill)
                            }
                        }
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

        List {
            ForEach(sortedClimbs) { climb in
                climbRow(climb)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    @ViewBuilder
    private func resultRow(_ result: RankedResult) -> some View {
        switch result.kind {
        case .sector(let name, let blocks, let climbCount):
            let blockLabel = blocks.count == 1 ? "1 block" : "\(blocks.count) blocks"
            let climbLabel = climbCount == 1 ? "1 climb" : "\(climbCount) climbs"
            EntityRow(title: name, subtitle: "\(blockLabel) · \(climbLabel)", tag: "SECTOR")
                .listRowInsets(EdgeInsets())
                .listRowSeparatorTint(Theme.mocha.opacity(0.3))
                .listRowBackground(Theme.chartreuse)
                .onTapGesture {
                    appState.focusMap(on: blocks)
                }
        case .block(let block):
            let count = block.climbs.count
            let climbLabel = count == 1 ? "1 climb" : "\(count) climbs"
            let subtitle = (block.name.map { "\($0) · " } ?? "") + climbLabel
            EntityRow(title: "Block \(block.number)", subtitle: subtitle, tag: "BLOCK")
                .listRowInsets(EdgeInsets())
                .listRowSeparatorTint(Theme.mocha.opacity(0.3))
                .listRowBackground(Theme.chartreuse)
                .onTapGesture {
                    appState.selectBlock(block)
                }
        case .climb(let climb):
            climbRow(climb)
        }
    }

    private func climbRow(_ climb: Climb) -> some View {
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

/// A block or sector result: same typography as a climb row, plus a small
/// mocha tag naming what kind of thing you're tapping.
private struct EntityRow: View {
    let title: String
    let subtitle: String
    let tag: String

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.mono(14, weight: .bold))
                    .foregroundStyle(Theme.mocha)
                    .lineLimit(1)

                Text(subtitle)
                    .font(Theme.mono(11))
                    .foregroundStyle(Theme.mocha.opacity(0.5))
                    .lineLimit(1)
            }

            Spacer()

            Text(tag)
                .font(Theme.mono(10, weight: .bold))
                .foregroundStyle(Theme.chartreuse)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(Theme.mocha.opacity(0.85)))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.chartreuse)
        .contentShape(Rectangle())
    }
}
