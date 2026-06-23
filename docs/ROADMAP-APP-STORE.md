# BitLost — App Store Launch Roadmap

## Current Status

Giorgio completed the PoC (US-001 through US-005): swisstopo map tiles, pin display, layer switching. The full UI implementation (Phase 1) has now been built on top of that foundation.

---

## Phase 1: Complete UI Implementation [DONE]

All 13 tasks from the implementation plan have been implemented:

- [x] Task 0: Design system — Theme.swift, fonts (Ojuju, IBM Plex Mono), colors (#e2f20c, #362c28), icon assets
- [x] Task 1: Data models — Block, Climb, AmenityPin replacing simple Pin model
- [x] Task 2: App state — AppState observable with sheet, tab, search, selection state
- [x] Task 3: Splash screen — 3-second logo display on chartreuse background
- [x] Task 4: Main screen shell + custom bottom sheet with drag gestures
- [x] Task 5: Menu bar — icon tabs (Favorites, All, User) + Aerial/Base toggle
- [x] Task 6: Reusable components — ClimbRow, SectionTitle
- [x] Task 7: List views — Favorites (with swipe-to-remove), All Climbs (with sort + swipe-to-add), User placeholder
- [x] Task 8: Glassmorphic search bar with amenity keyword matching
- [x] Task 9: Selection bar with dismiss gestures
- [x] Task 10: Map rewrite — custom 4-pointed star pins, clustering, amenity pins, selection zoom
- [x] Task 11: Integration — all components wired together
- [x] Task 12: Polish — pin tooltips, swisstopo attribution

**Next step:** Open the project in Xcode and build to verify everything compiles and works in the simulator.

---

## Phase 2: Data & Content [TODO]

- [ ] Import the full climb dataset (1942 climbs from `design/data/chironico_thecrag_numbered.csv`)
  - Replace seed data with real CSV parsing or bundled JSON
  - Manfredi needs to finalize the CSV reconciliation first
- [ ] Verify all block coordinates place pins correctly on the swisstopo map
- [ ] Test with 2000+ items to ensure lazy loading performs well

---

## Phase 3: Testing & Quality [TODO]

- [ ] Manual testing of all 12 screen flows in simulator
- [ ] Test on multiple iPhone sizes (SE, 15, 16 Pro Max)
- [ ] Add basic unit tests for AmenityStore.search() keyword matching
- [ ] Add UI tests for critical flows (splash → map → menu → list → select)
- [ ] Performance profiling with full dataset (2000+ climbs in list)
- [ ] Memory profiling (map tile loading, annotation recycling)

---

## Phase 4: App Store Preparation [TODO]

### 4a. App Identity & Legal
- [ ] Choose final Bundle ID (currently `com.bitlost.app`)
- [ ] Create Apple Developer account (if not done)
- [ ] Write Privacy Policy (required by App Store)
  - App collects: no user data, no analytics, no tracking
  - App uses: device location (optional, for map centering)
  - Host on a simple web page or GitHub Pages
- [ ] Add Privacy Policy URL to App Store Connect
- [ ] Set up App Store Connect listing

### 4b. App Icon
- [ ] Generate app icon from `design/BitLost_logo-01_MC_260414.svg`
  - Need 1024x1024 App Store icon
  - Xcode auto-generates other sizes from the single 1024px asset
- [ ] Verify icon looks good on light/dark home screens

### 4c. Screenshots & Metadata
- [ ] Capture App Store screenshots (required sizes):
  - 6.7" display (iPhone 15 Pro Max): 1290 x 2796
  - 6.1" display (iPhone 15 Pro): 1179 x 2556
  - Optional: 5.5" (iPhone 8 Plus), iPad Pro
- [ ] Minimum 3 screenshots per device size
- [ ] Write App Store description (short + full)
- [ ] Set keywords for App Store search
- [ ] Set age rating (likely 4+, no objectionable content)
- [ ] Set app category (Travel or Sports)
- [ ] Write "What's New" text for v1.0

### 4d. Build & Submit
- [ ] Set up code signing (automatic or manual)
- [ ] Archive release build
- [ ] Upload to App Store Connect via Xcode
- [ ] Submit for review
- [ ] Respond to any review feedback

---

## Phase 5: Optional Pre-Launch Polish [NICE TO HAVE]

- [ ] Haptic feedback on interactions (pin tap, tab switch, selection)
- [ ] Refine bottom sheet spring animations
- [ ] Dark mode support (if desired — currently strict 2-color system)
- [ ] Accessibility labels for VoiceOver
- [ ] Localization (German? Italian? French?)
- [ ] TestFlight beta with climbing friends before public release

---

## Architecture Summary (Post Phase 1)

```
bitLost/bitLost/
├── bitLostApp.swift          — Entry point, SwiftData container, splash gate
├── Theme.swift               — Colors, fonts, layout constants
├── AppState.swift            — Observable state machine
├── SeedData.swift            — Database seeding (12 blocks, 30 climbs)
├── Models/
│   ├── Block.swift           — SwiftData model (boulder blocks)
│   ├── Climb.swift           — SwiftData model (climbing routes)
│   ├── AmenityPin.swift      — Struct + AmenityType enum
│   └── AmenityStore.swift    — Hardcoded amenity data + search
├── Map/
│   ├── SwisstopoMapView.swift    — Full MKMapView wrapper
│   ├── BlockAnnotation.swift     — Custom MKAnnotation subclasses
│   ├── BlockAnnotationView.swift — 4-pointed star pin rendering
│   └── AmenityAnnotationView.swift — Amenity icon pins
├── Components/
│   ├── BottomSheet.swift     — Custom drag-gesture sheet (3 states)
│   ├── ChevronHint.swift     — Up/down chevron indicator
│   ├── MenuBar.swift         — Tab icons + map layer toggle
│   ├── SearchBar.swift       — Glassmorphic search with keywords
│   ├── SelectionBar.swift    — Selected climb overlay
│   ├── ClimbRow.swift        — List row (name + grade + block#)
│   └── SectionTitle.swift    — Ojuju bold title with divider
└── Screens/
    ├── SplashScreen.swift        — 3s logo splash
    ├── MainScreen.swift          — Root ZStack composing everything
    ├── FavoritesListView.swift   — Favorites tab with swipe-to-remove
    ├── AllClimbsListView.swift   — All climbs with sort + swipe-to-add
    └── UserPlaceholderView.swift — "Go climb something."
```
