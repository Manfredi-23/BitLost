# BitLost — Content Rights & Sources

This folder is the paper trail for every piece of third-party content BitLost
shows or accesses. Keep it accurate and up to date — if Apple, swisstopo, or a
guidebook publisher ever asks "what gives you the right to use this?", this is
the answer.

> ⚠️ **This is not legal advice.** It is an internal record. Where rights are
> unconfirmed, this folder says so honestly rather than assuming permission.

## App Store Connect — Content Rights answer

When App Store Connect asks about Content Rights, select:

**"Yes — this app contains, shows, or accesses third-party content."**

BitLost displays swisstopo / Swiss Federal Geoportal map tiles and uses
climbing data (names, grades, blocks, coordinates) compiled from external
sources. You then confirm you have the right or permission to use that content.

Do **not** select "No."

## What third-party content BitLost uses

| Content | Source | Rights status | File |
|---|---|---|---|
| Map tiles (base + aerial) | swisstopo WMTS (`wmts.geo.admin.ch`) | Attribution shown ("© swisstopo"). Confirm app/commercial use is covered. | [swisstopo-terms.md](./swisstopo-terms.md) |
| Climb names, grades, blocks, coordinates | Guidebook / another app (per area) | ⚠️ **UNCONFIRMED — see data-sources.md.** May require permission or re-derivation from a licensed/open source. | [data-sources.md](./data-sources.md) |

## Open items before submission

- [ ] Confirm swisstopo terms cover an app that redistributes tiles to end users
      (attribution + any usage-volume / commercial conditions).
- [ ] For each area, document the actual data source and whether you have
      permission to use names/grades/coordinates derived from it.
- [ ] Obtain written permission from any guidebook publisher / app whose data
      was used — or replace that data with self-surveyed / openly-licensed data.
- [ ] File any permission emails in `permissions/`.

## BitLost's mitigating position (your note)

BitLost shows **block-level location information only** — it does not reproduce
official topo lines, route drawings, guidebook photographs, or guidebook page
layouts. It points climbers to where a block is; it is not a substitute for a
guidebook. This reduces, but does not necessarily eliminate, rights concerns
about names/grades/coordinates. See [data-sources.md](./data-sources.md).
