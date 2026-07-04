# Climb-data audit — Murgtal (and a cross-CSV sweep)

**Date:** 2026-07-04
**Trigger:** "apparently on OpenStreetMap there are some climbs well mapped — can
you check my CSVs are correct? I'm mostly concerned about Murgtal."

## TL;DR

- **I could not reach OpenStreetMap from the build environment.** The agent
  sandbox's network policy is an allow-list; every Overpass mirror
  (`overpass-api.de`, `overpass.kumi.systems`, `overpass.osm.ch`) plus
  `api.openstreetmap.org` / Nominatim return **403 CONNECT** at the proxy. So the
  live OSM cross-check has to run on your Mac — I built you a one-command tool
  for it: [`tools/osm_crosscheck.py`](../tools/osm_crosscheck.py).
- **The CSV files parse cleanly** — quoting is correct (names with commas like
  `"Work hard, play hard"` are properly quoted, and the app's `parseCSVLine`
  honours quotes). No swapped lat/lon, nothing outside Switzerland.
- **The real Murgtal issue is coordinate *resolution*, not correctness.** Your
  well-surveyed blocks have precise individual points; but **large parts of
  several sectors collapse many blocks onto one shared sector-centroid point.**
  That's exactly where OSM could upgrade you — and it directly degrades the new
  3D block-navigation (many blocks would point the arrow at the same spot).

---

## 1. Coordinate resolution per Murgtal sector

`coords/block` near 1.0 = every block has its own point (good). Well below 1.0 =
blocks are sharing points.

| Sector       | blocks | climbs | distinct coords | coords/block | verdict |
|--------------|-------:|-------:|----------------:|-------------:|---------|
| Steinbock    | 11 | 63  | 8  | 0.73 | mostly good; blocks **1,2,5,7** share one point |
| Purity       | 9  | 72  | 9  | 1.00 | good, but blocks **2 & 6 are internally split** (climbs 15–25 m apart) |
| Steibrächer  | 52 | 270 | 29 | 0.56 | **24 blocks pinned to one point** `47.105778, 9.214164` |
| Entlinge     | 10 | 45  | 2  | 0.20 | **9 of 10 blocks on one point** `47.103693, 9.211258` — essentially unsurveyed |
| Humorist     | 10 | 33  | 5  | 0.50 | 6 blocks on one point `47.100768, 9.210156` |
| Zahlstelle   | 14 | 55  | 6  | 0.43 | 9 blocks on one point `47.091704, 9.208468` |
| See          | 24 | 132 | 18 | 0.75 | named blocks are precise; 7 stub blocks on the centroid |

**Interpretation.** The **named blocks** (`"1 - MacGyver"`, `"2 - Bleausard"`,
… `"20 - Batman"` in See; the named Steibrächer/Steinbock blocks) each carry
their own surveyed coordinate — that's your good field data. The **bare-numeric
leftover blocks** in Entlinge, Steibrächer, Zahlstelle, Humorist (and the See
stubs) mostly inherited the **sector centroid**, so on the map and in navigation
they all stack on a single pin.

Priority order for a coordinate pass: **Entlinge → Steibrächer → Zahlstelle →
Humorist**, then the See stubs and Steinbock 1/2/5/7.

---

## 2. Structural inconsistencies (worth a human eye)

- **`See` has a double block scheme.** Bare numeric `1`–`10` *and* named
  `"1 - MacGyver"`…`"8 - The Big Lebowski"` coexist. The **named ones are the
  real, precise blocks**; several bare-numeric entries (`10, 11, 15, 16, 21`)
  and the stubs `"David vs. Goliath"`, `"Feuerstelle"` sit on the sector
  centroid and look like un-merged remnants. Note `David vs. Goliath` and
  `Feuerstelle` are **also climb names** (in blocks `14` and elsewhere) — the
  stub blocks probably should fold into their real block.
- **`Steibrächer` has a `"Duplicate 5"` block and a `"Block ?"` block** — the
  label literally flags a known duplicate; both sit on the shared centroid.
- **Mixed block-number convention** (numeric vs. named) within a single file in
  `See`, `Zahlstelle` (`Big Ben`, `No Chipperfield`, `Riffel-Block`,
  `Sex & the City`), `Steibrächer`, `Purity` (`Crack Blocks`). Not a bug — the
  app treats `block_number` as a string — but it makes block labels inconsistent.

## 3. Grades

- **18 empty grades in Murgtal.** Most are topo letter-labels (`A`, `B`, `C`,
  `D`) for unnamed problems, but a few are real routes with no grade:
  `"Work hard, play hard"` & `"Samwise Gamgee"` (Steinbock #7),
  `"Ein Volvo im Kieswerk"` (Steibrächer). These render as a blank grade chip.
  Decide: fill them, or mark as project/unknown.
- **1 invalid grade:** line 228, climb `"E"` graded **`5B+`** — not a Font grade
  (below 6 there are no letters). Likely `6B+` or `5+`.

---

## 4. Cross-CSV sweep (the other areas, briefly)

| File | empty grade | odd grade | blocks w/ climbs on split coords | notes |
|------|:-----------:|:---------:|:--------------------------------:|-------|
| `climbs.csv` (Chironico) | 1 (`La barbonessa`, Deliverance #8) | 0 | **2 — big** | Schattental fiume **#3 (209 m)** and **#4 (214 m)**: one block number spans 200 m — either a coordinate typo or two boulders sharing a number |
| `climbs_brione.csv` | 0 | 0 | 1 (Brione #99, 43 m) | clean |
| `climbs_cresciano.csv` | 0 | 15 `?` (all "Project") | 1 (Danilo, 29 m) | `?` grades are unclimbed projects — fine |
| `climbs_gotthard.csv` | 0 | 1 `?` (Project) | 0 | clean |
| `climbs_magicwood.csv` | 0 | 0 | 0 | cleanest file |

"Duplicate climb names within a block" show up in every file but are almost all
placeholder names (`no name`, `...`) on genuinely-unnamed problems — benign. A
handful are real repeats (e.g. Champagne `"la banda dal fil da fer"` ×3 in
Cresciano) worth a glance.

**The one non-Murgtal item worth acting on:** Chironico's **Schattental fiume #3
and #4** each have climbs ~200 m apart under a single block number.

---

## 5. How to run the OSM cross-check (on your Mac)

```bash
cd ~/BitLost
python3 tools/osm_crosscheck.py                    # Murgtal by default
# or any file:
python3 tools/osm_crosscheck.py bitLost/bitLost/Resources/climbs_cresciano.csv
```

No dependencies (standard library only). It prints:

1. **Every named climbing feature OSM has** in the sector's bounding box.
2. **Per block → nearest OSM feature + distance**, flagging blocks with nothing
   within ~80 m (your coarse centroid blocks will light up here).
3. **Name matches** — where a CSV block/climb name ≈ an OSM name, with the
   coordinate delta. A close name + small Δ means you can **adopt OSM's precise
   coordinate** for a block that's currently on the centroid.

If you'd rather I run it, re-open this session in an environment whose network
policy allows `overpass-api.de`, or paste the tool's output back here and I'll
turn the matches into concrete CSV coordinate edits.
