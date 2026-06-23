import SwiftUI
import SwiftData

struct MainScreen: View {
    @State private var appState = AppState()
    @Query var blocks: [Block]

    var body: some View {
        ZStack {
            Theme.chartreuse
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    SwisstopoMapView(
                        blocks: blocks,
                        amenities: appState.matchedAmenities,
                        selectedClimb: appState.selectedClimb,
                        layer: appState.mapLayer
                    )
                    .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
                    .padding(.horizontal, 8)
                    .padding(.top, 4)

                    SearchBar(appState: appState)

                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Text("© swisstopo")
                                .font(Theme.mono(10))
                                .foregroundStyle(Theme.mocha)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.ultraThinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                                .padding(12)
                        }
                    }
                }
                .frame(maxHeight: .infinity)

                BottomSheet(appState: appState) {
                    VStack(spacing: 0) {
                        MenuBar(appState: appState)

                        if let tab = appState.activeTab {
                            tabContent(for: tab)
                        }
                    }
                }
            }

            if appState.isSelectionActive {
                VStack {
                    Spacer()
                    SelectionBar(appState: appState)
                }
            }
        }
    }

    @ViewBuilder
    private func tabContent(for tab: TabSelection) -> some View {
        switch tab {
        case .favorites:
            FavoritesListView(appState: appState)
        case .allClimbs:
            AllClimbsListView(appState: appState)
        case .user:
            UserPlaceholderView()
        }
    }
}
