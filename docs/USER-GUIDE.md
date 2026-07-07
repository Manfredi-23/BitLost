# BitLost — User Guide

## What is this

BitLost is a bouldering app for Switzerland. It shows you where outdoor boulders are on a real Swisstopo map, lets you browse climbs by area, and keeps a log of what you've sent (and what sent you home).

It currently covers **6 areas** and roughly **5,984 climbs**:

| Area | Climbs | Blocks | Region |
|------|--------|--------|--------|
| Brione | 665 | 104 | Valle Verzasca, Ticino |
| Chironico | 1,895 | 258 | Leventina, Ticino |
| Cresciano | 1,117 | 256 | Riviera, Ticino |
| Gotthard | 478 | 58 | Gotthard Pass |
| Magic Wood | 1,159 | 371 | Avers, Graubünden |
| Murgtal | 670 | 125 | Murgtal, St. Gallen |

## Getting started

1. **Pick an area** — On launch, scroll the picker and tap **LET'S GO**. To switch areas later, tap the **BitLost logo** at the top of the map to return to the picker.
2. **Allow location** — The app will ask for location permission so it can show a blue dot on the map. This helps you find your way to the boulders. The app does not track, store, or share your location.
3. **First launch only** — You'll see a brief beta disclaimer. Tap **I'LL TAKE MY CHANCES** to continue. It won't appear again.

## The map

The map uses official **Swisstopo** tiles (the same maps the Swiss government publishes). You can switch between the standard topographic layer and a satellite/aerial layer using the layer toggle in the menu bar.

- **Pins** represent blocks (boulders). Each pin may contain multiple climbs.
- **Clusters** appear when blocks overlap at the current zoom level. Tap a cluster to zoom in.
- **Blue dot** is you (if you allowed location access).
- **© swisstopo** — Map data is provided by the Swiss Federal Office of Topography.

## Finding climbs

There are several ways to find what you're looking for:

- **Search** — Use the search bar at the top of the map. As soon as you start typing, the climb list opens with the closest matches first, updating live with every keystroke. It searches climb names, grades, block numbers, and area/sector names. Matching sectors and blocks appear as their own tappable results: tap a **SECTOR** row to fly the map to it, or a **BLOCK** row to open that block's climbs. Clear the search to close the list again.
- **All Climbs** — Tap the list icon in the menu bar to browse every climb in the current area, sorted alphabetically.
- **Tap a pin** — Tap a block pin on the map to see all climbs on that block in the bottom sheet.
- **Favorites** — Swipe a climb row **right** to bookmark it. (In the Favorites list, swiping a row right instead removes it.) Access your favorites from the bookmark icon in the menu bar.

## Logging ascents

When you've sent something (or want to remember that you tried):

- **Swipe left** on any climb row in a list (All Climbs, Favorites, or a block's climb list) to open the log sheet.
- **Tap the checkmark** on the selection bar when a climb is selected on the map.
- Choose your **send style** (Flash, Onsight, Redpoint), number of **attempts**, optionally add **notes** and adjust the **date**.
- Tap **LOG IT**.

## Your profile

Tap the person icon in the menu bar to see your climbing stats:

- **Grade pyramid** — A visual breakdown of your sends by grade.
- **Sessions** — Your ascents grouped by day. Each session shows the date, number of sends, and individual ascent details.
- **Edit an ascent** — Tap any ascent to edit its details (style, attempts, notes, date).
- **Delete an ascent** — Long-press an ascent and select **Delete** from the context menu.

## Data accuracy

This app is in beta. The climb data comes from public sources and has been cross-referenced where possible, but:

- **Grades** are consensus grades from public databases and may not match your guidebook.
- **Coordinates** are block-level, not climb-level. They'll get you to the right boulder, not the right face.
- **Some climbs are marked as unverified** — these show a small **?** icon and slightly reduced opacity. Their data hasn't been fully cross-checked.
- **Coverage** is not exhaustive. If your project isn't listed, it doesn't mean it doesn't exist.

If you find errors, please report them — every correction helps.

## Technical details

- **Requires iOS 17.0+**
- Data is stored locally on your device using SwiftData. Nothing is uploaded.
- Location is used only to display the blue dot on the map. No location data is stored or transmitted.
- The app works fully offline once the map tiles have been cached.

## Credits

A Racconnsthaus production — no raccoons were harmed.
