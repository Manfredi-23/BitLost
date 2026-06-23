import SwiftUI
import SwiftData

struct FavoritesListView: View {
    @Bindable var appState: AppState
    @Query(filter: #Predicate<Climb> { $0.isFavorite }, sort: \Climb.name)
    var favorites: [Climb]

    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "Favorites")

            if favorites.isEmpty {
                Text("No favorites yet. Swipe to add some.")
                    .font(Theme.mono(14))
                    .foregroundStyle(Theme.mocha.opacity(0.6))
                    .padding(24)
                    .frame(maxWidth: .infinity)
            } else {
                List {
                    ForEach(favorites) { climb in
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
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Theme.chartreuse)
            }
        }
        .background(Theme.chartreuse)
    }
}
