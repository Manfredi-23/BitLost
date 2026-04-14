# BitLost UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the complete BitLost bouldering app UI from the approved design spec, following a shell-first approach — core navigation shell, then content screens.

**Architecture:** Single-screen SwiftUI app with a layered ZStack. A custom bottom sheet (driven by DragGesture) manages three states: collapsed, menu, and list-open. The map (Swisstopo tiles via MKMapView) sits at the base layer and resizes as the sheet expands. All state is managed by a single `AppState` ObservableObject.

**Tech Stack:** Swift 5.9+, SwiftUI, MapKit (MKMapView via UIViewRepresentable), SwiftData, Xcode 15+, iOS 17+

**Design spec:** `docs/superpowers/specs/2026-04-14-bitlost-ui-ux-design.md`
**Design assets:** `design/` folder on the `design-assets` branch

---

## File Structure

```
bitLost/bitLost/
├── bitLostApp.swift                  — App entry point, model container, splash gate
├── Theme.swift                       — Colors (#e2f20c, #362c28), fonts (Ojuju, IBM Plex Mono)
├── AppState.swift                    — Observable state: sheet state, active tab, selection, search
├── Models/
│   ├── Block.swift                   — SwiftData model for boulder blocks
│   ├── Climb.swift                   — SwiftData model for climbing routes
│   ├── AmenityPin.swift              — Struct for amenity data (toilet, parking, bar, water)
│   └── AmenityStore.swift            — Loads amenity data + keyword matching
├── SeedData.swift                    — Seed blocks + climbs for development (replaces current)
├── Map/
│   ├── SwisstopoMapView.swift        — MKMapView wrapper (replaces current, adds clustering + selection)
│   ├── BlockAnnotation.swift         — Custom MKAnnotation for block pins
│   ├── BlockAnnotationView.swift     — 4-pointed star pin rendering
│   └── AmenityAnnotationView.swift   — Amenity pin rendering with category icons
├── Components/
│   ├── BottomSheet.swift             — Custom drag-gesture bottom sheet (collapsed/menu/list)
│   ├── MenuBar.swift                 — Tab icons + Aerial/Base toggle
│   ├── SearchBar.swift               — Glassmorphic search bar
│   ├── SelectionBar.swift            — Selected climb bar with dismiss
│   ├── ClimbRow.swift                — Reusable list row (name + grade + block#)
│   ├── SectionTitle.swift            — Ojuju bold title with chartreuse underline
│   └── ChevronHint.swift             — Animated double chevron
├── Screens/
│   ├── SplashScreen.swift            — 3-second splash with logo
│   ├── MainScreen.swift              — Root ZStack composing all layers
│   ├── FavoritesListView.swift       — Favorites tab content
│   ├── AllClimbsListView.swift       — All climbs tab content with sort
│   └── UserPlaceholderView.swift     — Sarcastic placeholder
├── Resources/
│   ├── Ojuju-Bold.ttf                — Bundled font
│   ├── IBMPlexMono-Regular.ttf       — Bundled font
│   ├── IBMPlexMono-Bold.ttf          — Bundled font
│   └── seed-data.json                — Seed blocks + climbs JSON
├── Assets.xcassets/
│   ├── Colors/
│   │   ├── NeonChartreuse.colorset/  — #e2f20c
│   │   └── DeepMocha.colorset/       — #362c28
│   └── Icons/
│       ├── icon-favorites.imageset/  — From BitLost-icons_Favorites.svg
│       ├── icon-list.imageset/       — From BitLost-icons_List.svg
│       ├── icon-user.imageset/       — From BitLost-icons_User.svg
│       ├── icon-beer.imageset/       — From BitLost-icons_Beer.svg
│       ├── icon-parking.imageset/    — From BitLost-icons_Parking.svg
│       ├── icon-toilet.imageset/     — From BitLost-icons_Toilet.svg
│       ├── icon-water.imageset/      — From BitLost-icons_Water.svg
│       └── logo.imageset/            — From BitLost_logo-01_MC_260414.svg
└── Info.plist                        — Updated with font registrations
```

---

## Task 0: Project Setup — Fonts, Colors, and Theme

**Files:**
- Create: `bitLost/bitLost/Theme.swift`
- Modify: `bitLost/bitLost/Info.plist`
- Create: `bitLost/bitLost/Resources/Ojuju-Bold.ttf` (download from Google Fonts)
- Create: `bitLost/bitLost/Resources/IBMPlexMono-Regular.ttf`
- Create: `bitLost/bitLost/Resources/IBMPlexMono-Bold.ttf`
- Create: `bitLost/bitLost/Assets.xcassets/Colors/NeonChartreuse.colorset/Contents.json`
- Create: `bitLost/bitLost/Assets.xcassets/Colors/DeepMocha.colorset/Contents.json`

- [ ] **Step 1: Download fonts from Google Fonts**

Download these three font files and place them in `bitLost/bitLost/Resources/`:
- Ojuju-Bold.ttf from https://fonts.google.com/specimen/Ojuju
- IBMPlexMono-Regular.ttf from https://fonts.google.com/specimen/IBM+Plex+Mono
- IBMPlexMono-Bold.ttf from https://fonts.google.com/specimen/IBM+Plex+Mono

- [ ] **Step 2: Register fonts in Info.plist**

Modify `bitLost/bitLost/Info.plist` — add the font registration keys:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>NSLocationWhenInUseUsageDescription</key>
	<string>bitLost needs your location to show where you are on the map.</string>
	<key>UIAppFonts</key>
	<array>
		<string>Ojuju-Bold.ttf</string>
		<string>IBMPlexMono-Regular.ttf</string>
		<string>IBMPlexMono-Bold.ttf</string>
	</array>
</dict>
</plist>
```

- [ ] **Step 3: Create color assets**

Create `bitLost/bitLost/Assets.xcassets/Colors/NeonChartreuse.colorset/Contents.json`:

```json
{
  "colors" : [
    {
      "color" : {
        "color-space" : "srgb",
        "components" : {
          "red" : "0.886",
          "green" : "0.949",
          "blue" : "0.047",
          "alpha" : "1.000"
        }
      },
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
```

Create `bitLost/bitLost/Assets.xcassets/Colors/DeepMocha.colorset/Contents.json`:

```json
{
  "colors" : [
    {
      "color" : {
        "color-space" : "srgb",
        "components" : {
          "red" : "0.212",
          "green" : "0.173",
          "blue" : "0.157",
          "alpha" : "1.000"
        }
      },
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
```

- [ ] **Step 4: Create Theme.swift**

Create `bitLost/bitLost/Theme.swift`:

```swift
import SwiftUI

enum Theme {
    // MARK: – Colors (strictly two)
    static let chartreuse = Color("NeonChartreuse")
    static let mocha = Color("DeepMocha")

    // MARK: – Fonts
    static func ojuju(_ size: CGFloat) -> Font {
        .custom("Ojuju-Bold", size: size)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let name = weight == .bold ? "IBMPlexMono-Bold" : "IBMPlexMono-Regular"
        return .custom(name, size: size)
    }

    // MARK: – Layout
    static let cornerRadius: CGFloat = 24
    static let mapMinHeightFraction: CGFloat = 0.33
    static let menuBarHeight: CGFloat = 56
}
```

- [ ] **Step 5: Add icon SVGs to asset catalog**

Copy each SVG from `design/icons/` into its own imageset folder under `bitLost/bitLost/Assets.xcassets/Icons/`. For each icon, create a `Contents.json` that references the SVG as a "Universal" single-scale asset. Also add the logo SVG.

Example `bitLost/bitLost/Assets.xcassets/Icons/icon-favorites.imageset/Contents.json`:

```json
{
  "images" : [
    {
      "filename" : "BitLost-icons_Favorites.svg",
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  },
  "properties" : {
    "preserves-vector-representation" : true,
    "template-rendering-intent" : "template"
  }
}
```

Set `template-rendering-intent` to `"template"` for menu icons (favorites, list, user) so SwiftUI can recolor them with `.foregroundStyle()`. Set it to `"original"` for the logo.

Repeat for: `icon-list`, `icon-user`, `icon-beer`, `icon-parking`, `icon-toilet`, `icon-water`, `logo`.

- [ ] **Step 6: Build and verify**

Run: `xcodebuild -project bitLost/bitLost.xcodeproj -scheme bitLost -destination 'platform=iOS Simulator,name=iPhone 16' build`

Expected: BUILD SUCCEEDED. Fonts load (verify in a temporary Text view), colors resolve, icons render.

- [ ] **Step 7: Commit**

```bash
git add bitLost/bitLost/Theme.swift bitLost/bitLost/Info.plist bitLost/bitLost/Resources/ bitLost/bitLost/Assets.xcassets/
git commit -m "feat: add design system — fonts, colors, icons, and Theme.swift"
```

---

## Task 1: Data Models — Block, Climb, AmenityPin

**Files:**
- Create: `bitLost/bitLost/Models/Block.swift`
- Create: `bitLost/bitLost/Models/Climb.swift`
- Create: `bitLost/bitLost/Models/AmenityPin.swift`
- Create: `bitLost/bitLost/Models/AmenityStore.swift`
- Modify: `bitLost/bitLost/SeedData.swift`
- Delete: `bitLost/bitLost/Pin.swift` (replaced by Block)
- Delete: `bitLost/bitLost/ContentView.swift` (replaced by MainScreen)
- Modify: `bitLost/bitLost/bitLostApp.swift`

- [ ] **Step 1: Create Block model**

Create `bitLost/bitLost/Models/Block.swift`:

```swift
import Foundation
import SwiftData

@Model
final class Block {
    @Attribute(.unique) var id: UUID
    var number: String
    var name: String?
    var latitude: Double
    var longitude: Double
    @Relationship(deleteRule: .cascade, inverse: \Climb.block)
    var climbs: [Climb] = []

    init(id: UUID = UUID(), number: String, name: String? = nil, latitude: Double, longitude: Double) {
        self.id = id
        self.number = number
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
    }
}
```

- [ ] **Step 2: Create Climb model**

Create `bitLost/bitLost/Models/Climb.swift`:

```swift
import Foundation
import SwiftData

@Model
final class Climb {
    @Attribute(.unique) var id: UUID
    var name: String
    var grade: String
    var isFavorite: Bool
    var block: Block?

    /// Convenience accessor for display
    var blockNumber: String {
        block?.number ?? "–"
    }

    init(id: UUID = UUID(), name: String, grade: String, isFavorite: Bool = false) {
        self.id = id
        self.name = name
        self.grade = grade
        self.isFavorite = isFavorite
    }
}
```

- [ ] **Step 3: Create AmenityPin and AmenityStore**

Create `bitLost/bitLost/Models/AmenityPin.swift`:

```swift
import Foundation
import CoreLocation

enum AmenityType: String, CaseIterable {
    case toilet
    case parking
    case bar
    case water

    var iconName: String {
        switch self {
        case .toilet:  return "icon-toilet"
        case .parking: return "icon-parking"
        case .bar:     return "icon-beer"
        case .water:   return "icon-water"
        }
    }
}

struct AmenityPin: Identifiable {
    let id = UUID()
    let type: AmenityType
    let name: String
    let coordinate: CLLocationCoordinate2D
    let keywords: [String]
}
```

Create `bitLost/bitLost/Models/AmenityStore.swift`:

```swift
import Foundation
import CoreLocation

struct AmenityStore {
    static let amenities: [AmenityPin] = [
        AmenityPin(
            type: .toilet,
            name: "Toilet",
            coordinate: CLLocationCoordinate2D(latitude: 46.430771, longitude: 8.845493),
            keywords: ["toilet", "toilets", "wc", "bathroom", "restroom", "restrooms", "public toilet", "public toilets", "loo", "lavatory", "urinal", "mens toilet", "womens toilet", "unisex toilet", "accessible toilet", "disabled toilet", "baby change", "changing table", "pee", "piss", "shit", "dump", "take a piss", "take a shit", "toilet near", "wc near", "restroom near", "bathroom near", "where is toilet", "need toilet"]
        ),
        AmenityPin(
            type: .parking,
            name: "Parking 1",
            coordinate: CLLocationCoordinate2D(latitude: 46.430817, longitude: 8.845644),
            keywords: ["parking", "park", "parking spot", "parking spots", "car park", "parking lot", "park here", "leave car", "car spot", "street parking", "free parking", "paid parking", "parking near", "where to park", "park car", "parking garage", "underground parking", "outdoor parking", "visitor parking", "public parking", "private parking", "overnight parking", "van parking", "camper parking", "big car parking", "easy parking", "parking space", "empty parking"]
        ),
        AmenityPin(
            type: .parking,
            name: "Parking 2",
            coordinate: CLLocationCoordinate2D(latitude: 46.432434, longitude: 8.848264),
            keywords: ["parking", "park", "parking spot", "parking spots", "car park", "parking lot", "park here", "leave car", "car spot", "street parking", "free parking", "paid parking", "parking near", "where to park", "park car", "parking garage", "underground parking", "outdoor parking", "visitor parking", "public parking", "private parking", "overnight parking", "van parking", "camper parking", "big car parking", "easy parking", "parking space", "empty parking"]
        ),
        AmenityPin(
            type: .bar,
            name: "Bar",
            coordinate: CLLocationCoordinate2D(latitude: 46.424064, longitude: 8.844438),
            keywords: ["bar", "bars", "pub", "pubs", "drinks", "drink", "beer", "beers", "alcohol", "get a beer", "grab a drink", "bar near", "pub near", "drinks near", "bar open", "late bar", "cocktail", "cocktails", "wine bar", "taproom", "brewery", "nightclub", "lounge", "cheap bar", "good bar", "decent bar", "open bar", "closed bar", "busy bar", "quiet bar"]
        ),
        AmenityPin(
            type: .water,
            name: "Water",
            coordinate: CLLocationCoordinate2D(latitude: 46.424321, longitude: 8.844384),
            keywords: ["water", "drinking water", "drink water", "refill", "refill bottle", "refill station", "water fountain", "fountains", "fountain", "tap water", "tap", "potable water", "clean water", "safe water", "fresh water", "water near", "refill near", "bottle refill", "fill bottle", "public fountain", "spring water", "spring", "river water", "lake water", "stream", "aqua"]
        ),
    ]

    /// Returns amenity pins matching any keyword in the query string
    static func search(query: String) -> [AmenityPin] {
        let lowered = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !lowered.isEmpty else { return [] }
        return amenities.filter { pin in
            pin.keywords.contains { keyword in
                keyword.contains(lowered) || lowered.contains(keyword)
            }
        }
    }
}
```

- [ ] **Step 4: Replace SeedData with Block/Climb seed data**

Replace `bitLost/bitLost/SeedData.swift` entirely:

```swift
import Foundation
import SwiftData

struct SeedData {
    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<Block>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        // Seed blocks with sample climbs
        let blocks: [(number: String, name: String?, lat: Double, lon: Double, climbs: [(String, String)])] = [
            ("01", nil, 46.4530, 8.8120, [
                ("The Aviator", "7b"),
                ("Moonwalk", "6c"),
                ("Silent Runner", "7a+"),
            ]),
            ("02", nil, 46.4540, 8.8135, [
                ("Bella Luna", "7a"),
                ("Dark Star", "6b+"),
            ]),
            ("03", nil, 46.4550, 8.8110, [
                ("Freak Brothers", "7a+"),
                ("Big Paw", "7c"),
                ("Coffee and Cigarettes", "7a"),
            ]),
            ("04", nil, 46.4525, 8.8155, [
                ("Deliverance", "7c+"),
                ("Frontline", "7b"),
            ]),
            ("05", nil, 46.4560, 8.8125, [
                ("Miss Schweiz", "7a+"),
                ("Sugar Ray", "6c+"),
            ]),
            ("06", nil, 46.4535, 8.8100, [
                ("Ghost Rider", "8a"),
                ("Nano", "7b+"),
                ("Crossfire", "6b"),
            ]),
            ("07", nil, 46.4545, 8.8170, [
                ("Bad Boy", "7c"),
                ("Diesel Power", "7b"),
            ]),
            ("08", "Sotto Fico", 46.4520, 8.8140, [
                ("Dreamtime", "8b"),
                ("The Dagger", "7a"),
                ("Pinnacle", "6c"),
                ("Zenith", "7b+"),
            ]),
            ("09", nil, 46.4555, 8.8090, [
                ("Crystal", "6a+"),
                ("Fireball", "7a"),
            ]),
            ("10", nil, 46.4570, 8.8145, [
                ("Godzilla", "7c+"),
                ("Jet Stream", "7b"),
                ("Laser Beam", "6c+"),
            ]),
            ("11", nil, 46.4515, 8.8115, [
                ("Karma", "8a+"),
                ("Lucky Strike", "7a"),
            ]),
            ("12", nil, 46.4548, 8.8160, [
                ("Nirvana", "7c"),
                ("Oxygen", "6b+"),
                ("Painkiller", "7b"),
                ("Quicksilver", "7a+"),
            ]),
        ]

        for data in blocks {
            let block = Block(number: data.number, name: data.name, latitude: data.lat, longitude: data.lon)
            context.insert(block)

            for (climbName, grade) in data.climbs {
                let climb = Climb(name: climbName, grade: grade)
                climb.block = block
                context.insert(climb)
            }
        }

        try? context.save()
    }
}
```

- [ ] **Step 5: Update bitLostApp.swift**

Replace `bitLost/bitLost/bitLostApp.swift`:

```swift
import SwiftUI
import SwiftData

@main
struct bitLostApp: App {
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([Block.self, Climb.self])
        let configuration = ModelConfiguration(schema: schema)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
        SeedData.seedIfNeeded(context: modelContainer.mainContext)
    }

    var body: some Scene {
        WindowGroup {
            MainScreen()
        }
        .modelContainer(modelContainer)
    }
}
```

- [ ] **Step 6: Delete old files (Pin.swift and ContentView.swift)**

```bash
git rm bitLost/bitLost/Pin.swift
git rm bitLost/bitLost/ContentView.swift
```

- [ ] **Step 7: Build and verify**

Run: `xcodebuild -project bitLost/bitLost.xcodeproj -scheme bitLost -destination 'platform=iOS Simulator,name=iPhone 16' build`

Expected: BUILD SUCCEEDED (will fail on missing MainScreen — that's expected, create a stub if needed to verify models compile).

- [ ] **Step 8: Commit**

```bash
git add -A
git commit -m "feat: add Block, Climb, AmenityPin models and seed data"
```

---

## Task 2: App State Management

**Files:**
- Create: `bitLost/bitLost/AppState.swift`

- [ ] **Step 1: Create AppState**

Create `bitLost/bitLost/AppState.swift`:

```swift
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
    // Bottom sheet
    var sheetState: SheetState = .collapsed
    var activeTab: TabSelection? = nil

    // Map
    var mapLayer: MapLayer = .base

    // Search
    var searchQuery: String = ""
    var isSearchActive: Bool = false
    var matchedAmenities: [AmenityPin] = []

    // Selection mode
    var selectedClimb: Climb? = nil
    var isSelectionActive: Bool { selectedClimb != nil }

    // Sort
    var sortOrder: ClimbSortOrder = .alphabetical

    // MARK: – Actions

    func revealMenu() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            sheetState = .menu
        }
    }

    func collapse() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            sheetState = .collapsed
            activeTab = nil
        }
    }

    func selectTab(_ tab: TabSelection) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            if activeTab == tab {
                // Toggle off — back to menu
                activeTab = nil
                sheetState = .menu
            } else {
                activeTab = tab
                sheetState = .listOpen
            }
        }
    }

    func selectClimb(_ climb: Climb) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            selectedClimb = climb
            sheetState = .collapsed
            activeTab = nil
        }
    }

    func dismissSelection() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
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
```

- [ ] **Step 2: Build and verify**

Verify the file compiles. No UI yet — this is the state backbone.

- [ ] **Step 3: Commit**

```bash
git add bitLost/bitLost/AppState.swift
git commit -m "feat: add AppState observable with sheet, tab, search, and selection state"
```

---

## Task 3: Splash Screen

**Files:**
- Create: `bitLost/bitLost/Screens/SplashScreen.swift`

- [ ] **Step 1: Create SplashScreen**

Create `bitLost/bitLost/Screens/SplashScreen.swift`:

```swift
import SwiftUI

struct SplashScreen: View {
    @State private var isFinished = false

    var body: some View {
        if isFinished {
            MainScreen()
        } else {
            ZStack {
                Theme.chartreuse
                    .ignoresSafeArea()

                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .padding(.horizontal, 40)
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    withAnimation {
                        isFinished = true
                    }
                }
            }
        }
    }
}
```

- [ ] **Step 2: Update bitLostApp.swift to use SplashScreen**

In `bitLost/bitLost/bitLostApp.swift`, change `MainScreen()` to `SplashScreen()`:

```swift
var body: some Scene {
    WindowGroup {
        SplashScreen()
    }
    .modelContainer(modelContainer)
}
```

- [ ] **Step 3: Build and verify**

Run in simulator. Expected: chartreuse screen with logo for 3 seconds, then transitions.

- [ ] **Step 4: Commit**

```bash
git add bitLost/bitLost/Screens/SplashScreen.swift bitLost/bitLost/bitLostApp.swift
git commit -m "feat: add splash screen with 3-second logo display"
```

---

## Task 4: Main Screen Shell + Bottom Sheet

This is the core interaction — the most important task in the entire plan.

**Files:**
- Create: `bitLost/bitLost/Screens/MainScreen.swift`
- Create: `bitLost/bitLost/Components/BottomSheet.swift`
- Create: `bitLost/bitLost/Components/ChevronHint.swift`

- [ ] **Step 1: Create ChevronHint**

Create `bitLost/bitLost/Components/ChevronHint.swift`:

```swift
import SwiftUI

struct ChevronHint: View {
    let pointsUp: Bool

    var body: some View {
        Image(systemName: pointsUp ? "chevron.compact.up" : "chevron.compact.down")
            .font(.system(size: 28, weight: .bold))
            .foregroundStyle(Theme.chartreuse)
            .frame(width: 44, height: 28)
            .contentShape(Rectangle())
    }
}
```

- [ ] **Step 2: Create BottomSheet**

Create `bitLost/bitLost/Components/BottomSheet.swift`:

```swift
import SwiftUI

struct BottomSheet<Content: View>: View {
    @Bindable var appState: AppState
    let content: () -> Content

    @State private var dragOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height
            let sheetHeight = calculateSheetHeight(screenHeight: screenHeight)

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 0) {
                    // Chevron handle
                    ChevronHint(pointsUp: appState.sheetState == .collapsed)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .onTapGesture {
                            if appState.sheetState == .collapsed {
                                appState.revealMenu()
                            } else {
                                appState.collapse()
                            }
                        }

                    // Sheet content (menu bar + tab content)
                    if appState.sheetState != .collapsed {
                        content()
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .frame(height: sheetHeight)
                .offset(y: dragOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            dragOffset = value.translation.height
                        }
                        .onEnded { value in
                            handleDragEnd(translation: value.translation.height, velocity: value.predictedEndTranslation.height)
                        }
                )
            }
        }
    }

    private func calculateSheetHeight(screenHeight: CGFloat) -> CGFloat {
        switch appState.sheetState {
        case .collapsed:
            return 44 // Just the chevron
        case .menu:
            return 44 + Theme.menuBarHeight // Chevron + menu bar
        case .listOpen:
            return screenHeight * (1 - Theme.mapMinHeightFraction) // Up to 67%
        }
    }

    private func handleDragEnd(translation: CGFloat, velocity: CGFloat) {
        let threshold: CGFloat = 80

        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            dragOffset = 0

            if translation > threshold || velocity > 500 {
                // Dragged down
                switch appState.sheetState {
                case .listOpen:
                    appState.activeTab = nil
                    appState.sheetState = .menu
                case .menu:
                    appState.collapse()
                case .collapsed:
                    break
                }
            } else if translation < -threshold || velocity < -500 {
                // Dragged up
                switch appState.sheetState {
                case .collapsed:
                    appState.revealMenu()
                case .menu, .listOpen:
                    break
                }
            }
        }
    }
}
```

- [ ] **Step 3: Create MainScreen**

Create `bitLost/bitLost/Screens/MainScreen.swift`:

```swift
import SwiftUI
import SwiftData

struct MainScreen: View {
    @State private var appState = AppState()
    @Query var blocks: [Block]

    var body: some View {
        ZStack {
            // Layer 0: Chartreuse background
            Theme.chartreuse
                .ignoresSafeArea()

            // Layer 1 + 2 + 3: Map + Bottom Sheet + Search
            VStack(spacing: 0) {
                // Map card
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

                    // Search bar overlay (Task 7)
                }

                // Bottom sheet
                BottomSheet(appState: appState) {
                    VStack(spacing: 0) {
                        MenuBar(appState: appState)

                        // Tab content
                        if let tab = appState.activeTab {
                            tabContent(for: tab)
                        }
                    }
                }
            }

            // Layer 3: Selection bar overlay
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
```

- [ ] **Step 4: Create stub views so it compiles**

Create minimal stubs for views that don't exist yet. These will be replaced in later tasks:

Create `bitLost/bitLost/Components/MenuBar.swift`:
```swift
import SwiftUI

struct MenuBar: View {
    @Bindable var appState: AppState
    var body: some View {
        Text("Menu Bar — Task 5")
            .frame(height: Theme.menuBarHeight)
            .frame(maxWidth: .infinity)
            .background(Theme.chartreuse)
    }
}
```

Create `bitLost/bitLost/Components/SelectionBar.swift`:
```swift
import SwiftUI

struct SelectionBar: View {
    @Bindable var appState: AppState
    var body: some View {
        Text("Selection — Task 8")
            .frame(height: 56)
            .frame(maxWidth: .infinity)
            .background(Theme.mocha)
    }
}
```

Create `bitLost/bitLost/Screens/FavoritesListView.swift`:
```swift
import SwiftUI

struct FavoritesListView: View {
    @Bindable var appState: AppState
    var body: some View {
        Text("Favorites — Task 6")
    }
}
```

Create `bitLost/bitLost/Screens/AllClimbsListView.swift`:
```swift
import SwiftUI

struct AllClimbsListView: View {
    @Bindable var appState: AppState
    var body: some View {
        Text("All Climbs — Task 6")
    }
}
```

Create `bitLost/bitLost/Screens/UserPlaceholderView.swift`:
```swift
import SwiftUI

struct UserPlaceholderView: View {
    var body: some View {
        Text("Nothing here yet. Go climb something.")
            .font(Theme.mono(16))
            .foregroundStyle(Theme.mocha)
            .padding(24)
    }
}
```

- [ ] **Step 5: Build and verify**

Run in simulator. Expected: chartreuse background with map card (rounded corners), chevron at bottom. Swipe up reveals "Menu Bar" stub. Swipe down collapses.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: add main screen shell with custom bottom sheet and drag gestures"
```

---

## Task 5: Menu Bar — Tabs + Aerial/Base Toggle

**Files:**
- Modify: `bitLost/bitLost/Components/MenuBar.swift`

- [ ] **Step 1: Implement MenuBar**

Replace `bitLost/bitLost/Components/MenuBar.swift`:

```swift
import SwiftUI

struct MenuBar: View {
    @Bindable var appState: AppState

    var body: some View {
        HStack {
            // Left: 3 icon tabs
            HStack(spacing: 16) {
                tabButton(.favorites, icon: "icon-favorites")
                tabButton(.allClimbs, icon: "icon-list")
                tabButton(.user, icon: "icon-user")
            }

            Spacer()

            // Right: Aerial/Base toggle
            mapToggle
        }
        .padding(.horizontal, 16)
        .frame(height: Theme.menuBarHeight)
        .background(Theme.chartreuse)
    }

    private func tabButton(_ tab: TabSelection, icon: String) -> some View {
        let isActive = appState.activeTab == tab

        return Button {
            appState.selectTab(tab)
        } label: {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .foregroundStyle(isActive ? Theme.chartreuse : Theme.mocha)
                .padding(10)
                .background(
                    Circle()
                        .fill(isActive ? Theme.mocha : Color.clear)
                )
        }
    }

    private var mapToggle: some View {
        HStack(spacing: 0) {
            toggleSegment("Aerial", isActive: appState.mapLayer == .aerial) {
                appState.mapLayer = .aerial
            }
            toggleSegment("Base", isActive: appState.mapLayer == .base) {
                appState.mapLayer = .base
            }
        }
        .background(
            Capsule()
                .stroke(Theme.mocha, lineWidth: 2)
        )
    }

    private func toggleSegment(_ label: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(Theme.mono(13, weight: .bold))
                .foregroundStyle(isActive ? Theme.chartreuse : Theme.mocha)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isActive ? Theme.mocha : Color.clear)
                )
        }
    }
}
```

- [ ] **Step 2: Build and verify**

Run in simulator. Expected: swipe up reveals menu bar with 3 icons on the left, Aerial/Base toggle on the right. Tap icons to toggle active state (dark pill + chartreuse icon). Tap Aerial/Base to switch.

- [ ] **Step 3: Commit**

```bash
git add bitLost/bitLost/Components/MenuBar.swift
git commit -m "feat: implement menu bar with icon tabs and aerial/base toggle"
```

---

## Task 6: Reusable Components — ClimbRow, SectionTitle

**Files:**
- Create: `bitLost/bitLost/Components/ClimbRow.swift`
- Create: `bitLost/bitLost/Components/SectionTitle.swift`

- [ ] **Step 1: Create ClimbRow**

Create `bitLost/bitLost/Components/ClimbRow.swift`:

```swift
import SwiftUI

struct ClimbRow: View {
    let climb: Climb

    var body: some View {
        HStack {
            Text(climb.name)
                .font(Theme.mono(15))
                .foregroundStyle(Theme.mocha)
                .lineLimit(1)

            Spacer()

            Text(climb.grade)
                .font(Theme.mono(15))
                .foregroundStyle(Theme.mocha)
                .frame(width: 40, alignment: .trailing)

            Text(climb.blockNumber)
                .font(Theme.mono(15, weight: .bold))
                .foregroundStyle(Theme.mocha)
                .frame(width: 32, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Theme.chartreuse)
    }
}
```

- [ ] **Step 2: Create SectionTitle**

Create `bitLost/bitLost/Components/SectionTitle.swift`:

```swift
import SwiftUI

struct SectionTitle: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(Theme.ojuju(22))
                .foregroundStyle(Theme.mocha)
                .textCase(.uppercase)

            Rectangle()
                .fill(Theme.chartreuse)
                .frame(height: 3)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Theme.chartreuse)
    }
}
```

Wait — the section title has a chartreuse underline on a chartreuse background. Looking at the mockup again: the title area background is chartreuse, and the underline is a **mocha** border line that separates the title from the list. Let me fix:

```swift
import SwiftUI

struct SectionTitle: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(Theme.ojuju(22))
                .foregroundStyle(Theme.mocha)
                .textCase(.uppercase)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)

            Divider()
                .frame(height: 2)
                .overlay(Theme.mocha)
        }
        .background(Theme.chartreuse)
    }
}
```

- [ ] **Step 3: Build and verify**

Verify both components compile.

- [ ] **Step 4: Commit**

```bash
git add bitLost/bitLost/Components/ClimbRow.swift bitLost/bitLost/Components/SectionTitle.swift
git commit -m "feat: add ClimbRow and SectionTitle reusable components"
```

---

## Task 7: Favorites List + All Climbs List + User Placeholder

**Files:**
- Modify: `bitLost/bitLost/Screens/FavoritesListView.swift`
- Modify: `bitLost/bitLost/Screens/AllClimbsListView.swift`
- Modify: `bitLost/bitLost/Screens/UserPlaceholderView.swift`

- [ ] **Step 1: Implement FavoritesListView**

Replace `bitLost/bitLost/Screens/FavoritesListView.swift`:

```swift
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
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(favorites) { climb in
                            ClimbRow(climb: climb)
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

                            Divider()
                                .overlay(Theme.mocha.opacity(0.3))
                        }
                    }
                }
            }
        }
        .background(Theme.chartreuse)
    }
}
```

**Note:** SwiftUI's `.swipeActions` only works inside a `List`, not `LazyVStack`. Use a `List` instead for swipe support:

```swift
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
```

- [ ] **Step 2: Implement AllClimbsListView**

Replace `bitLost/bitLost/Screens/AllClimbsListView.swift`:

```swift
import SwiftUI
import SwiftData

struct AllClimbsListView: View {
    @Bindable var appState: AppState
    @Query var allClimbs: [Climb]

    var sortedClimbs: [Climb] {
        switch appState.sortOrder {
        case .alphabetical:
            return allClimbs.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .gradeAscending:
            return allClimbs.sorted { $0.grade.localizedCompare($1.grade) == .orderedAscending }
        case .gradeDescending:
            return allClimbs.sorted { $0.grade.localizedCompare($1.grade) == .orderedDescending }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "All the Bitstemmie")

            // Sort controls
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
            .background(Theme.chartreuse)

            // Climb list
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
```

- [ ] **Step 3: Finalize UserPlaceholderView**

Replace `bitLost/bitLost/Screens/UserPlaceholderView.swift`:

```swift
import SwiftUI

struct UserPlaceholderView: View {
    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "You")

            VStack(spacing: 16) {
                Spacer()

                Image("icon-user")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .foregroundStyle(Theme.mocha.opacity(0.3))

                Text("Nothing here yet. Go climb something.")
                    .font(Theme.mono(16))
                    .foregroundStyle(Theme.mocha)
                    .multilineTextAlignment(.center)

                Spacer()
            }
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.chartreuse)
    }
}
```

- [ ] **Step 4: Build and verify**

Run in simulator. Expected: swipe up → menu bar → tap Favorites/All/User tabs to see each view. Favorites is empty. All shows seed data. User shows placeholder text. Sort buttons work. Swipe gestures on rows work.

- [ ] **Step 5: Commit**

```bash
git add bitLost/bitLost/Screens/
git commit -m "feat: implement favorites list, all climbs list with sort, and user placeholder"
```

---

## Task 8: Search Bar

**Files:**
- Create: `bitLost/bitLost/Components/SearchBar.swift`
- Modify: `bitLost/bitLost/Screens/MainScreen.swift`

- [ ] **Step 1: Create SearchBar**

Create `bitLost/bitLost/Components/SearchBar.swift`:

```swift
import SwiftUI

struct SearchBar: View {
    @Bindable var appState: AppState
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            TextField("Search", text: Binding(
                get: { appState.searchQuery },
                set: { appState.updateSearch($0) }
            ))
            .font(Theme.mono(15))
            .foregroundStyle(Theme.mocha)
            .focused($isFocused)
            .onTapGesture {
                appState.isSearchActive = true
            }

            if !appState.searchQuery.isEmpty {
                Button {
                    appState.clearSearch()
                    isFocused = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.mocha.opacity(0.6))
                }
            } else {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.mocha.opacity(0.6))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }
}
```

- [ ] **Step 2: Add SearchBar to MainScreen**

In `bitLost/bitLost/Screens/MainScreen.swift`, replace the `// Search bar overlay (Task 7)` comment:

```swift
// Search bar overlay
SearchBar(appState: appState)
```

- [ ] **Step 3: Build and verify**

Run in simulator. Expected: frosted glass search bar at top of map. Type "toilet" → no visible change yet (amenity pins will appear in Task 9 when map is updated). Type "xyz" → no matches. Clear button works.

- [ ] **Step 4: Commit**

```bash
git add bitLost/bitLost/Components/SearchBar.swift bitLost/bitLost/Screens/MainScreen.swift
git commit -m "feat: add glassmorphic search bar with keyword matching"
```

---

## Task 9: Selection Bar

**Files:**
- Modify: `bitLost/bitLost/Components/SelectionBar.swift`

- [ ] **Step 1: Implement SelectionBar**

Replace `bitLost/bitLost/Components/SelectionBar.swift`:

```swift
import SwiftUI

struct SelectionBar: View {
    @Bindable var appState: AppState
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        if let climb = appState.selectedClimb {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(climb.name)
                        .font(Theme.mono(16, weight: .bold))
                        .foregroundStyle(Theme.chartreuse)

                    HStack(spacing: 8) {
                        Text(climb.grade)
                            .font(Theme.mono(13))
                            .foregroundStyle(Theme.chartreuse.opacity(0.8))
                        Text("Block \(climb.blockNumber)")
                            .font(Theme.mono(13, weight: .bold))
                            .foregroundStyle(Theme.chartreuse.opacity(0.8))
                    }
                }

                Spacer()

                Button {
                    appState.dismissSelection()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.chartreuse)
                        .frame(width: 32, height: 32)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Theme.mocha)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
            .offset(y: max(0, dragOffset))
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation.height
                    }
                    .onEnded { value in
                        if value.translation.height > 60 {
                            appState.dismissSelection()
                        }
                        withAnimation {
                            dragOffset = 0
                        }
                    }
            )
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}
```

- [ ] **Step 2: Build and verify**

Run in simulator. Navigate to All Climbs → tap a climb. Expected: list dismisses, selection bar appears at bottom with climb info and X button. Tap X or swipe down to dismiss.

- [ ] **Step 3: Commit**

```bash
git add bitLost/bitLost/Components/SelectionBar.swift
git commit -m "feat: implement selection bar with dismiss gestures"
```

---

## Task 10: Map — Block Pins with Clustering + Amenity Pins + Selection

This replaces the existing SwisstopoMapView with full pin support.

**Files:**
- Create: `bitLost/bitLost/Map/BlockAnnotation.swift`
- Create: `bitLost/bitLost/Map/BlockAnnotationView.swift`
- Create: `bitLost/bitLost/Map/AmenityAnnotationView.swift`
- Modify: `bitLost/bitLost/SwisstopoMapView.swift` → move to `bitLost/bitLost/Map/SwisstopoMapView.swift`

- [ ] **Step 1: Create BlockAnnotation**

Create `bitLost/bitLost/Map/BlockAnnotation.swift`:

```swift
import MapKit

class BlockAnnotation: MKPointAnnotation {
    var blockId: UUID?
    var blockNumber: String = ""
}

class AmenityAnnotation: MKPointAnnotation {
    var amenityType: AmenityType = .water
}
```

- [ ] **Step 2: Create BlockAnnotationView**

Create `bitLost/bitLost/Map/BlockAnnotationView.swift`:

```swift
import MapKit
import UIKit

class BlockAnnotationView: MKAnnotationView {
    static let reuseIdentifier = "BlockPin"

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        clusteringIdentifier = "block-cluster"
        collisionMode = .circle
        displayPriority = .defaultHigh
        frame = CGRect(x: 0, y: 0, width: 24, height: 24)
        backgroundColor = .clear
        image = Self.starImage(size: 24)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    /// Draws a 4-pointed star in chartreuse with mocha stroke
    static func starImage(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { ctx in
            let center = CGPoint(x: size / 2, y: size / 2)
            let outerRadius = size / 2
            let innerRadius = size / 5
            let points = 4

            let path = UIBezierPath()
            for i in 0..<(points * 2) {
                let radius = i.isMultiple(of: 2) ? outerRadius : innerRadius
                let angle = (CGFloat(i) * .pi / CGFloat(points)) - (.pi / 2)
                let point = CGPoint(
                    x: center.x + radius * cos(angle),
                    y: center.y + radius * sin(angle)
                )
                if i == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
            path.close()

            UIColor(red: 0.886, green: 0.949, blue: 0.047, alpha: 1).setFill()
            UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1).setStroke()
            path.lineWidth = 1.5
            path.fill()
            path.stroke()
        }
    }
}
```

- [ ] **Step 3: Create AmenityAnnotationView**

Create `bitLost/bitLost/Map/AmenityAnnotationView.swift`:

```swift
import MapKit
import UIKit

class AmenityAnnotationView: MKAnnotationView {
    static let reuseIdentifier = "AmenityPin"

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        displayPriority = .required
        frame = CGRect(x: 0, y: 0, width: 36, height: 36)
        backgroundColor = .clear
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    func configure(for type: AmenityType) {
        image = UIImage(named: type.iconName)?
            .withRenderingMode(.alwaysTemplate)
            .withTintColor(UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1))
    }
}
```

- [ ] **Step 4: Rewrite SwisstopoMapView**

Move and replace `bitLost/bitLost/SwisstopoMapView.swift` → `bitLost/bitLost/Map/SwisstopoMapView.swift`:

```swift
import SwiftUI
import MapKit

struct SwisstopoMapView: UIViewRepresentable {
    var blocks: [Block]
    var amenities: [AmenityPin]
    var selectedClimb: Climb?
    var layer: MapLayer

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator

        // Register annotation views
        mapView.register(BlockAnnotationView.self, forAnnotationViewWithReuseIdentifier: BlockAnnotationView.reuseIdentifier)
        mapView.register(AmenityAnnotationView.self, forAnnotationViewWithReuseIdentifier: AmenityAnnotationView.reuseIdentifier)

        // Add swisstopo tiles
        context.coordinator.currentLayerId = layer.rawValue
        addTileOverlay(to: mapView, layerId: layer.rawValue)

        // Center on Chironico
        let chironico = CLLocationCoordinate2D(latitude: 46.4544, longitude: 8.8147)
        let region = MKCoordinateRegion(center: chironico, latitudinalMeters: 3000, longitudinalMeters: 3000)
        mapView.setRegion(region, animated: false)

        // Camera constraints
        let boundaryRegion = MKCoordinateRegion(center: chironico, latitudinalMeters: 4000, longitudinalMeters: 4000)
        mapView.setCameraBoundary(MKMapView.CameraBoundary(coordinateRegion: boundaryRegion), animated: false)
        mapView.setCameraZoomRange(MKMapView.CameraZoomRange(minCenterCoordinateDistance: 200, maxCenterCoordinateDistance: 8000), animated: false)

        return mapView
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {
        // Swap tile overlay if layer changed
        if context.coordinator.currentLayerId != layer.rawValue {
            uiView.removeOverlays(uiView.overlays.filter { $0 is MKTileOverlay })
            addTileOverlay(to: uiView, layerId: layer.rawValue)
            context.coordinator.currentLayerId = layer.rawValue
        }

        // Sync block annotations
        let existingBlocks = uiView.annotations.compactMap { $0 as? BlockAnnotation }
        let existingBlockIds = Set(existingBlocks.compactMap { $0.blockId })

        let targetBlocks: [Block]
        if let selected = selectedClimb, let block = selected.block {
            targetBlocks = [block]
        } else {
            targetBlocks = blocks
        }
        let targetIds = Set(targetBlocks.map { $0.id })

        if existingBlockIds != targetIds {
            uiView.removeAnnotations(existingBlocks)
            for block in targetBlocks {
                let annotation = BlockAnnotation()
                annotation.blockId = block.id
                annotation.blockNumber = block.number
                annotation.title = block.name ?? "Block \(block.number)"
                annotation.coordinate = CLLocationCoordinate2D(latitude: block.latitude, longitude: block.longitude)
                uiView.addAnnotation(annotation)
            }
        }

        // Sync amenity annotations
        let existingAmenities = uiView.annotations.compactMap { $0 as? AmenityAnnotation }
        uiView.removeAnnotations(existingAmenities)
        for amenity in amenities {
            let annotation = AmenityAnnotation()
            annotation.amenityType = amenity.type
            annotation.title = amenity.name
            annotation.coordinate = amenity.coordinate
            uiView.addAnnotation(annotation)
        }

        // Zoom to selected block
        if let selected = selectedClimb, let block = selected.block {
            let region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: block.latitude, longitude: block.longitude),
                latitudinalMeters: 500,
                longitudinalMeters: 500
            )
            uiView.setRegion(region, animated: true)
        }
    }

    private func addTileOverlay(to mapView: MKMapView, layerId: String) {
        let template = "https://wmts.geo.admin.ch/1.0.0/\(layerId)/default/current/3857/{z}/{x}/{y}.jpeg"
        let overlay = MKTileOverlay(urlTemplate: template)
        overlay.canReplaceMapContent = true
        overlay.maximumZ = 18
        overlay.minimumZ = 7
        mapView.addOverlay(overlay, level: .aboveLabels)
    }

    class Coordinator: NSObject, MKMapViewDelegate {
        var currentLayerId: String = MapLayer.base.rawValue

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let tileOverlay = overlay as? MKTileOverlay {
                return MKTileOverlayRenderer(tileOverlay: tileOverlay)
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if let blockAnnotation = annotation as? BlockAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: BlockAnnotationView.reuseIdentifier, for: blockAnnotation) as? BlockAnnotationView
                return view
            }

            if let amenityAnnotation = annotation as? AmenityAnnotation {
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: AmenityAnnotationView.reuseIdentifier, for: amenityAnnotation) as? AmenityAnnotationView
                view?.configure(for: amenityAnnotation.amenityType)
                return view
            }

            // Cluster view
            if let cluster = annotation as? MKClusterAnnotation {
                let view = MKMarkerAnnotationView(annotation: cluster, reuseIdentifier: "cluster")
                let blockNumbers = cluster.memberAnnotations
                    .compactMap { ($0 as? BlockAnnotation)?.blockNumber }
                    .sorted()
                view.markerTintColor = UIColor(red: 0.212, green: 0.173, blue: 0.157, alpha: 1)
                view.titleVisibility = .visible
                if let first = blockNumbers.first, let last = blockNumbers.last, first != last {
                    view.glyphText = "\(first)-\(last)"
                }
                return view
            }

            return nil
        }

        func mapView(_ mapView: MKMapView, clusterAnnotationForMemberAnnotations memberAnnotations: [MKAnnotation]) -> MKClusterAnnotation {
            MKClusterAnnotation(memberAnnotations: memberAnnotations)
        }

        // Tap cluster → zoom in
        func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
            if let cluster = annotation as? MKClusterAnnotation {
                let region = MKCoordinateRegion(
                    center: cluster.coordinate,
                    latitudinalMeters: 500,
                    longitudinalMeters: 500
                )
                mapView.setRegion(region, animated: true)
                mapView.deselectAnnotation(cluster, animated: false)
            }
        }
    }
}
```

- [ ] **Step 5: Delete old SwisstopoMapView.swift and Pin.swift if not already removed**

```bash
git rm bitLost/bitLost/SwisstopoMapView.swift 2>/dev/null || true
git rm bitLost/bitLost/Pin.swift 2>/dev/null || true
```

- [ ] **Step 6: Build and verify**

Run in simulator. Expected: map shows 4-pointed star pins for blocks. Search "parking" → parking icon pins appear. Tap a cluster → map zooms in. Select a climb from list → map isolates that block.

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "feat: rewrite map with custom block pins, clustering, amenity pins, and selection zoom"
```

---

## Task 11: Integration Pass — Wire Everything Together

**Files:**
- Modify: `bitLost/bitLost/Screens/MainScreen.swift`
- Modify: `bitLost/bitLost/Components/BottomSheet.swift`

- [ ] **Step 1: Final MainScreen layout adjustments**

Review and adjust `MainScreen.swift` to ensure:
- Map card properly resizes when bottom sheet state changes
- Search bar z-index is above map but below bottom sheet
- Selection bar appears above everything
- Chartreuse background peeks around map corners

Update the map frame in `MainScreen.swift` to respond to sheet state:

```swift
// In MainScreen body, wrap the map in a GeometryReader-aware frame:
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
}
.frame(maxHeight: .infinity)
```

The `BottomSheet` GeometryReader will handle pushing the map up as the sheet expands.

- [ ] **Step 2: Test the full flow**

Test each screen flow in the simulator:
1. App launches → 3s splash → home map with star pins
2. Swipe up → menu bar with tabs
3. Tap Favorites → empty state message
4. Tap All → list of climbs, sort works
5. Swipe a climb in All → adds to favorites
6. Tap Favorites → shows the added climb
7. Swipe a climb in Favorites → removes it
8. Tap a climb → selection bar, map zooms to block
9. Dismiss selection → all pins return
10. Type "parking" in search → parking pins appear
11. Tap Aerial → satellite tiles
12. Tap User → sarcastic placeholder

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "feat: integration pass — wire all components into final layout"
```

---

## Task 12: Polish + Final Commit

**Files:**
- Various minor adjustments

- [ ] **Step 1: Add expanded pin tooltip**

When a user taps a block pin, show the block number in a dark bubble. In `SwisstopoMapView.Coordinator`, update the `didSelect` handler for `BlockAnnotation`:

```swift
func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
    if let cluster = annotation as? MKClusterAnnotation {
        let region = MKCoordinateRegion(
            center: cluster.coordinate,
            latitudinalMeters: 500,
            longitudinalMeters: 500
        )
        mapView.setRegion(region, animated: true)
        mapView.deselectAnnotation(cluster, animated: false)
    }

    // Block pin: callout shows block number (MapKit's default callout)
    if let block = annotation as? BlockAnnotation {
        // The title is already set to the block name/number
        // MapKit will show a callout bubble automatically
    }
}
```

For a custom mocha bubble tooltip, add `canShowCallout = true` in `BlockAnnotationView.init` and style the callout:

```swift
// In BlockAnnotationView init, add:
canShowCallout = true
```

- [ ] **Step 2: Ensure swisstopo attribution**

Add swisstopo copyright to the map view. In `MainScreen`, overlay a small attribution label at the bottom-right of the map card:

```swift
// Inside the map ZStack, add:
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
```

- [ ] **Step 3: Final build and run**

Run: `xcodebuild -project bitLost/bitLost.xcodeproj -scheme bitLost -destination 'platform=iOS Simulator,name=iPhone 16' build`

Expected: BUILD SUCCEEDED. Full app flow works.

- [ ] **Step 4: Commit and push**

```bash
git add -A
git commit -m "feat: polish — pin tooltips, swisstopo attribution, final adjustments"
git push origin design-assets
```

---

## Summary

| Task | What it builds | Estimated time |
|------|---------------|----------------|
| 0 | Fonts, colors, icons, Theme.swift | 20 min |
| 1 | Block, Climb, AmenityPin models + seed data | 15 min |
| 2 | AppState observable | 10 min |
| 3 | Splash screen | 10 min |
| 4 | Main screen shell + bottom sheet (core interaction) | 30 min |
| 5 | Menu bar with tabs + toggle | 15 min |
| 6 | ClimbRow + SectionTitle components | 10 min |
| 7 | Favorites list + All climbs list + User placeholder | 25 min |
| 8 | Glassmorphic search bar | 10 min |
| 9 | Selection bar | 10 min |
| 10 | Map rewrite — custom pins, clustering, amenities, selection | 30 min |
| 11 | Integration pass | 15 min |
| 12 | Polish + attribution | 10 min |
| **Total** | | **~3.5 hours** |
