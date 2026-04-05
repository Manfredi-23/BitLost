# PRD: bitLost - Swiss Topo Map PoC

## Introduction

bitLost is an iOS native proof-of-concept app that displays Swiss topographic maps (swisstopo) centered on the Chironico area. The app renders map tiles from the federal WMTS service and shows pre-defined pins loaded from a local database. Users can switch between map styles but cannot create or modify pins. The goal is to validate that swisstopo tiles render correctly in a native iOS app and that custom pins display properly on top of them.

## Goals

- Render swisstopo WMTS tiles as the base map layer in a native iOS app
- Center and constrain the map view to the Chironico area (~46.4544 N, 8.8147 E)
- Display pre-defined pins from a local database on the map
- Allow switching between color topo, grayscale topo, and aerial imagery layers
- Validate rendering quality, tile loading performance, and pin placement accuracy

## User Stories

### US-001: Set Up Xcode Project with MapKit
**Description:** As a developer, I need a working Xcode project configured with MapKit so I can build on it.

**Acceptance Criteria:**
- [ ] New Xcode project targeting iOS 17+
- [ ] MapKit framework imported and configured
- [ ] App launches in simulator showing a default map view
- [ ] Location usage description set in Info.plist (for future use)
- [ ] Project builds without warnings

### US-002: Render Swisstopo Tiles via MKTileOverlay
**Description:** As a user, I want to see Swiss topographic maps instead of the default Apple Maps so that I get detailed terrain information.

**Acceptance Criteria:**
- [ ] `MKTileOverlay` configured with swisstopo XYZ tile URL: `https://wmts.geo.admin.ch/1.0.0/ch.swisstopo.pixelkarte-farbe/default/current/3857/{z}/{x}/{y}.jpeg`
- [ ] Tile overlay replaces default map content (`canReplaceMapContent = true`)
- [ ] Tiles load and render correctly at multiple zoom levels
- [ ] Swisstopo attribution `"(c) swisstopo"` displayed on the map

### US-003: Center and Constrain Map to Chironico Area
**Description:** As a user, I want the map to open on the Chironico area so I immediately see the relevant region.

**Acceptance Criteria:**
- [ ] Map opens centered on Chironico (approx. 46.4544 N, 8.8147 E)
- [ ] Initial zoom level shows the Chironico valley area (roughly 2-3 km radius)
- [ ] Map camera is constrained to a ~4 km² bounding box around Chironico (~2 km x 2 km)
- [ ] User can still zoom in and out within the constrained area

### US-004: Local Database with Pre-Defined Pins
**Description:** As a developer, I need a local database seeded with pin data so pins persist across app launches.

**Acceptance Criteria:**
- [ ] SwiftData (or Core Data) model with fields: `id`, `name`, `latitude`, `longitude`, `description` (optional)
- [ ] Database seeded with at least 5 sample pins at random points of interest around Chironico (e.g., a bridge, a church, a trailhead, a parking lot, a viewpoint)
- [ ] Seed data only inserted once (not duplicated on subsequent launches)
- [ ] Pins persist across app restarts

### US-005: Display Pins on the Map
**Description:** As a user, I want to see pins on the map marking specific locations so I know what's there.

**Acceptance Criteria:**
- [ ] All pins from the local database rendered as annotations on the map
- [ ] Each pin shows a custom marker (visually distinct from default MapKit pins)
- [ ] Tapping a pin shows a callout with the pin's name and description (text only, no action buttons)
- [ ] Pins are read-only — no drag, edit, or delete interactions
- [ ] Pins update correctly when map layer is switched

### US-006: Switch Between Map Layers
**Description:** As a user, I want to switch between different map styles so I can choose the view that's most useful.

**Acceptance Criteria:**
- [ ] UI control (segmented control or menu) to switch between three layers:
  - Color topographic: `ch.swisstopo.pixelkarte-farbe` (JPEG)
  - Grayscale topographic: `ch.swisstopo.pixelkarte-grau` (JPEG)
  - Aerial imagery: `ch.swisstopo.swissimage-product` (JPEG)
- [ ] Switching layers replaces the tile overlay without flickering or losing map position
- [ ] Pins remain visible after switching layers
- [ ] Currently selected layer is visually indicated

## Functional Requirements

- FR-1: The app must use `MKTileOverlay` with swisstopo XYZ tiles in EPSG:3857 as the sole map content
- FR-2: The map must open centered on Chironico (46.4544 N, 8.8147 E) at a zoom showing ~2-3 km radius
- FR-3: The map must constrain panning to a ~4 km² bounding box (~2 km x 2 km) around Chironico
- FR-4: The app must use SwiftData to store pin entities with id, name, latitude, longitude, and optional description
- FR-5: The database must be seeded with sample pins on first launch only
- FR-6: All pins must be rendered as non-interactive annotations (no drag/edit/delete)
- FR-7: Tapping a pin must show a callout with name and description
- FR-8: A layer switcher must allow toggling between color topo, grayscale topo, and aerial imagery
- FR-9: Switching layers must preserve map position, zoom level, and pin visibility
- FR-10: The app must display `"(c) swisstopo"` attribution

## Non-Goals

- No user-created pins — all pins are pre-defined in the database
- No pin editing, deletion, or drag-and-drop
- No user accounts or authentication
- No remote backend or syncing
- No search or geocoding functionality
- No offline tile caching
- No support for Swiss coordinate systems (EPSG:2056) — Web Mercator only
- No iPad-specific layout

## Technical Considerations

- **Tiles:** XYZ tiles from `wmts.geo.admin.ch` — no auth, no API key, free and open
- **Tile URL pattern:** `https://wmts.geo.admin.ch/1.0.0/{layer}/default/current/3857/{z}/{x}/{y}.jpeg`
- **Framework:** Use whichever is fastest — likely SwiftUI with `UIViewRepresentable` wrapping `MKMapView`, since SwiftUI's native `Map` view doesn't support custom tile overlays
- **Persistence:** SwiftData (iOS 17+) is the simplest local DB option
- **Coordinate system:** EPSG:3857 (Web Mercator) for tiles, WGS84 (EPSG:4326) for pin lat/lng — MapKit handles the conversion
- **Chironico coordinates:** 46.4544 N, 8.8147 E (Leventina valley, Ticino)

## Success Metrics

- Swisstopo tiles render correctly at all zoom levels without missing tiles or visual artifacts
- All 3 map layers load and switch cleanly
- Pre-defined pins display at correct positions on the map
- App launches and shows the map in under 3 seconds on simulator
- Pin data persists across app restarts

## Open Questions

None — all resolved.
