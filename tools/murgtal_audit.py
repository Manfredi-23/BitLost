#!/usr/bin/env python3
"""
murgtal_audit.py — deterministic internal/geometric audit of a BitLost climbs CSV.

Read-only. Reuses the same quote-safe CSV parsing and haversine as
tools/osm_crosscheck.py. Prints a full summary to stdout and writes a per-block
markdown table (default: docs/murgtal-per-block-table.md) so the ~130-row table
is generated, never hand-typed.

Usage:
    python3 tools/murgtal_audit.py
    python3 tools/murgtal_audit.py bitLost/bitLost/Resources/climbs_murgtal.csv docs/murgtal-per-block-table.md
"""
import csv, sys, math, re
from collections import defaultdict, Counter

# Standard Fontainebleau boulder grades. Below 6 there are no letters.
STD_GRADE = re.compile(r'^(?:[1-5]\+?|[6-9][ABC]\+?)$')
SUB6_LETTER = re.compile(r'^[1-5][ABC]\+?$')   # non-standard (5A/5B/5C…) — flag, don't condemn
PLACEHOLDER = {'', '?', '??', '...', 'no name', 'noname', 'name', 'senza nome'}

def haversine(a, b):
    R = 6371000.0
    la1, lo1, la2, lo2 = map(math.radians, [a[0], a[1], b[0], b[1]])
    dla, dlo = la2 - la1, lo2 - lo1
    x = math.sin(dla/2)**2 + math.cos(la1)*math.cos(la2)*math.sin(dlo/2)**2
    return 2 * R * math.asin(math.sqrt(x))

def block_sort_key(sector, block):
    m = re.match(r'^(\d+)', block)
    return (sector, 0, int(m.group(1)), block) if m else (sector, 1, 0, block)

def load(path):
    with open(path, newline='', encoding='utf-8') as f:
        rows = list(csv.reader(f))
    header, body = rows[0], rows[1:]
    recs = []
    for i, r in enumerate(body):
        if len(r) < 6:
            recs.append({'line': i+2, 'bad': True, 'raw': r}); continue
        try:
            lat, lon = float(r[4]), float(r[5])
        except ValueError:
            lat = lon = None
        recs.append({'line': i+2, 'bad': False, 'name': r[0].strip(),
                     'grade': r[1].strip(), 'sector': r[2].strip(),
                     'block': r[3].strip(), 'lat': lat, 'lon': lon})
    return header, recs

def main():
    csv_path = sys.argv[1] if len(sys.argv) > 1 else 'bitLost/bitLost/Resources/climbs_murgtal.csv'
    out_path = sys.argv[2] if len(sys.argv) > 2 else 'docs/murgtal-per-block-table.md'
    header, recs = load(csv_path)
    good = [r for r in recs if not r['bad'] and r['lat'] is not None]

    sectors = sorted({r['sector'] for r in good})
    # block -> records
    blocks = defaultdict(list)
    for r in good:
        blocks[(r['sector'], r['block'])].append(r)

    # representative coord per block = most common among its climbs
    rep = {}
    for k, items in blocks.items():
        c = Counter((round(r['lat'], 6), round(r['lon'], 6)) for r in items)
        rep[k] = c.most_common(1)[0][0]

    # centroid sharing: within a sector, how many blocks land on each coord
    coord_blocks = defaultdict(set)
    for (sec, blk), coord in rep.items():
        coord_blocks[(sec, coord)].add(blk)

    print(f"CSV: {csv_path}")
    print(f"climbs={len(good)}  blocks={len(blocks)}  sectors={len(sectors)}")
    bad = [r for r in recs if r['bad']]
    if bad:
        print(f"  ⚠ {len(bad)} unparseable rows: {[r['line'] for r in bad]}")

    # ---- 1. per-sector resolution ----
    print("\n== 1. COORDINATE RESOLUTION PER SECTOR ==")
    print(f"{'sector':13s}{'blocks':>7}{'climbs':>7}{'coords':>7}{'c/blk':>7}  worst-share")
    sector_stat = {}
    for sec in sectors:
        bl = [k for k in blocks if k[0] == sec]
        nclimbs = sum(len(blocks[k]) for k in bl)
        coords = {rep[k] for k in bl}
        shares = [(len(v), c) for (s, c), v in coord_blocks.items() if s == sec]
        worst = max(shares) if shares else (0, None)
        sector_stat[sec] = (len(bl), nclimbs, len(coords), worst[0])
        cpb = len(coords)/len(bl) if bl else 0
        print(f"{sec:13s}{len(bl):7d}{nclimbs:7d}{len(coords):7d}{cpb:7.2f}  "
              f"{worst[0]} blocks on {worst[1]}")

    # ---- 2. grades ----
    print("\n== 2. GRADES ==")
    gc = Counter(r['grade'] for r in good)
    empty = [r for r in good if r['grade'] == '']
    proj = [r for r in good if r['grade'] == '?']
    sub6 = [r for r in good if SUB6_LETTER.match(r['grade'])]
    other = [r for r in good if r['grade'] and r['grade'] != '?'
             and not STD_GRADE.match(r['grade']) and not SUB6_LETTER.match(r['grade'])]
    print(f"empty={len(empty)}  project('?')={len(proj)}  "
          f"nonstandard sub-6 letter (5A/5B/5C…)={len(sub6)}  other-invalid={len(other)}")
    print("  empty-grade climbs:")
    for r in empty:
        print(f"    line {r['line']}: '{r['name']}' [{r['sector']} #{r['block']}]")
    if sub6:
        print("  nonstandard sub-6 letter grades:")
        for r in sub6:
            print(f"    line {r['line']}: '{r['grade']}'  ({r['name']}) [{r['sector']} #{r['block']}]")
    if other:
        print("  other-invalid grades:")
        for r in other:
            print(f"    line {r['line']}: '{r['grade']}'  ({r['name']}) [{r['sector']} #{r['block']}]")
    print("  grade histogram:", dict(sorted(gc.items())))

    # ---- 3. structural: dual scheme, stubs, name/block collisions ----
    print("\n== 3. STRUCTURE / DUPLICATES / STUBS ==")
    all_climb_names = {r['name'].lower() for r in good}
    for sec in sectors:
        numeric = sorted([k[1] for k in blocks if k[0] == sec and k[1].isdigit()], key=int)
        named = sorted([k[1] for k in blocks if k[0] == sec and not k[1].isdigit()])
        if numeric and named:
            print(f"[{sec}] MIXED ids — numeric={len(numeric)} named={len(named)}: {named}")
    print("  blocks whose id is ALSO a climb name (possible stub to merge):")
    for (sec, blk) in sorted(blocks, key=lambda k: block_sort_key(*k)):
        if blk.lower() in all_climb_names and not blk.isdigit():
            print(f"    [{sec} #{blk}]  ({len(blocks[(sec,blk)])} climbs)")
    print("  blocks flagged in their own id (duplicate/unknown):")
    for (sec, blk) in blocks:
        if re.search(r'duplicate|\?|destroyed|removed', blk, re.I):
            print(f"    [{sec} #{blk}]  ({len(blocks[(sec,blk)])} climbs)")

    # ---- 4. internal coordinate disagreement ----
    print("\n== 4. BLOCKS WHOSE CLIMBS DISAGREE ON COORDINATE ==")
    for (sec, blk), items in sorted(blocks.items(), key=lambda kv: block_sort_key(*kv[0])):
        cs = {(round(r['lat'], 6), round(r['lon'], 6)) for r in items}
        if len(cs) > 1:
            cl = list(cs)
            d = max(haversine(cl[i], cl[j]) for i in range(len(cl)) for j in range(i+1, len(cl)))
            print(f"    [{sec} #{blk}] {len(items)} climbs across {len(cs)} spots, up to {d:.0f} m")

    # ---- 5. name quality ----
    ph = [r for r in good if r['name'].lower() in PLACEHOLDER]
    print(f"\n== 5. PLACEHOLDER / EMPTY CLIMB NAMES: {len(ph)} ==")
    print("  ", Counter(r['name'] for r in ph))

    # ---- write per-block table ----
    lines = ["# Murgtal — per-block table\n",
             f"_Generated by `tools/murgtal_audit.py` from `{csv_path}`. "
             f"{len(good)} climbs · {len(blocks)} blocks · {len(sectors)} sectors._\n",
             "`Share` = how many blocks in the sector sit on this exact point "
             "(1 = its own point; >1 = collapsed onto a shared sector centroid). "
             "`Spread` = metres between a block's own climbs when they disagree. "
             "`OSM→` is filled after the OSM cross-check.\n",
             "| Sector | Block | Lat | Lon | Climbs | Share | Spread m | Grade flags | OSM→ |",
             "|---|---|---|---|--:|--:|--:|---|---|"]
    for (sec, blk) in sorted(blocks, key=lambda k: block_sort_key(*k)):
        items = blocks[(sec, blk)]
        lat, lon = rep[(sec, blk)]
        share = len(coord_blocks[(sec, (lat, lon))])
        cs = {(round(r['lat'], 6), round(r['lon'], 6)) for r in items}
        spread = 0
        if len(cs) > 1:
            cl = list(cs)
            spread = round(max(haversine(cl[i], cl[j]) for i in range(len(cl)) for j in range(i+1, len(cl))))
        gflags = []
        ne = sum(1 for r in items if r['grade'] == '')
        if ne: gflags.append(f"{ne} empty")
        for r in items:
            if r['grade'] and r['grade'] != '?' and not STD_GRADE.match(r['grade']):
                gflags.append(f"{r['grade']}?")
        share_str = f"**{share}**" if share > 1 else "1"
        lines.append(f"| {sec} | {blk} | {lat:.6f} | {lon:.6f} | {len(items)} | "
                     f"{share_str} | {spread or ''} | {', '.join(gflags)} | |")
    with open(out_path, 'w', encoding='utf-8') as f:
        f.write("\n".join(lines) + "\n")
    print(f"\nWrote per-block table -> {out_path}")

if __name__ == '__main__':
    main()
