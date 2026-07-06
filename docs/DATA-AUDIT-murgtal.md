# Murgtal climb-data audit (thorough)

**Date:** 2026-07-06 · **File:** `bitLost/bitLost/Resources/climbs_murgtal.csv`
**Scope:** 670 climbs · 130 blocks · 7 sectors (Steinbock, Purity, Steibrächer,
Entlinge, Humorist, Zahlstelle, See).
_Supersedes the first-pass `DATA-AUDIT-murgtal-2026-07-04.md`._

Reproduce any number below with:
```bash
python3 tools/murgtal_audit.py        # internal + geometric audit (this report)
python3 tools/osm_crosscheck.py       # OSM cross-check (run on your Mac — see §9)
```

---

## 1. Headline

The CSV is **structurally sound** — it parses cleanly (quoted names with commas
are handled), no swapped or out-of-Switzerland coordinates, grades are almost all
valid, and every point falls inside the Murgtal valley (bbox `47.0734–47.1111 N,
9.1960–9.2148 E`, ~4.2 km × 1.4 km — correct).

The one real problem is **coordinate resolution**:

> **59 of 130 blocks (45%) did not have their own coordinate** — they sat stacked
> on a single shared *sector-centroid* point. The OSM cross-check fixed 2;
> **57 remain**.

Because each `Block` carries one `latitude`/`longitude` that drives **both** the
map pin **and** the new 3D block-navigation, those blocks (a) merge into one
un-separable MapKit cluster per sector and (b) make the nav arrow point every one
of them at the same spot.

**The OSM cross-check (§9, now run) confirms the good data is accurate but shows
OSM only covers Murgtal sparsely** — it repaired 2 blocks and validated the rest;
the remaining 57 will need a short field survey.

Everything else is minor: a handful of grade quirks, a few stub/duplicate blocks,
and two blocks whose own climbs disagree on position by 15–25 m.

---

## 2. Coordinate resolution per sector

`c/blk` = distinct coordinates ÷ blocks. 1.0 = every block has its own point.

| Sector | blocks | climbs | distinct coords | c/blk | worst collapse |
|---|--:|--:|--:|--:|---|
| Purity | 9 | 72 | 9 | **1.00** | none (but 2 blocks internally split — §5) |
| See | 24 | 132 | 18 | 0.75 | 7 blocks on `47.074277, 9.196167` |
| Steinbock | 11 | 63 | 8 | 0.73 | 4 blocks (1,2,5,7) on `47.110788, 9.210620` |
| Steibrächer | 52 | 270 | 29 | 0.56 | **24 blocks** on `47.105778, 9.214164` |
| Humorist | 10 | 33 | 5 | 0.50 | 6 blocks on `47.100768, 9.210156` |
| Zahlstelle | 14 | 55 | 8 | 0.57 | 7 blocks on `47.091704, 9.208468` (was 9; #6 & #9 fixed via OSM — §9) |
| Entlinge | 10 | 45 | 2 | 0.20 | **9 of 10 blocks** on `47.103693, 9.211258` |

**What this looks like block-by-block** (see `docs/murgtal-per-block-table.md` for
all 130): the collapse is *interleaved*, not whole-sector. In Steibrächer, blocks
2–5 each have their own surveyed point while 1 and 6 fall back to the centroid —
so someone GPS'd part of the sector and the rest inherited the sector marker.

The **named** blocks are your good data: See's `"1 - MacGyver"`, `"20 - Batman"`,
etc. each carry a precise, individual point. The collapsed blocks are almost all
**bare-numeric** leftovers.

**Fix priority** (most blocks to recover, worst ratio first):
**Steibrächer (24) → Entlinge (9) → Zahlstelle (9) → See (7) → Humorist (6) →
Steinbock (4).**

---

## 3. Structural issues

### 3a. `See` runs two block schemes at once
Bare numeric `1–10` **and** named `"1 - MacGyver" … "8 - The Big Lebowski"`
coexist. The named set is precise and well-placed; the bare-numeric set is mostly
on the centroid. They are **not** simple duplicates of each other (different
climbs), but the numbering overlaps confusingly (there's a `1` and a
`"1 - MacGyver"`). Worth unifying onto the named scheme.

### 3b. Explicit stub / duplicate blocks
| Block | climbs | note |
|---|--:|---|
| `Steibrächer #Duplicate 5` | 6 | id literally says "duplicate" — reconcile against Steibrächer #5 |
| `Steibrächer #Block ?` | 2 | unknown block — needs identification |
| `See #David vs. Goliath` | 2 | on the centroid, and `David vs. Goliath` is already a climb in `See #14` — likely folds into #14 |
| `See #Destroyed/removed boulders` | 9 | a catch-all bucket on the centroid — fine as an archive, but not a real location |
| `See #Feuerstelle` | 1 | single climb on the centroid — probably belongs to a neighbouring block |

### 3c. Blocks named after a signature climb (this is fine)
`Zahlstelle #Big Ben` (12 climbs), `#No Chipperfield`, `#Sex & the City`,
`Purity #Crack Blocks` — these are proper, well-populated blocks named after their
proudest line (a normal topo convention), **not** stubs. They only surface in
tooling because the block id equals a climb name.

### 3d. Label wart
The map draws `annotation.title = "Block \(block.number)"`, so these render
literally as **"Block Duplicate 5"**, **"Block Destroyed/removed boulders"**,
**"Block ?"**. Cleaning up 3b also cleans these up.

---

## 4. Grades

Overall healthy: the distribution peaks at 6A–6C (60/63/64 climbs) and tapers
sensibly to 8C — a believable spread for a real sector.

- **18 empty grades.** Most are topo letter-labels (`A`/`B`/`C`/`D`, `??`) for
  unnamed variations, but three are real named routes with no grade —
  **`"Work hard, play hard"`** & **`"Samwise Gamgee"`** (Steinbock #7) and
  **`"Ein Volvo im Kieswerk"`** (Steibrächer #Duplicate 5). Decide: grade them or
  mark as project.
- **8 non-standard sub-6 letter grades** — Font has no letters below 6, so these
  read oddly: `4B` (Purity #Crack Blocks), **`5B+`** (Steibrächer #9, climb `"E"`),
  `5B` ×3 (Steibrächer #19, Entlinge #3, Humorist #1), `5C` ×2 (See #14, See
  #Destroyed). `5B+` is almost certainly a typo (either `6B+` or `5+`). The rest
  may be a deliberate local easy-grade convention — confirm.
- No other invalid grades; **no `?`/project grades** in Murgtal.

---

## 5. Blocks whose own climbs disagree on coordinate

Only two, both in Purity — some climbs on the sector point, some on a proper
block point:

- **`Purity #6`** — 7 climbs across 2 spots, up to **25 m** apart.
- **`Purity #2`** — 3 climbs across 2 spots, up to **15 m** apart.

Pick one point per block (the non-centroid one is likely correct).

---

## 6. Name quality

Only **4 placeholder climb names** (`?` ×2, `??` ×2) — very clean for a
660-climb topo. Umlauts and special characters (ü, ö, ä, é) are intact throughout.

---

## 7. Geometric plausibility

No coordinate is swapped, zero, or outside Switzerland. All 670 points sit within
the Murgtal valley envelope, and sector centroids run S→N down the valley
(See ≈ 47.074 at the lake, up through Zahlstelle, Humorist, Entlinge, Steibrächer,
Purity, to Steinbock ≈ 47.111) — geographically coherent.

---

## 8. User-facing impact (why this matters in the app)

- **Map:** 57 blocks (was 59, pre-OSM-fix) share a coordinate with at least one
  other block, so MapKit clusters them into a single pin per centroid that
  **cannot be separated even at full zoom** — you can't tap the individual block.
  (`Map/SwisstopoMapView.swift`)
- **3D navigation:** the arrow and distance derive from the block's single point
  (`Screens/BlockNavigationView.swift`), so all 24 collapsed Steibrächer blocks
  navigate to the identical spot — the feature can't tell them apart.
- **Labels:** the stub blocks show as `Block Duplicate 5` / `Block ?` etc.

---

## 9. OSM cross-check — results

Ran `tools/osm_crosscheck.py` against live Overpass. **OSM's climbing coverage of
Murgtal is thin: 18 features total, only 6 named.** So OSM is not the wholesale
fix we hoped — but it delivers two things.

### 9a. It validates the good coordinates ✅
Every block that already has its *own* surveyed point lands right on an OSM
boulder: the individually-placed Steibrächer blocks sit **3–15 m** from OSM stone
polygons, **Humorist #1/#2 at 0–1 m**, Purity **~17 m** from the OSM `purity`
node. Your field survey, where it happened, is accurate.

### 9b. Two concrete coordinate corrections (name-matched, high confidence) — ✅ APPLIED 2026-07-06 (`bundledDataVersion` → 3)
Both are Zahlstelle blocks that were dumped on the sector centroid
`47.091704, 9.208468`; OSM names the actual boulder:

| Block | Climbs (identity) | Current (centroid) | OSM boulder | New coordinate | Δ |
|---|---|---|---|--:|--:|
| `Zahlstelle #6` | Wichtel, **Kobold**, Kobold von 3, Gute Fee | 47.091704, 9.208468 | `kobold` | **47.093278, 9.209722** | 199 m |
| `Zahlstelle #9` | **21 Jump Street** (only climb) | 47.091704, 9.208468 | `21 jump street` | **47.092801, 9.209434** | 142 m |

Both new points sit naturally among Zahlstelle's already-surveyed blocks (Big Ben
47.0938, Riffel 47.0927, Sex & the City 47.0926), so the moves are geographically
consistent.

### 9c. What OSM can't fix
- **See, Steinbock, Entlinge, most of Humorist** — essentially unmapped on OSM
  (nearest features 150 m–1.4 km away). No help; these need a field survey.
- **The 24 collapsed Steibrächer blocks** — OSM *does* have many boulders mapped
  there, but they're **unnamed** and under OSM's **own numbering** (its "Block 11"
  is nearest our #12, not #11), so blocks can't be matched automatically. A
  human map-match or a field trip is required.
- OSM also lists a boulder `Religion is für den typen…` at `47.086046, 9.201533`
  that matches nothing in the CSV — possibly a spot you haven't catalogued.

**Bottom line:** the two Zahlstelle corrections are **applied** (CSV + data
version 3). The remaining ~57 collapsed blocks need a short return field trip to
GPS (the `"N - Name"` scheme in See shows the pattern to follow) — OSM can't help
there.

---

## 10. Also worth a glance (non-Murgtal)

From the cross-file sweep: **Chironico** `climbs.csv` has `Schattental fiume #3`
and `#4` with climbs ~**200 m** apart under one block number — a coordinate typo
or two boulders sharing a number. Everything else (Brione, Cresciano, Gotthard,
Magic Wood) is clean apart from expected `?`/project grades and placeholder names.
