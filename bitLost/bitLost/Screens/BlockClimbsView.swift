import SwiftUI

struct BlockClimbsView: View {
    @Bindable var appState: AppState
    let block: Block

    private var sortedClimbs: [Climb] {
        block.climbs.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "Block \(block.number)")

            List {
                ForEach(sortedClimbs) { climb in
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
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Theme.chartreuse)
        }
        .background(Theme.chartreuse)
    }
}
