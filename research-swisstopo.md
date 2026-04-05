# Swiss Topographic Maps - Research Findings

## What is service-stac?

The [service-stac](https://github.com/geoadmin/service-stac) repo implements the **STAC (SpatioTemporal Asset Catalog) API** — a standard for discovering and downloading packaged geospatial datasets. It's a Django/PostgreSQL app backed by AWS S3.

**For our iOS app: not directly useful.** STAC is for bulk dataset discovery/download (e.g., downloading a GeoTIFF of Switzerland). For displaying maps, we need the **tile services** below.

---

## The geo.admin.ch Ecosystem

The Swiss federal geoportal provides several services:

| Service | Purpose | Endpoint |
|---|---|---|
| **WMTS** | Pre-rendered raster map tiles | `wmts.geo.admin.ch` |
| **XYZ Tiles** | Slippy map tiles (EPSG:3857) | `wmts.geo.admin.ch` |
| **WMS** | On-demand rendered images | `wms.geo.admin.ch` |
| **Vector Tiles** | MVT vector tiles for basemaps | `vectortiles.geo.admin.ch` |
| **3D Tiles** | 3D building/terrain models | `3d.geo.admin.ch` |
| **Search/Geocoding** | Location & feature search | `api3.geo.admin.ch` |
| **STAC API** | Dataset catalog/download | `data.geo.admin.ch` |

---

## Map Tile Services (What We Need)

### WMTS - Raster Tiles

GetCapabilities per projection:
- **EPSG:2056** (Swiss LV95): `https://wmts.geo.admin.ch/EPSG/2056/1.0.0/WMTSCapabilities.xml`
- **EPSG:3857** (Web Mercator): `https://wmts.geo.admin.ch/EPSG/3857/1.0.0/WMTSCapabilities.xml`
- **EPSG:4326** (WGS84): `https://wmts.geo.admin.ch/EPSG/4326/1.0.0/WMTSCapabilities.xml`

**GetTile URL template:**
```
https://wmts.geo.admin.ch/1.0.0/{LayerBodId}/default/{Time}/{EPSG}/{TileMatrix}/{TileCol}/{TileRow}.{ext}
```

### Key Topographic Layers

| Layer ID | Description | Format |
|---|---|---|
| `ch.swisstopo.pixelkarte-farbe` | Color topographic map | JPEG |
| `ch.swisstopo.pixelkarte-grau` | Grayscale topographic map | JPEG |
| `ch.swisstopo.swissimage-product` | High-res aerial imagery | JPEG |
| `ch.swisstopo.landeskarte-grau-10` | National map 1:10k gray | PNG |

Zoom levels: 0-28 (resolution from 4000m down to 0.1m).

### XYZ Tiles (Best for iOS MapKit)

**EPSG:3857 only — standard z/x/y addressing:**
```
https://wmts.geo.admin.ch/1.0.0/ch.swisstopo.pixelkarte-farbe/default/current/3857/{z}/{x}/{y}.jpeg
https://wmts.geo.admin.ch/1.0.0/ch.swisstopo.swissimage-product/default/current/3857/{z}/{x}/{y}.jpeg
```

This is the most straightforward format for `MKTileOverlay` in iOS.

### Vector Tiles

Endpoint: `vectortiles.geo.admin.ch`

| Tileset ID | Description |
|---|---|
| `ch.swisstopo.base.vt` | Full topographic vector data |
| `ch.swisstopo.basemap.vt` | Styled basemap |
| `ch.swisstopo.lightbasemap.vt` | Light/minimal basemap |
| `ch.swisstopo.imagerybasemap.vt` | Imagery + cartographic overlay |

Format: Mapbox Vector Tiles (MVT), OpenMapTiles schema. Compatible with **MapLibre GL**.

---

## Search / Geocoding API

```
GET https://api3.geo.admin.ch/rest/services/ech/SearchServer
```

- `searchText` — query string
- `type` — locations, layers, or features
- `sr` — spatial reference (21781, 2056, 4326, 3857)
- `bbox` — bounding box filter
- `geometryFormat=geojson` — returns GeoJSON

---

## Authentication, Rate Limits & Licensing

- **No authentication required** — all services are public, no API keys needed
- **No published rate limits** — fair use assumed
- **License: Open Government Data (OGD)** — free for commercial use
- **Only requirement:** display attribution: `"(c) swisstopo"` (add `(c) OpenStreetMap contributors` for vector tiles)
- Coverage: Switzerland and Liechtenstein

---

## Official iOS SDK: Open Swiss Maps SDK

- **Repo:** [geoadmin/lib-open-swiss-maps-sdk](https://github.com/geoadmin/lib-open-swiss-maps-sdk)
- **License:** MPL 2.0
- **Core:** C++ with Swift bindings (via Djinni fork)
- **Rendering:** Metal on iOS, minimum **iOS 14+**
- **Distribution:** Swift Package Manager
- **Built on:** [Open Mobile Maps](https://github.com/openmobilemaps/maps-core)

**23+ pre-built swisstopo layers** including:
- National maps (color, grayscale, winter)
- SWISSIMAGE aerial imagery
- Aviation/gliding charts
- Historical maps (Dufour, Siegfried)
- Recreation (hiking, cycling, mountain biking routes)
- Specialized (slope angle, wildlife zones, drone restrictions)

**SwiftUI:** No native SwiftUI view — must wrap with `UIViewRepresentable`.

---

## Three Approaches for iOS Integration

### Option A — MapKit + MKTileOverlay (Simplest)
```swift
let template = "https://wmts.geo.admin.ch/1.0.0/ch.swisstopo.pixelkarte-farbe/default/current/3857/{z}/{x}/{y}.jpeg"
let overlay = MKTileOverlay(urlTemplate: template)
overlay.canReplaceMapContent = true
mapView.addOverlay(overlay, level: .aboveLabels)
```
Pros: native MapKit, simple, pins/annotations just work.
Cons: raster only, no Swiss projection support.

### Option B — MapLibre GL Native (Vector Tiles)
Use MapLibre GL Native iOS SDK with swisstopo vector tile styles.
Pros: vector rendering, rotation, pitch, dynamic styling.
Cons: extra dependency, more setup.

### Option C — Open Swiss Maps SDK (Official)
Full-featured SDK with pre-configured layers and Metal rendering.
Pros: richest integration, Swiss projection support, 23+ layers.
Cons: no native SwiftUI, C++ core adds complexity, less community.

---

## Coordinate Systems

| EPSG | Name | Use Case |
|---|---|---|
| **3857** | Web Mercator | iOS MapKit, web maps, XYZ tiles |
| **2056** | Swiss LV95/CH1903+ | Current Swiss national system |
| **21781** | Swiss LV03/CH1903 | Legacy (avoid for new apps) |
| **4326** | WGS84 | GPS coordinates, API queries |

---

## Recommendation for Our PoC

**Go with Option A (MapKit + MKTileOverlay)** for the proof of concept:
- Zero external dependencies
- Native pin/annotation support out of the box
- XYZ tiles at `wmts.geo.admin.ch` work directly with MapKit
- No auth, no API keys
- We can always upgrade to the Open Swiss Maps SDK or MapLibre later

For a production app, the **Open Swiss Maps SDK** or **MapLibre + vector tiles** would be the better long-term choice.
