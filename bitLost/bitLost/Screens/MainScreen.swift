import SwiftUI
import SwiftData

struct MainScreen: View {
    @State private var appState = AppState()
    @Query var blocks: [Block]

    var body: some View {
        GeometryReader { geo in
            let topInset = geo.safeAreaInsets.top

            ZStack(alignment: .bottom) {
                Theme.chartreuse
                    .ignoresSafeArea()

                SwisstopoMapView(
                    blocks: blocks,
                    amenities: appState.matchedAmenities,
                    selectedClimb: appState.selectedClimb,
                    layer: appState.mapLayer
                )
                .ignoresSafeArea(edges: .top)
                .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
                .padding(.horizontal, 8)

                VStack(spacing: 0) {
                    SearchBar(appState: appState)
                        .padding(.top, topInset + 8)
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
                            .padding(.trailing, 16)
                            .padding(.bottom, 8)
                    }
                }
                .ignoresSafeArea(edges: .top)

                BottomSheet(appState: appState) {
                    VStack(spacing: 0) {
                        MenuBar(appState: appState)

                        if let tab = appState.activeTab {
                            tabContent(for: tab)
                        }
                    }
                }

                if appState.isSelectionActive {
                    SelectionBar(appState: appState)
                        .padding(.bottom, 8)
                }
            }
            .ignoresSafeArea()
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
