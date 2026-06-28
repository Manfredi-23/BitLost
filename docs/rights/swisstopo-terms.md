# swisstopo / Swiss Federal Geoportal — Map Tiles

BitLost displays map tiles from the Swiss Federal Geoportal (geo.admin.ch).

## Endpoint in use

```
https://wmts.geo.admin.ch/1.0.0/{layerId}/default/current/3857/{z}/{x}/{y}.jpeg
```

Layers used (see `bitLost/bitLost/AppState.swift`):

- Base map:  `ch.swisstopo.pixelkarte-grau`
- Aerial:    `ch.swisstopo.swissimage-product`

Loaded via MapKit `MKTileOverlay` in `bitLost/bitLost/Map/SwisstopoMapView.swift`.

## Attribution (implemented)

The map shows a persistent **"© swisstopo"** label in the bottom-right corner
(see `MainScreen.swift`). swisstopo open data requires source attribution.

## What still needs confirming

swisstopo provides much of its geodata as **open government data (OGD)**, free
to use *including commercially* **with attribution** — but you should confirm,
for the specific tile services above:

- [ ] That redistribution of tiles **inside a third-party app** to end users is
      permitted (not only direct browser/geoportal use).
- [ ] Any **fair-use / volume limits** on the WMTS service, and whether an app
      with field testers (and later public users) stays within them, or needs a
      registered API key / agreement.
- [ ] The exact required attribution wording and whether "© swisstopo" alone is
      sufficient or must include a year / license name / link.

## Where to verify

- swisstopo terms of use: https://www.geo.admin.ch/en/terms-of-use
- geo.admin.ch API / services docs: https://api3.geo.admin.ch/
- Open government data licence (typically referenced by the above)

## Record of what was checked

> Fill in as you verify. Date / who / what the terms said / link or screenshot.

- _(not yet verified — TODO)_
