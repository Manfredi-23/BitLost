# BitLost — UI/UX Design Specification

**Date:** 2026-04-14
**Author:** Manfredi (design) + Claude (spec writing)
**Status:** Approved
**Platform:** iOS (Swift / SwiftUI / Xcode)
**Map engine:** Swisstopo (geo.admin.ch) — evaluate official SDK `lib-open-swiss-maps-sdk` or current MKTileOverlay approach

---

## 1. Overview

BitLost is a bouldering app for the Chironico area (Ticino, Switzerland). It displays 2000+ climbing routes across numbered boulder blocks on a Swisstopo map. The app follows a map-first, bottom-sheet interaction pattern — the map is always visible, and all content slides up from below.

**Core loop:** See pins on map → open menu → browse/search climbs → tap a climb → map shows the block.

---

## 2. Architecture & Navigation

### Single-screen, layered architecture

There are no page transitions or navigation stacks. The entire app is one screen with layers:

```
┌─────────────────────────────┐
│  4. Search Bar (glassmorphic)│   floats at top of map card
│  3. Selection Bar            │   appears when climb selected
│  2. Bottom Sheet             │   menu bar + tab content
│  1. Map (Swisstopo tiles)    │   always present, full screen
│  0. Chartreuse background    │   peeks around map card corners
└─────────────────────────────┘
```

### Bottom Sheet — 3 states

| State | Map Height | Visible |
|-------|-----------|---------|
| **Collapsed** | 100% | Map + pins + search bar + chevron hint |
| **Menu** | ~85% | Menu bar (3 icon tabs + Aerial/Base toggle) |
| **List Open** | 33% minimum | Menu bar + active tab content |

### State transitions

```
COLLAPSED ──tap chevron / swipe up──→ MENU
MENU ──tap a tab──→ LIST OPEN
MENU ──swipe down / tap chevron──→ COLLAPSED
LIST OPEN ──swipe down──→ MENU or COLLAPSED
LIST OPEN ──tap same active tab──→ MENU (toggle off)
```

### Selection Mode (parallel state)

Triggered when a climb is selected from any source (search, favorites, all list):

1. Bottom sheet dismisses to collapsed
2. Selection bar appears at screen bottom (climb name + grade + block number + X button)
3. Map zooms to the relevant block, isolating its pin (other pins hidden or dimmed)
4. Dismiss via X button or swipe selection bar down → all pins restored, bottom sheet stays collapsed (user can re-open menu manually)

---

## 3. Data Model

### Block

A physical boulder in Chironico.

| Field | Type | Description |
|-------|------|-------------|
| id | UUID | Unique identifier |
| number | String | Display number (e.g. "1a", "2", "7-6") |
| name | String? | Optional name (e.g. "Sotto Fico") |
| area | String | Sector/area name (e.g. "Nivo bassa", "Altirolo barriera") |
| latitude | Double | GPS coordinate |
| longitude | Double | GPS coordinate |

A Block has many Climbs. Blocks are grouped by area (30+ areas in the dataset).

### Climb

A single climbing route on a block.

| Field | Type | Description |
|-------|------|-------------|
| id | UUID | Unique identifier |
| name | String | Route name (e.g. "The Aviator") |
| grade | String | Font scale grade (e.g. "7A+", "6C", "8B") |
| blockNumber | String | Links to Block |
| isFavorite | Bool | Stored locally on device |

### AmenityPin

Hidden pins revealed only via search.

| Field | Type | Description |
|-------|------|-------------|
| id | UUID | Unique identifier |
| type | Enum | toilet, parking, beer, water |
| name | String | Display label |
| latitude | Double | GPS coordinate |
| longitude | Double | GPS coordinate |

### Storage

| Data | Where | Why |
|------|-------|-----|
| Blocks + Climbs | Bundled JSON or SQLite | 2000+ routes, static dataset, ships with app |
| Favorites | Local device (SwiftData) | User-specific, persists across sessions |
| Amenity Pins | Bundled with app | Small fixed dataset |

**Note:** An initial climb database is available at `design/data/chironico_thecrag_numbered.csv` — 1942 climbs, 70 blocks, 30+ areas. CSV format: `climb_name,grade,area,block_number,latitude,longitude`. This data is incomplete and under manual reconciliation by Manfredi (area field may be added/refined). Some rows have CSV quoting issues (commas in climb names). Parse with a proper CSV parser, not naive string splitting.

**Note:** Amenity data is defined in `design/Search-keywords.txt` with real coordinates. Parking has 2 separate locations (2 pins). Each amenity type has an extensive keyword list for search matching.

---

## 4. Screen Details

### 01 — Splash

- Full chartreuse `#e2f20c` background
- BitLost logo centered (from `BitLost_logo-01_MC_260414.svg`)
- Minimum display: 3 seconds
- V1: static logo. Later: Lottie animation
- Transitions to Home Map

### 02 — Home Map (Collapsed state)

- Map card with rounded corners, chartreuse background visible around edges
- Swisstopo **grayscale base map** by default
- Block pins: 4-pointed star, chartreuse `#e2f20c` fill, mocha `#362c28` stroke
- All pins **collapsed** by default (star only)
- **Tap individual pin** → expands dark mocha bubble tooltip showing bloc number(s)
- **Tap cluster pin** → map zooms in to reveal individual pins
- Search bar floating at top of map card (glassmorphism)
- Double chevron at bottom center of map card in chartreuse — visual hint to swipe up

### 03 — Search Bar Active

- Tap search bar → keyboard appears
- Type keyword → matching amenity pins appear on map with their specific icons
- Searchable keywords defined in `design/Search-keywords.txt`
- 4 amenity types with real coordinates and extensive keyword lists:
  - **Toilet** (46.430771, 8.845493) — toilet, wc, bathroom, restroom, pee, etc.
  - **Parking** (46.430817, 8.845644 | 46.432434, 8.848264) — parking, car park, park here, etc. (2 locations)
  - **Bar** (46.424064, 8.844438) — bar, pub, beer, drinks, grab a drink, etc.
  - **Water** (46.424321, 8.844384) — water, fountain, refill, tap water, etc.
- Search is fuzzy/keyword-matched against the full keyword lists
- Results display as pins on the map, not as a text list
- Clear/dismiss search → amenity pins disappear, back to block pins only

### 04 — Menu Revealed (Menu state)

- Tap chevron or swipe up → menu bar slides up from bottom with animation
- Menu bar layout:
  - **Left side:** 3 icon tabs — Favorites, List (All Climbs), User
  - **Right side:** Aerial/Base pill-shaped segmented toggle
- Icons: Deep Mocha `#362c28` by default
- **Active tab:** mocha `#362c28` circle/pill behind icon, icon switches to chartreuse `#e2f20c`
- Chevron flips to point downward (dismiss hint)

### 05 — Aerial Map

- Tap "Aerial" in toggle → map tiles switch to satellite imagery
- Tap "Base" → back to grayscale
- All other elements unchanged (pins, search, menu)

### 06 — Favorites List (List Open state)

- Tap Favorites tab → list slides up from bottom
- **"FAVORITES"** section title: Ojuju Bold, mocha text, chartreuse underline
- Map card compresses upward, **minimum height 33%** of screen
- List row layout (IBM Plex Mono):
  - Climb name (left-aligned, Regular)
  - Grade (right area, Regular)
  - Block number (far right, **Bold**)
- Rows separated by thin mocha borders
- List scrolls — content clips under the menu bar and section title at their bottom mocha border
- Tap a climb → Selection Mode (Screen 08)

### 07 — Favorites Remove

- **Swipe row left-to-right** → reveals remove action
- Uses mocha background with appropriate icon (no additional colors)
- Climb removed from favorites, row animates out

### 08 — Show Selected (Selection Mode)

- Triggered from Favorites list, All Climbs list, or search
- Bottom sheet dismisses to collapsed
- Selection bar appears at bottom of screen:
  - Mocha `#362c28` background
  - Climb name + grade + block number in chartreuse/light text
  - X button on right to dismiss
- Map zooms to relevant block, isolates its pin
- Dismiss via X button or swipe bar down → all pins restored, bottom sheet stays collapsed

### 09 — All Climbs List (List Open state)

- Tap All (List icon) tab → same slide-up behavior as Favorites
- Section title in Ojuju Bold with chartreuse underline
- Same row format as Favorites: name + grade + block number
- 2000+ items — must use lazy loading for performance
- **Swipe left-to-right** on a row → **adds** climb to favorites (opposite of Screen 07)
- Same mocha styling for swipe action, different icon to distinguish add vs. remove
- Tap a climb → Selection Mode (Screen 08)

### 10 — All Climbs List Sorted

- Sort control above the list, below menu bar
- 3 sort options: Grade ascending, Grade descending, Alphabetical
- List re-orders with animation

### 11 — User (Placeholder)

- Tap User tab → same slide-up behavior
- Placeholder content following the BitLost tone-of-voice guide
- Example: "Nothing here yet. Go climb something."
- Future scope (V2): user nickname (no profile pictures), ascent logging

---

## 5. Design System

### Colors — strictly two

| Token | Hex | Role |
|-------|-----|------|
| **Neon Chartreuse** | `#e2f20c` | Background, active icon fill, pin fill, underlines, chevron, highlights |
| **Deep Mocha** | `#362c28` | Text, inactive icons, tooltips, menu backgrounds, borders, active tab pill, selection bar |

No other colors. No grays, no system colors, no reds/greens. The map tiles provide visual variety. The UI chrome uses only chartreuse and mocha.

### Typography

| Font | Weight | Usage |
|------|--------|-------|
| **Ojuju** | Bold | Logo area, section titles ("FAVORITES"), display text |
| **IBM Plex Mono** | Regular | List rows, search bar text, body copy, UI labels |
| **IBM Plex Mono** | Bold | Block numbers in list rows, emphasized data |

Both are Google Fonts, bundled with the app.

### Iconography

Pixel-art style SVGs. Default fill: mocha `#362c28`. Active fill: chartreuse `#e2f20c`.

| Icon | File | Context |
|------|------|---------|
| Favorites | `BitLost-icons_Favorites.svg` | Menu tab |
| List | `BitLost-icons_List.svg` | Menu tab — all climbs |
| User | `BitLost-icons_User.svg` | Menu tab |
| Beer | `BitLost-icons_Beer.svg` | Amenity pin — bar (Beer icon represents the Bar amenity) |
| Parking | `BitLost-icons_Parking.svg` | Amenity pin |
| Toilet | `BitLost-icons_Toilet.svg` | Amenity pin |
| Water | `BitLost-icons_Water.svg` | Amenity pin |

### Components

**Search Bar**
- Glassmorphism (frosted glass / `.ultraThinMaterial` or equivalent)
- Rounded corners, floats at top of map card
- Placeholder "Search" in IBM Plex Mono
- Small icon on right side

**Menu Bar**
- Chartreuse background
- 3 icon tabs left-aligned, Aerial/Base pill toggle right-aligned
- Active tab: mocha circle behind icon, icon turns chartreuse
- Toggle: mocha pill, active segment filled mocha with chartreuse text

**List Row**
- Full-width, separated by thin mocha border
- Name (left, IBM Plex Mono Regular) + Grade (right, Regular) + Block # (far right, Bold)
- Swipe L→R reveals mocha action area — icon differentiates add vs. remove

**Selection Bar**
- Mocha background, anchored at screen bottom
- Climb info in chartreuse text
- X button on right to dismiss
- Dismissible via swipe down

**Section Title**
- Ojuju Bold, mocha text
- Chartreuse underline/border below

**Pin (Block)** — SVG assets provided
- `Pins-cross_medium.svg`: collapsed state — 4-pointed star, mocha `#362c28` fill, chartreuse `#e2f20c` stroke
- `Pins-cross_medium-1.svg`: expanded with single block number — star + mocha speech bubble with chartreuse text
- `Pins-cross_medium-2.svg`: expanded with number range — star + wider bubble (e.g. "03-07")
- Use these SVGs directly as annotation views, do not recreate programmatically

**Pin (Amenity)**
- Respective category icon from the icon SVGs
- Only visible when matching search is active

**Chevron / Arrow** — SVG asset provided
- `arrow.svg`: mocha `#362c28` fill, chartreuse `#e2f20c` stroke
- Points up when collapsed (hint to open)
- Rotated 180° when menu is revealed (hint to close)

---

## 6. Tone of Voice

All in-app copy follows the BitLost tone-of-voice guide: "Blunt honesty with a brain."

Rules:
- Direct, dry, calm, slightly judgmental
- Short sentences (5-12 words)
- Simple words only
- No marketing copy, no enthusiasm, no softening
- Humor comes from stating obvious things clearly, not from jokes
- Full guide available at `design/Tone-of-voice.txt`

---

## 7. Technical Notes for Giorgio

### Map Engine
The current codebase uses MKMapView + MKTileOverlay with Swisstopo WMTS raster tiles. This works but has limitations:
- **Evaluate:** [lib-open-swiss-maps-sdk](https://github.com/geoadmin/lib-open-swiss-maps-sdk) — official Swisstopo iOS SDK with Swift Package Manager support
- **Alternative:** [MapLibre Native](https://github.com/maplibre/maplibre-native) with Swisstopo vector tiles from `vectortiles.geo.admin.ch` — GPU-accelerated, better performance
- **Current WMTS endpoint:** `https://wmts.geo.admin.ch/1.0.0/{layerId}/default/current/3857/{z}/{x}/{y}.jpeg`
- Decision on map engine should be made before implementation begins

### Implementation approach: Shell First
Recommended build order:
1. Full-screen map with pins + chevron
2. Bottom sheet mechanics (reveal/dismiss, map resize to 33%, scroll clipping)
3. Menu bar with tab switching + Aerial/Base toggle
4. Fill tabs: Favorites list, All Climbs list, User placeholder
5. Search bar + Selection Mode + polish

### Pin clustering
Use MKMapView's built-in annotation clustering or equivalent in chosen map SDK. Tap cluster → map zooms to show individual pins.

### Fonts
Bundle Ojuju and IBM Plex Mono as custom fonts. Both available from Google Fonts. Register in Info.plist.

### Performance
The All Climbs list has 2000+ items. Use `LazyVStack` or `List` with lazy loading. Do not load all rows into memory at once.

### Swipe gestures
Swipe L→R does opposite things by context:
- In Favorites list: removes from favorites
- In All Climbs list: adds to favorites
- Differentiate via icon only (no color distinction — strict two-color system)

---

## 8. Assets Reference

All design files are on the `design-assets` branch of the GitHub repo (`Manfredi-23/BitLost`):

```
design/
├── BitLost_logo-01_MC_260414.svg        — Logo wordmark (chartreuse fill)
├── BitLost_screens-description_260410.pdf — Original design board
├── Tone-of-voice.txt                    — Copy style guide
├── Search-keywords.txt                  — Amenity keywords + coordinates
├── arrow.svg                            — Chevron/arrow hint (mocha fill, chartreuse stroke)
├── data/
│   └── chironico_thecrag_numbered.csv   — 1942 climbs, 70 blocks (INCOMPLETE, being refined)
├── fonts/
│   ├── IBMPlexMono-Bold.ttf
│   ├── IBMPlexMono-Regular.ttf
│   ├── Ojuju-Bold.ttf
│   └── Ojuju-Medium.ttf
├── icons/
│   ├── BitLost-icons_Beer.svg           — Bar amenity icon
│   ├── BitLost-icons_Favorites.svg      — Favorites tab icon
│   ├── BitLost-icons_List.svg           — All Climbs tab icon
│   ├── BitLost-icons_Parking.svg        — Parking amenity icon
│   ├── BitLost-icons_Toilet.svg         — Toilet amenity icon
│   ├── BitLost-icons_User.svg           — User tab icon
│   ├── BitLost-icons_Water.svg          — Water amenity icon
│   ├── Pins-cross_medium.svg            — Block pin (4-pointed star, collapsed)
│   ├── Pins-cross_medium-1.svg          — Block pin with single number tooltip
│   └── Pins-cross_medium-2.svg          — Block pin with range tooltip (e.g. "03-07")
└── screens/
    ├── 01.BitLost - Logo.png
    ├── ... (all 11 screens)
    └── 11.BitLost - User.png
```

---

## 9. Out of Scope (V2+)

- User profile page (nickname, ascent logging)
- Lottie animation for splash screen
- Offline map caching
- Area/sector filtering UI (data exists in CSV but no UI designed yet)
- Final climb database reconciliation (CSV is incomplete, Manfredi is refining it)
