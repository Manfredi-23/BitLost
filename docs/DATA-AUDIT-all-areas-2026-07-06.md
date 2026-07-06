# Full data audit — all areas (cleanup pass)

**Date:** 2026-07-06 · **Branch:** `2026-07-06/v3.16-data-cleanup`
**Scope:** all 6 bundled CSVs — **5,984 climbs** across 1,384 blocks.
Reproduce: `python3 tools/data_audit.py`

## Per-area summary

| Area | climbs | unnamed | empty grade | odd grade | projects `?` | dup names (real) | split blocks | stubs | collapsed coords |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Chironico (`climbs.csv`) | 1895 | 157 | 1 | 0 | 0 | 6 | 2 | 0 | 0 |
| Brione | 665 | 27 | 0 | 0 | 0 | 8 | 1 | 0 | 0 |
| Cresciano | 1117 | 203 | 0 | 0 | 15 | 15 | 1 | 0 | 0 |
| Gotthard | 478 | 70 | 0 | 0 | 1 | 5 | 0 | 0 | 0 |
| Magic Wood | 1159 | 3 | 0 | 0 | 0 | 15 | 0 | 0 | 0 |
| Murgtal | 670 | 54 | 18 | 8 | 0 | 0 | 2 | 3 | 57 |
| **Total** | **5984** | **514** | **19** | **8** | **16** | **49** | **6** | **3** | **57** |

**Good news:** zero out-of-range coordinates, zero swapped lat/lon across all
5,984 climbs. The data is geographically sound; this is a *tidiness* pass, not a
correctness rescue.

## The big one — 514 "unnamed" climbs (8.6%)

Every one is a **real boulder problem** the topo author left unnamed:

| count | value |
|--:|---|
| 341 | `No Name` (182) + `No name` (159) — same thing, case-split |
| 96 | `...` |
| 53 | single-letter topo labels `A` `B` `C` `D` `E` `F` `X` `C5` |
| 14 | `Project` |
| ~10 | `Nameless problem`, `Senza nome`, `Noname`, `??`, blank … |

These aren't junk to discard lightly — they're climbable lines. Two clean paths:
- **Normalize (keep everything):** unify the placeholder variants to one label
  ("Unnamed"); keep the `A`/`B`/`C` labels (they distinguish several unnamed
  problems on one block). Guide stays complete; lists look consistent.
- **Delete:** remove all 514. Cleaner lists, but the map/guide loses 514 real
  boulders. **← your call (see question).**

## Other cleanup items (mostly safe)

- **Grades:** 19 empty (18 Murgtal + 1 Chironico `La barbonessa`), 8 nonstandard
  sub-6 letter grades (all Murgtal: `4B`, `5B`×3, `5C`×2, and the likely-typo
  **`5B+`**). The **16 `?` projects** (Cresciano/Gotthard) are legitimate
  unclimbed projects — keep as-is.
- **Duplicate names within a block:** 49 real repeats (plus ~114 placeholder
  repeats that the normalize step folds in). Candidates for de-duping exact rows.
- **Internally-split blocks (6):** climbs under one block number sitting apart.
  Worst is **Chironico `Schattental fiume #3` (209 m) & `#4` (214 m)** — almost
  certainly a coordinate typo or two boulders sharing a number. Others: Brione
  #99 (43 m), Cresciano `Danilo` (29 m), Murgtal Purity #6/#2 (15–25 m).
- **Stub / duplicate blocks (3, Murgtal):** `Duplicate 5`, `Block ?`,
  `Destroyed/removed boulders`.
- **Coordinate resolution (Murgtal only):** 57 blocks still collapsed on sector
  centroids — needs a field survey (OSM already exhausted; see
  `DATA-AUDIT-murgtal.md`). Out of scope for a naming/tidiness cleanup.

## Proposed plan (pending your answers)

1. Apply the chosen **unnamed** policy across all 6 files.
2. Fix grades: repair `5B+`, normalize the sub-6 letters, resolve empty grades.
3. De-dupe exact duplicate rows within blocks.
4. Resolve the 6 split blocks to one coordinate each (flagging Schattental fiume
   for your eye — it may be two real boulders).
5. Reconcile the 3 Murgtal stub blocks.
6. Re-run `data_audit.py` to confirm a clean bill, bump `bundledDataVersion` so
   installs refresh, commit per-area.
