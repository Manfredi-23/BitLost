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

    func revealMenu() {
        withAnimation(Theme.sheetSpring) {
            sheetState = .menu
        }
    }

    func collapse() {
        withAnimation(Theme.sheetSpring) {
            sheetState = .collapsed
            activeTab = nil
            tappedBlock = nil
        }
    }

    func selectTab(_ tab: TabSelection) {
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
        withAnimation(Theme.sheetSpring) {
            selectedClimb = climb
            tappedBlock = nil
            sheetState = .collapsed
            activeTab = nil
        }
    }

    func selectBlock(_ block: Block) {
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
    }

    func clearSearch() {
        searchQuery = ""
        matchedAmenities = []
        isSearchActive = false
    }

    func toggleMapLayer() {
        mapLayer = mapLayer == .base ? .aerial : .base
    }
}
