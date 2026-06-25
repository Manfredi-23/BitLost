import SwiftUI
import SwiftData

struct FavoritesListView: View {
    @Bindable var appState: AppState
    @Query(filter: #Predicate<Climb> { $0.isFavorite }, sort: \Climb.name)
    var favorites: [Climb]
    @State private var climbToLog: Climb?

    private var regionFavorites: [Climb] {
        favorites.filter { $0.block?.region == appState.selectedArea.id }
    }

    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "Favorites")

            if regionFavorites.isEmpty {
                Text("No favorites yet. Swipe to add some.")
                    .font(Theme.mono(14))
                    .foregroundStyle(Theme.mocha.opacity(0.6))
                    .padding(24)
                    .frame(maxWidth: .infinity)
            } else {
                List {
                    ForEach(regionFavorites) { climb in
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
                                        climb.isFavorite = false
                                    }
                                } label: {
                                    Image(systemName: "bookmark.slash")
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
                .background(Theme.chartreuse)
            }
        }
        .background(Theme.chartreuse)
        .sheet(item: $climbToLog) { climb in
            LogAscentSheet(climb: climb)
                .presentationDetents([.medium])
        }
    }
}
