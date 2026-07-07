import SwiftUI
import CoreLocation
import UIKit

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

/// A one-shot request to fly the map camera somewhere (e.g. a sector picked
/// from search results). The map performs each request exactly once, keyed
/// by `id`, so it never fights the user's own panning afterwards.
struct MapFocus: Equatable {
    let id: UUID
    let center: CLLocationCoordinate2D
    let span: Double

    static func == (lhs: MapFocus, rhs: MapFocus) -> Bool {
        lhs.id == rhs.id
    }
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

    var mapFocus: MapFocus? = nil

    // Right drawer: 3D block navigation. A nil target shows the chooser
    // (pick a block or line) instead of the compass.
    var showNavigation: Bool = false
    var navTarget: Block? = nil

    // Persisted so a climber's preferred sort survives app restarts.
    var sortOrder: ClimbSortOrder = ClimbSortOrder(rawValue: UserDefaults.standard.string(forKey: "climbSortOrder") ?? "") ?? .alphabetical {
        didSet { UserDefaults.standard.set(sortOrder.rawValue, forKey: "climbSortOrder") }
    }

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
        hideKeyboard()
        withAnimation(Theme.sheetSpring) {
            selectedClimb = nil
            tappedBlock = block
            activeTab = nil
            sheetState = .listOpen
        }
    }

    /// Flies the map to fit the given blocks (a sector picked from search)
    /// and collapses the sheet so the map takes the stage.
    func focusMap(on blocks: [Block]) {
        guard !blocks.isEmpty else { return }

        let latitudes = blocks.map { $0.latitude }
        let longitudes = blocks.map { $0.longitude }
        let center = CLLocationCoordinate2D(
            latitude: (latitudes.min()! + latitudes.max()!) / 2,
            longitude: (longitudes.min()! + longitudes.max()!) / 2
        )
        let latitudeMeters = (latitudes.max()! - latitudes.min()!) * 111_320
        let longitudeMeters = (longitudes.max()! - longitudes.min()!) * 111_320 * cos(center.latitude * .pi / 180)
        let span = max(500, max(latitudeMeters, longitudeMeters) * 1.4)

        hideKeyboard()
        selectedClimb = nil
        mapFocus = MapFocus(id: UUID(), center: center, span: span)
        collapse()
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    func dismissSelection() {
        withAnimation(Theme.sheetSpring) {
            selectedClimb = nil
        }
    }

    /// Opens the right-edge navigation drawer. A nil target lands on the
    /// block/line chooser; a non-nil target goes straight to the compass.
    func openNavigation(target: Block?) {
        hideKeyboard()
        navTarget = target
        withAnimation(Theme.sheetSpring) {
            showNavigation = true
        }
    }

    func closeNavigation() {
        withAnimation(Theme.sheetSpring) {
            showNavigation = false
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
