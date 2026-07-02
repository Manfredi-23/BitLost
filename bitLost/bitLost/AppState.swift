import SwiftUI
import CoreLocation

enum SheetState: Equatable {
    case collapsed
    case menu
    case listOpen
}

enum TabSelection: Equatable {
    case favorites
    case allClimbs
    case user
}

enum MapLayer: String {
    case base = "ch.swisstopo.pixelkarte-grau"
    case aerial = "ch.swisstopo.swissimage-product"
}

enum ClimbSortOrder: String, CaseIterable {
    case gradeAscending = "Grade ↑"
    case gradeDescending = "Grade ↓"
    case alphabetical = "A–Z"
}

@Observable
final class AppState {
    var selectedArea: BoulderingArea = .chironico

    var sheetState: SheetState = .collapsed
    var activeTab: TabSelection? = nil

    var mapLayer: MapLayer = .base

    var searchQuery: String = ""
    var isSearchActive: Bool = false
    var matchedAmenities: [AmenityPin] = []

    var selectedClimb: Climb? = nil
    var isSelectionActive: Bool { selectedClimb != nil }

    var tappedBlock: Block? = nil

    var sortOrder: ClimbSortOrder = .alphabetical

    /// True while the climb list is open only because the user is typing a
    /// search, so clearing the query can collapse it again.
    private var searchOpenedList = false

    func revealMenu() {
        withAnimation(Theme.sheetSpring) {
            sheetState = .menu
        }
    }

    func collapse() {
        searchOpenedList = false
        withAnimation(Theme.sheetSpring) {
            sheetState = .collapsed
            activeTab = nil
            tappedBlock = nil
        }
    }

    func selectTab(_ tab: TabSelection) {
        searchOpenedList = false
        withAnimation(Theme.sheetSpring) {
            tappedBlock = nil
            if activeTab == tab {
                activeTab = nil
                sheetState = .menu
            } else {
                activeTab = tab
                sheetState = .listOpen
            }
        }
    }

    func selectClimb(_ climb: Climb) {
        searchOpenedList = false
        withAnimation(Theme.sheetSpring) {
            selectedClimb = climb
            tappedBlock = nil
            sheetState = .collapsed
            activeTab = nil
        }
    }

    func selectBlock(_ block: Block) {
        searchOpenedList = false
        withAnimation(Theme.sheetSpring) {
            selectedClimb = nil
            tappedBlock = block
            activeTab = nil
            sheetState = .listOpen
        }
    }

    func dismissSelection() {
        withAnimation(Theme.sheetSpring) {
            selectedClimb = nil
        }
    }

    func updateSearch(_ query: String) {
        searchQuery = query
        matchedAmenities = AmenityStore.search(query: query)

        // Typing surfaces the climb list live, ranked by closest match.
        // Remember when search opened it, so clearing the query closes it
        // again — but never auto-close a list the user opened themselves.
        let hasQuery = !query.trimmingCharacters(in: .whitespaces).isEmpty
        if hasQuery {
            if activeTab != .allClimbs || sheetState != .listOpen || tappedBlock != nil {
                searchOpenedList = true
                withAnimation(Theme.sheetSpring) {
                    tappedBlock = nil
                    activeTab = .allClimbs
                    sheetState = .listOpen
                }
            }
        } else if searchOpenedList {
            collapse()
        }
    }

    func clearSearch() {
        searchQuery = ""
        matchedAmenities = []
        isSearchActive = false
        if searchOpenedList {
            collapse()
        }
    }

    func toggleMapLayer() {
        mapLayer = mapLayer == .base ? .aerial : .base
    }
}
