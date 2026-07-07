#!/usr/bin/env python3
"""
osm_crosscheck.py — compare a BitLost climbs CSV against OpenStreetMap.

Why: some BitLost blocks share a single sector-centroid coordinate instead of
an individual per-block point (see docs/DATA-AUDIT-murgtal-2026-07-04.md). If a
boulder is mapped on OSM we can borrow its precise coordinate / confirm ours.

This must be run somewhere with internet access (e.g. your Mac) — the CI/agent
sandbox blocks the Overpass API. Pure standard library, no pip install needed.

Usage:
    python3 tools/osm_crosscheck.py                      # defaults to Murgtal
    python3 tools/osm_crosscheck.py bitLost/bitLost/Resources/climbs_murgtal.csv
    python3 tools/osm_crosscheck.py <csv> --radius 80    # match radius (m)

Output:
    1. Every climbing feature OSM knows in the area (name, coords, tags).
    2. Per CSV block: nearest OSM feature + distance, flagged if far / missing.
    3. Name matches: CSV block/climb name ≈ OSM name, with the coordinate delta
       (the actionable bit — copy OSM's coord if yours is a coarse centroid).
"""
import csv, sys, math, json, argparse, difflib, urllib.parse, urllib.request
from collections import defaultdict

OVERPASS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
    "https://overpass.osm.ch/api/interpreter",   # Swiss mirror
]

def haversine(a, b):
    R = 6371000.0
    la1, lo1, la2, lo2 = map(math.radians, [a[0], a[1], b[0], b[1]])
    dla, dlo = la2 - la1, lo2 - lo1
    x = math.sin(dla/2)**2 + math.cos(la1)*math.cos(la2)*math.sin(dlo/2)**2
    return 2 * R * math.asin(math.sqrt(x))

def load_csv(path):
    """area -> block -> {'coord': (lat,lon) most common, 'climbs': [(name,grade)]}"""
    with open(path, newline='', encoding='utf-8') as f:
        rows = list(csv.reader(f))
    blocks = defaultdict(lambda: {'coords': defaultdict(int), 'climbs': []})
    lats, lons = [], []
    for r in rows[1:]:
        if len(r) < 6:
            continue
        name, grade, area, block = r[0].strip(), r[1].strip(), r[2].strip(), r[3].strip()
        try:
            lat, lon = float(r[4]), float(r[5])
        except ValueError:
            continue
        key = (area, block)
        blocks[key]['coords'][(lat, lon)] += 1
        blocks[key]['climbs'].append((name, grade))
        lats.append(lat); lons.append(lon)
    for v in blocks.values():
        v['coord'] = max(v['coords'].items(), key=lambda kv: kv[1])[0]
    bbox = (min(lats)-0.003, min(lons)-0.003, max(lats)+0.003, max(lons)+0.003)
    return blocks, bbox

def fetch_osm(bbox):
    s, w, n, e = bbox
    q = (f'[out:json][timeout:60];('
         f'nwr["sport"="climbing"]({s},{w},{n},{e});'
         f'nwr["climbing"]({s},{w},{n},{e});'
         f'nwr["natural"="stone"]({s},{w},{n},{e});'
         f');out center tags;')
    data = urllib.parse.urlencode({'data': q}).encode()
    last = None
    for url in OVERPASS:
        try:
            print(f"… querying {url}", file=sys.stderr)
            req = urllib.request.Request(url, data=data,
                                         headers={'User-Agent': 'BitLost-crosscheck/1.0'})
            with urllib.request.urlopen(req, timeout=90) as resp:
                return json.load(resp)
        except Exception as ex:
            last = ex
            print(f"  failed: {ex}", file=sys.stderr)
    raise SystemExit(f"All Overpass mirrors failed. Last error: {last}")

def osm_elements(payload):
    out = []
    for el in payload.get('elements', []):
        if el['type'] == 'node':
            lat, lon = el.get('lat'), el.get('lon')
        else:
            c = el.get('center', {}); lat, lon = c.get('lat'), c.get('lon')
        if lat is None:
            continue
        tags = el.get('tags', {})
        out.append({'id': f"{el['type']}/{el['id']}", 'lat': lat, 'lon': lon,
                    'name': tags.get('name', ''), 'tags': tags})
    return out

def norm(s):
    return ''.join(ch for ch in s.lower() if ch.isalnum())

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('csv', nargs='?',
                    default='bitLost/bitLost/Resources/climbs_murgtal.csv')
    ap.add_argument('--radius', type=float, default=80.0,
                    help='flag a block if no OSM feature within this many metres')
    args = ap.parse_args()

    blocks, bbox = load_csv(args.csv)
    print(f"\nCSV: {args.csv}")
    print(f"blocks: {len(blocks)}  bbox(S,W,N,E): "
          f"{bbox[0]:.4f},{bbox[1]:.4f},{bbox[2]:.4f},{bbox[3]:.4f}")

    payload = fetch_osm(bbox)
    els = osm_elements(payload)
    named = [e for e in els if e['name']]
    print(f"\nOSM returned {len(els)} climbing/stone features "
          f"({len(named)} carry a name).\n")

    print("=" * 72)
    print("1) EVERY NAMED OSM FEATURE IN THE AREA")
    print("=" * 72)
    for e in sorted(named, key=lambda x: x['name'].lower()):
        extra = {k: v for k, v in e['tags'].items()
                 if k in ('climbing', 'sport', 'climbing:grade:fb', 'natural')}
        print(f"  {e['name']:<34s} {e['lat']:.6f},{e['lon']:.6f}  {e['id']:<12s} {extra}")

    print("\n" + "=" * 72)
    print(f"2) PER-BLOCK NEAREST OSM FEATURE (flagged if > {args.radius:.0f} m or none)")
    print("=" * 72)
    for (area, block), v in sorted(blocks.items(), key=lambda kv: (kv[0][0], str(kv[0][1]))):
        coord = v['coord']
        if els:
            nearest = min(els, key=lambda e: haversine(coord, (e['lat'], e['lon'])))
            d = haversine(coord, (nearest['lat'], nearest['lon']))
            flag = "  ⚠ FAR/none" if d > args.radius else ""
            nm = nearest['name'] or nearest['id']
            print(f"  [{area} #{block}] {coord[0]:.6f},{coord[1]:.6f} "
                  f"-> {d:6.0f} m to '{nm}'{flag}")
        else:
            print(f"  [{area} #{block}] no OSM features at all")

    print("\n" + "=" * 72)
    print("3) NAME MATCHES  (CSV block/climb name ≈ OSM name)  — Δ = how far apart")
    print("=" * 72)
    osm_by_norm = {}
    for e in named:
        osm_by_norm.setdefault(norm(e['name']), e)
    osm_norms = list(osm_by_norm.keys())
    seen = set()
    for (area, block), v in blocks.items():
        candidates = [str(block)] + [c[0] for c in v['climbs']]
        for cand in candidates:
            nc = norm(cand)
            if len(nc) < 4:
                continue
            hit = difflib.get_close_matches(nc, osm_norms, n=1, cutoff=0.86)
            if hit:
                e = osm_by_norm[hit[0]]
                d = haversine(v['coord'], (e['lat'], e['lon']))
                key = (area, str(block), e['id'])
                if key in seen:
                    continue
                seen.add(key)
                print(f"  '{cand}' [{area} #{block}] {v['coord'][0]:.6f},{v['coord'][1]:.6f}"
                      f"  ≈ OSM '{e['name']}' {e['lat']:.6f},{e['lon']:.6f}  Δ={d:.0f} m")
    print("\nDone. For coarse (centroid-shared) blocks, a close name match with a"
          "\nsmall Δ means you can adopt OSM's coordinate as the precise one.")

if __name__ == '__main__':
    main()
