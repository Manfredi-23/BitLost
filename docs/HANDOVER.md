# BitLost — Complete Handover

**Date:** 2026-07-03 · **App version:** v3.14 (App Store marketing version 1.0)
**Contact:** Manfredi Calamai · manfredi@raccoonsthaus.com

This document is the single entry point for a team with zero prior context.
It covers what BitLost is, why it's built the way it is, how every part
works, and where everything lives. Deeper documents are linked throughout.

---

## 1. What is BitLost?

A native iOS bouldering app for Switzerland. It shows outdoor boulder
("block") locations on official swisstopo maps, lets climbers browse and
search climbs by area, bookmark favorites, and keep a local log of their
ascents. No accounts, no backend, no tracking — the entire dataset ships
inside the app and everything the user creates stays on their device.

Current dataset (v3.10, all field-surveyed coordinates):

| Area | Climbs | Blocks | Region |
|---|---|---|---|
| Brione | 665 | 105 | Valle Verzasca, Ticino |
| Chironico | 1,895 | 460 | Leventina, Ticino |
| Cresciano | 1,117 | 264 | Riviera, Ticino |
| Gotthard | 478 | 58 | Gotthard Pass, Ticino/Uri |
| Magic Wood | 1,159 | 371 | Avers, Graubünden |
| Murgtal | 670 | 132 | Murgtal, St. Gallen |
| **Total** | **5,984** | **1,390** | |

(Block counts = distinct coordinate groups as the app seeds them from the
CSVs; older docs may show stale numbers.)

## 2. Intent & product principles

- **Map-first.** The map is never hidden. All content slides up from below
  in a bottom sheet. There are no navigation stacks and no page transitions
  — the whole app is one layered screen.
- **Offline-first, zero-server.** The full climb dataset is bundled. After
  map tiles cache, the app works in airplane mode at the crag. There is no
  backend to run, pay for, or break.
- **Privacy as a feature.** No accounts, no analytics, no ads, no tracking
  SDKs. Location (optional, when-in-use) only draws the user's position
  locally. App Store privacy label: **Data Not Collected**.
- **Block-level honesty.** BitLost points you to the *boulder*, not the
  hold. It deliberately does not reproduce topo lines, route drawings,
  photos, or guidebook text — both a product choice and a rights-exposure
  choice (see §7).
- **Two colors, two fonts, pixel-art attitude.** Neon chartreuse
  `#e2f20c` + deep mocha `#362c28`, Ojuju Bold for display, IBM Plex Mono
  for everything else. Playful copy throughout ("A Racconnsthaus production
  — no raccoons were harmed").

## 3. Tech stack

| Layer | Choice |
|---|---|
| Language / UI | Swift 5.9+, SwiftUI (iOS 17+, iPhone-only, portrait-locked) |
| Persistence | SwiftData (`Block`, `Climb`, `Ascent`) |
| Map | MapKit `MKMapView` via `UIViewRepresentable` + custom `MKTileOverlay` |
| Tiles | swisstopo WMTS (`wmts.geo.admin.ch`), EPSG:3857 |
| Dependencies | **None.** No SPM packages, no CocoaPods. Pure Apple frameworks. |
| Backend | **None.** |

Bundle ID `com.bitlost.app` · Xcode project at `bitLost/bitLost.xcodeproj`,
scheme `bitLost`. Build: open the project, ⌘R. Nothing to install first.

## 4. Repository tour

```
BitLost/
├── bitLost/                  The Xcode project (see §5 for source map)
├── design/                   Source design assets: icons, fonts, screens,
│                             app-icon exports, original Chironico CSV
├── docs/                     All documentation (see §13 for index)
│   ├── rights/               Content-rights paper trail (§7)
│   └── superpowers/          Original UI/UX spec + implementation plan
├── scripts/atlas/            Builds docs/bitlost-atlas.html (§14)
├── scripts/ralph/            Early autonomous-build loop scripts (historic)
├── tasks/                    Original PoC PRD (historic)
└── research-swisstopo.md     Early tile-API research notes
```

Branch convention: `YYYY-MM-DD/vX.Y-short-description`
(e.g. `2026-07-02/v3.10-field-coordinates`). Commits: `feat: vX.Y — ...`.
The in-app version line lives on the splash screen
(`Screens/SplashScreen.swift`) and is bumped every release.

## 5. App architecture

Single screen, four layers (from the approved design spec):

```
4. Search bar (glassmorphic)   floats at top of map card
3. Selection bar               appears when a climb is selected
2. Bottom sheet                menu bar + tab content
1. Map (swisstopo tiles)       always present
0. Chartreuse background       peeks around the map card corners
```

### Source map (`bitLost/bitLost/`)

| File | Responsibility |
|---|---|
| `bitLostApp.swift` | Entry point. Builds SwiftData container (with wipe-and-recreate fallback if the store can't open), runs `SeedData.seedIfNeeded`, shows `SplashScreen`. |
| `AppState.swift` | The whole UI state machine (`@Observable`): selected area, sheet state, active tab, map layer, search, selected climb/block, sort order. All transitions animate with `Theme.sheetSpring`. |
| `SeedData.swift` | CSV → SwiftData seeding + coordinate-refresh migration (§6). |
| `Theme.swift` | Colors, font helpers, spring constants, `ScaleButtonStyle`. |
| `Models/` | `Block`, `Climb`, `Ascent` (SwiftData), `BoulderingArea` (static area registry: center, span, camera boundary, CSV name, topo credit), `AmenityPin` + `AmenityStore` (hardcoded parking/water/toilet/beer POIs + keyword search). |
| `Map/` | `SwisstopoMapView` (UIViewRepresentable MKMapView; tile overlay, annotations, clustering, camera control), `OverzoomTileOverlay` inside it (§8), `BlockAnnotation(View)` (chartreuse diamond pins), `ClusterAnnotationView` (mocha diamond + count), `AmenityAnnotationView`. |
| `Components/` | `SearchBar`, `MenuBar` (3 tabs + layer toggle), `SelectionBar` (climb card with log ✓ and dismiss ✕), `ClimbRow` (bookmark/sent indicators, verified badge), `LogAscentSheet`, `GradePyramid`, `SectionTitle`, `ChevronHint`. |
| `Screens/` | `SplashScreen` (glitch logo → area wheel picker), `BetaDisclaimerView` (first launch), `TopoCreditView` (per-area credits), `MainScreen` (composes everything), `AllClimbsListView`, `FavoritesListView`, `UserProfileView` (stats, pyramid, sessions). `UserPlaceholderView` is legacy/unused. |
| `Resources/` | Six climb CSVs + three font files. |

### Bottom sheet state machine

| State | Map height | Shows |
|---|---|---|
| `collapsed` | ~100% | map, pins, search bar, chevron hint |
| `menu` | ~85% | menu bar (Favorites / All / Profile + layer toggle) |
| `listOpen` | 33% min | menu bar + active tab content |

Transitions: chevron/swipe-up opens menu; tapping a tab opens its list;
tapping the same tab again toggles back to menu; swipe-down collapses.
Selecting a climb is a *parallel* state: the sheet collapses, the
`SelectionBar` appears, and the map zooms to that block. Tapping a block
pin opens the sheet with that block's climb list (`tappedBlock`).

## 6. Data model & lifecycle

### Schema (SwiftData, all local)

- `Block` — number ("1a", "7-6", or a name), sector name, region (area id),
  latitude/longitude. `Block 1─N Climb` (cascade delete).
- `Climb` — name, grade (Fontainebleau), `isFavorite`, `isVerified`.
  `Climb 1─N Ascent` (cascade delete). `isSent` = has ascents.
- `Ascent` — date, style (flash/onsight/redpoint), attempts, notes.

### CSV format (one file per area, in `Resources/`)

```
climb_name,grade,area,block_number,latitude,longitude[,verified]
```

`area` = sector within the bouldering area. Rows sharing (block_number +
coordinates) become one `Block`. The optional 7th column drives
`isVerified`; missing column defaults to verified. Unverified climbs render
with a small **?** diamond and reduced opacity.

### Seeding & data migration (`SeedData.swift`)

1. **Per-area seed:** on every launch, any area with zero blocks in the
   store gets imported from its CSV. This is how new areas reach existing
   installs on app update without touching existing data.
2. **Coordinate refresh:** `bundledDataVersion` (currently **2**) is
   compared against a UserDefaults stamp. When the bundled CSVs change for
   already-seeded areas, bump the constant — on next launch, block
   coordinates are re-read and updated **in place** (matched by sector +
   block number; split boulders sharing a number resolve to the nearest
   candidate). Favorites and ascents survive because blocks/climbs are
   never deleted. This shipped in v3.10 to deliver the field-surveyed
   coordinates to existing testers.

⚠️ **Schema-change gotcha:** if the SwiftData store fails to open (e.g. an
incompatible schema change), `bitLostApp` deletes the store and re-seeds —
users lose favorites/ascents. Any future model change should add a proper
versioned migration instead of relying on that fallback.

## 7. Data provenance, rights & privacy

- **Climb data** was compiled from guidebooks/other apps, then
  cross-referenced; in July 2026 friends field-surveyed **all 1,390 block
  positions** with GPS (v3.10). The per-area source record and its **open
  TODOs live in [`rights/data-sources.md`](./rights/data-sources.md)** —
  read it before widening distribution. Mitigating posture: block-level
  info only, no topo reproductions.
- **Map tiles** are swisstopo (Swiss federal geoportal), attributed
  "© swisstopo" in-app; terms notes in
  [`rights/swisstopo-terms.md`](./rights/swisstopo-terms.md). Each area
  also shows a topo-credit screen crediting the guidebook it references
  (`TopoCreditView`; credits defined per `BoulderingArea`).
- **Privacy:** policy hosted at
  https://www.raccoonsthaus.com/bitlost-privacy (canonical URL — see
  [`PRIVACY.md`](./PRIVACY.md)). Nothing is collected; App Store privacy
  questionnaire answer is "No data collected". Location is when-in-use,
  display-only. `ITSAppUsesNonExemptEncryption = NO` is declared.

## 8. Map stack details

- Two WMTS layers, toggled from the menu bar:
  `ch.swisstopo.pixelkarte-grau` (grayscale topo, native max z17) and
  `ch.swisstopo.swissimage-product` (aerial, max z20). URL template:
  `https://wmts.geo.admin.ch/1.0.0/{layer}/default/current/3857/{z}/{x}/{y}.jpeg`
- `canReplaceMapContent = true` — Apple's basemap never loads.
- **Overzoom:** beyond a layer's native max zoom, `OverzoomTileOverlay`
  fetches the parent tile, crops the correct quadrant, and scales it up
  (NSCache'd), so the map never goes blank at boulder-level zoom.
- **Pins:** custom diamond annotation views (chartreuse fill/mocha stroke),
  with a star variant badge for blocks containing favorites and dimming for
  fully-sent blocks. Clusters are mocha diamonds with a count; tapping
  zooms in. Amenity pins (parking, water, toilet, beer) come from the
  hardcoded `AmenityStore` and surface via search keywords.
- Camera is constrained per area (`center`, `span`, `cameraBoundary` on
  `BoulderingArea`). The map view mounts only once its container has
  non-zero size (fix for a blank-map race, commit `dbd203d`).

## 9. UI/UX flows

**Launch:** chartreuse splash → logo glitch animation (~1.2s) → logo slides
up revealing the area wheel picker (iPhone-alarm style) → "LET'S GO" →
first launch only: beta disclaimer ("I'LL TAKE MY CHANCES") → per-area topo
credit screen → MainScreen. Splash footer shows the version line. Tapping
the BitLost logo on the map returns to the picker (no glitch replay) for
area switching; the per-area credit screen shows again on entry.

**Finding a climb:** search bar (typing opens the climb list live, ranked
closest-match first — names, grades, block numbers, sectors, amenity
keywords; clearing the query closes a list that search opened) · All Climbs
tab (sortable: grade ↑/↓, A–Z) · tapping a map pin (block's climbs in the
sheet) · Favorites tab.

**Favorites:** swipe a row left to bookmark; favorites tab lists them;
blocks containing favorites get a badge on the map. Empty favorites keeps
the map large instead of showing a dead sheet.

**Logging an ascent:** swipe a row right, or tap ✓ on the selection bar →
`LogAscentSheet` (style, attempts, date, notes) → "LOG IT". Sent climbs get
a checkmark seal.

**Profile:** stats grid, grade pyramid (sends by grade), sessions = ascents
grouped by day; tap an ascent to edit, long-press to delete.

Full end-user description: [`USER-GUIDE.md`](./USER-GUIDE.md). Original
interaction spec with wireframes:
[`superpowers/specs/2026-04-14-bitlost-ui-ux-design.md`](./superpowers/specs/2026-04-14-bitlost-ui-ux-design.md).

## 10. Design system

- **Colors:** NeonChartreuse `#e2f20c`, DeepMocha `#362c28` (asset catalog).
  That's the entire palette — resist adding more.
- **Type:** Ojuju Bold (display/titles), IBM Plex Mono regular+bold (body,
  data, UI chrome). Registered via `UIAppFonts` in `Info.plist`; helpers
  `Theme.ojuju(_:)` / `Theme.mono(_:weight:)`.
- **Motion & haptics:** a small vocabulary in `Theme` — `sheetSpring` and
  `pillSpring` for calm navigation, `payoffSpring` (overshoot) for payoffs
  (logging, favoriting); `ScaleButtonStyle` for presses; haptics only at
  meaningful moments (sheet snaps, favorite, send logged = success, area
  arrival, selection ticks). Decorative motion (glitch, breathing chevron,
  cascades, pyramid growth) is disabled under Reduce Motion.
- **Voice:** dry, self-aware, climber-humored. See area taglines in
  `BoulderingArea.swift` and the splash footer. Keep new copy in that voice.
- Source assets (SVG logo, icon exports, fonts, reference screens) live in
  `design/`.

## 11. Version history (condensed)

| Version | What happened |
|---|---|
| v0.x–v1.0 | PoC (tiles, pins, layers) → full UI per design spec |
| v2.0–v2.4 | Multi-area + splash picker, overzoom tiles, micro-interactions, custom clustering |
| v3.0 | Ascent logging + user profile (Ascent model, log sheet, pyramid, sessions) |
| v3.1 | Polish: clustering, sessions, ascent edit/delete |
| v3.2 | Cresciano + verified/unverified system |
| v3.3 | Gotthard |
| v3.4 | Brione + Magic Wood + beta disclaimer; per-area seed-on-upgrade fix |
| v3.5–v3.6 | User location dot + user guide; code cleanup |
| v3.7 | Favorites UX + disclaimer redesign |
| v3.8 | Per-area topo credit screen |
| v3.9 | App Store prep: iPhone-only, portrait lock, hosted privacy policy, encryption exemption, iOS 17 target, beta-feedback fixes (favorites badge, cluster zoom, map-mount race) |
| v3.10 | Field-surveyed coordinates for all 1,390 blocks + in-place coordinate-refresh migration |
| v3.11 | Fluid sheet animation (morphing chevron, staggered menu cascade, soft haptics) + live search that opens the climb list ranked by closest match |
| v3.12 | Search results include sector/block entity rows (sector tap flies the map there via one-shot `MapFocus`), results list fits above the keyboard, fix List cell reuse leaving re-ranked rows invisible |
| v3.13 | Logo tap returns to the area picker; premium motion/haptics pass (motion vocabulary in `Theme`, sliding pills, payoff pops, meaningful haptics, Reduce Motion respected); UX audit delivered as `UX-AUDIT-2026-07-03.md` |
| v3.14 | Audit fixes: map camera restores on selection dismiss, persisted sort order, block-sheet sector subtitle, search empty-state names the area + `.search` key, "This Month" replaces demotivating completion %, more VoiceOver labels, dead `UserPlaceholderView` removed, user-guide swipe directions corrected |

Full detail: `git log`, plus the dated STATUS snapshots in `docs/`.

## 12. Release state (as of 2026-07-02)

- **TestFlight:** internal group active; external group created, first
  build submitted for Beta App Review with test information, review notes,
  and privacy URL filled. Public link to follow approval. The complete
  App Store Connect walkthrough (every field, pre-written copy, remaining
  steps to App Store submission) is in
  [`TESTFLIGHT-PUBLIC-BETA.md`](./TESTFLIGHT-PUBLIC-BETA.md).
- **Versioning:** App Store marketing version stays `1.0` (build number
  increments per upload); the `v3.X` scheme is internal and shown on the
  splash screen.
- **Web:** marketing page https://www.raccoonsthaus.com/bitlost · privacy
  https://www.raccoonsthaus.com/bitlost-privacy
- **Not yet done for App Store:** screenshots, store description/keywords,
  age rating + App Privacy sections confirmed, content-rights TODOs (§7).
  Roadmap beyond release: [`ROADMAP-APP-STORE.md`](./ROADMAP-APP-STORE.md)
  (partly historic) — headline future ideas: tip-jar IAP (v4.0), more
  areas, iCloud sync, logbook export.

## 13. Known issues & gotchas

- Schema changes wipe user data via the container fallback (§6) — add real
  migrations before touching the models.
- The `.icon` file reference in the pbxproj has `lastKnownFileType =
  folder`; re-add via Xcode UI if icon tooling misbehaves.
- Wheel-picker text color customization is limited by iOS.
- No iCloud sync: device loss = logbook loss (accepted for now).
- The user guide's per-area block counts predate v3.10 recounts; trust the
  table in §1.

## 14. Documentation index

| Doc | What it is |
|---|---|
| [`bitlost-activity.html`](./bitlost-activity.html) | What happened in this repository &mdash; commits per day, lines of code and data moved, how the dataset grew, and every version shipped. Open in a browser; rebuild with `python3 scripts/atlas/build_activity.py`. |
| [`bitlost-atlas.html`](./bitlost-atlas.html) | Interactive map of the codebase — every Swift file, sized by lines, joined by the type references between them, in a force-directed graph. Open the file in a browser; nothing to install. Rebuild after code changes with `python3 scripts/atlas/build_atlas.py`. Built for showing the app to a room. |
| [`USER-GUIDE.md`](./USER-GUIDE.md) | End-user manual |
| [`UX-AUDIT-2026-07-03.md`](./UX-AUDIT-2026-07-03.md) | Ranked UX findings awaiting Manfredi's pick |
| [`TESTFLIGHT-PUBLIC-BETA.md`](./TESTFLIGHT-PUBLIC-BETA.md) | App Store Connect pre-fill walkthrough |
| [`PRIVACY.md`](./PRIVACY.md) | Pointer to canonical hosted policy |
| [`rights/`](./rights/README.md) | Content-rights paper trail + open items |
| [`ROADMAP-APP-STORE.md`](./ROADMAP-APP-STORE.md) | Original launch roadmap (partly historic) |
| `STATUS-2026-06-24-*.md` | Dated engineering snapshots (v0.4 → v3.0) |
| [`superpowers/specs/...ui-ux-design.md`](./superpowers/specs/2026-04-14-bitlost-ui-ux-design.md) | Approved UI/UX spec |
| [`superpowers/plans/...ui-implementation.md`](./superpowers/plans/2026-04-14-bitlost-ui-implementation.md) | Original build plan |
| [`GIORGIO-START-HERE.md`](./GIORGIO-START-HERE.md) | Early PoC onboarding (historic) |

---

*A Racconnsthaus production — no raccoons were harmed.*
