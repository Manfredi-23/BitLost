# BitLost — Getting Started Guide for Giorgio

**Last updated:** 2026-04-14

Hey Giorgio. Everything you need to build the BitLost app is on this branch (`design-assets`). Here's what's where and what to do with it.

---

## What is BitLost

A bouldering app for Chironico. Shows 1942 climbs across 70 blocks on a Swisstopo map. Users can browse, search, favorite, and locate climbs. Two colors, two fonts, zero fluff.

---

## Where Things Are

### Design Assets (`design/`)

| Path | What |
|------|------|
| `design/screens/` | 11 PNG mockups — your visual reference for every screen |
| `design/icons/` | 7 menu/amenity icon SVGs + 3 pin SVGs (collapsed, single tooltip, range tooltip) |
| `design/arrow.svg` | The chevron/arrow hint at the bottom of the map |
| `design/BitLost_logo-01_MC_260414.svg` | Logo wordmark |
| `design/fonts/` | IBMPlexMono-Bold.ttf, IBMPlexMono-Regular.ttf, Ojuju-Bold.ttf, Ojuju-Medium.ttf |
| `design/data/chironico_thecrag_numbered.csv` | 1942 climbs with grades, areas, block numbers, coordinates |
| `design/Search-keywords.txt` | Amenity pins with coordinates and keyword lists |
| `design/Tone-of-voice.txt` | Copy style guide — all in-app text must follow this |

### Documentation (`docs/`)

| Path | What |
|------|------|
| `docs/superpowers/specs/2026-04-14-bitlost-ui-ux-design.md` | **Design spec** — the full "what to build" document |
| `docs/superpowers/plans/2026-04-14-bitlost-ui-implementation.md` | **Implementation plan** — step-by-step "how to build it" with code |

---

## Read These First

1. **Skim the screen PNGs** in `design/screens/` — 5 minutes, gives you the full picture
2. **Read the design spec** — covers architecture, data model, all 11 screens, design system, interactions
3. **Follow the implementation plan** — 13 tasks, ~3.5 hours, shell-first approach

---

## The Design in 30 Seconds

- **One screen app.** No navigation stack. Everything is a ZStack on top of the map.
- **Bottom sheet pattern.** Swipe up → menu bar. Tap tab → list slides up, map compresses (min 33% height).
- **3 sheet states:** collapsed (full map) → menu (icons visible) → list open (content visible).
- **Two colors only.** Chartreuse `#e2f20c` and Mocha `#362c28`. No exceptions.
- **Two fonts.** Ojuju Bold (titles), IBM Plex Mono Regular/Bold (everything else).
- **Custom pin SVGs provided.** Don't recreate them — use `Pins-cross_medium*.svg` directly.

---

## Data

### Climb Database (`design/data/chironico_thecrag_numbered.csv`)

```
climb_name,grade,area,block_number,latitude,longitude
Un inverno nell'inferno,7A+,Nivo bassa,1a,46.433574,8.846744
```

- **1942 rows**, 70 unique blocks, 30+ areas
- **INCOMPLETE** — Manfredi is doing manual reconciliation, updated CSV will follow
- Some rows have commas in names (quoted CSV) — use a proper CSV parser
- Some grades are messy (`?`, quoted strings) — handle gracefully
- Block numbers can be: `1a`, `1b`, `2`, `7-6` (not just integers)

### Amenities (`design/Search-keywords.txt`)

5 fixed pins (4 types, parking has 2 locations):
- Toilet, Parking x2, Bar, Water
- Each has real coordinates and a long keyword list for search matching

---

## Map Engine Decision Needed

The current code uses MKMapView + MKTileOverlay with Swisstopo WMTS raster tiles. This works but consider:

1. **Official SDK:** [lib-open-swiss-maps-sdk](https://github.com/geoadmin/lib-open-swiss-maps-sdk) — purpose-built for Swiss maps, Swift Package Manager
2. **MapLibre + vector tiles:** GPU-accelerated, `vectortiles.geo.admin.ch`
3. **Keep current approach:** Fine for V1 but may need migration as Apple drops tile overlay support in newer SwiftUI

Pick one before starting Task 10 (map rewrite). The rest of the plan is map-engine-agnostic.

---

## Implementation Order (Shell First)

| # | Task | What | ~Time |
|---|------|------|-------|
| 0 | Project Setup | Fonts, colors, icons, Theme.swift | 20m |
| 1 | Data Models | Block, Climb, AmenityPin + seed data | 15m |
| 2 | App State | Observable state machine (sheet, tabs, selection, search) | 10m |
| 3 | Splash | 3-second logo screen | 10m |
| 4 | **Shell + Bottom Sheet** | The core interaction — drag gestures, 3 states | 30m |
| 5 | Menu Bar | Tab icons with active states + Aerial/Base toggle | 15m |
| 6 | Components | ClimbRow + SectionTitle reusables | 10m |
| 7 | Lists | Favorites, All Climbs (with sort), User placeholder | 25m |
| 8 | Search Bar | Glassmorphic overlay with keyword matching | 10m |
| 9 | Selection Bar | Bottom bar for selected climb + dismiss | 10m |
| 10 | Map Rewrite | Custom star pins, clustering, amenity pins, selection zoom | 30m |
| 11 | Integration | Wire everything together | 15m |
| 12 | Polish | Pin tooltips, swisstopo attribution | 10m |

Full code for every step is in the implementation plan.

---

## Key Interactions to Get Right

1. **Bottom sheet drag** — the make-or-break interaction. Swipe up/down between collapsed/menu/listOpen.
2. **Pin SVGs** — use the provided SVGs (`Pins-cross_medium*.svg`), don't draw programmatically.
3. **Swipe on list rows** — L→R in Favorites = remove, L→R in All Climbs = add to favorites. Same gesture, different action based on context.
4. **Map resize** — when the list opens, the map card must smoothly compress to min 33% height.
5. **Selection mode** — tap a climb → sheet collapses, selection bar appears, map zooms to block. X or swipe down to dismiss.

---

## What's Still Coming from Manfredi

- Refined climb CSV (reconciliation in progress, area field may change)
- Possible additional area grouping data
- Lottie animation for splash screen (V2)
- User page design (V2)

---

## Questions?

Ping Manfredi. Or open an issue on the repo.
