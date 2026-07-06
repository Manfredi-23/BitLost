#!/usr/bin/env python3
"""
data_audit.py — cross-area cleanup audit of every bundled BitLost climbs CSV.

Read-only. Quantifies the "odd naming / unnamed / not clean" categories per file
so a cleanup can be planned with real numbers. Pure standard library.

Usage: python3 tools/data_audit.py
"""
import csv, glob, os, re, math
from collections import defaultdict, Counter

RES = "bitLost/bitLost/Resources"
CH_LAT, CH_LON = (45.75, 47.95), (5.85, 10.65)
STD_GRADE = re.compile(r'^(?:[1-5]\+?|[6-9][ABC]\+?)$')
SUB6_LETTER = re.compile(r'^[1-5][ABC]\+?$')
# Names that carry no real identity.
PLACEHOLDER = {'', '?', '??', '???', '...', '....', '-', '—', '–', 'no name',
               'noname', 'no-name', 'name', 'senza nome', 'sn', 'nn', 'na',
               'n/a', 'unnamed', 'project', 'sitzstart', 'nameless problem'}
# Single/double letters used as topo labels rather than names.
LETTER_LABEL = re.compile(r'^[A-Za-z]\d?$')

def hav(a, b):
    R = 6371000.0
    la1, lo1, la2, lo2 = map(math.radians, [a[0], a[1], b[0], b[1]])
    x = math.sin((la2-la1)/2)**2 + math.cos(la1)*math.cos(la2)*math.sin((lo2-lo1)/2)**2
    return 2*R*math.asin(math.sqrt(x))

def is_unnamed(nm):
    n = nm.strip().lower()
    return n in PLACEHOLDER or bool(LETTER_LABEL.match(nm.strip()))

def looks_like_grade(nm):
    return bool(STD_GRADE.match(nm.strip()) or SUB6_LETTER.match(nm.strip()))

def audit(path):
    rows = list(csv.reader(open(path, newline='', encoding='utf-8')))
    body = [r for r in rows[1:] if len(r) >= 6]
    name = os.path.basename(path)

    unnamed, oddname, name_is_grade = [], [], []
    empty_g, sub6_g, other_g, proj_g = [], [], [], []
    blocks = defaultdict(list)
    for i, r in enumerate(rows[1:]):
        if len(r) < 6:
            continue
        nm, gr, ar, bl = r[0].strip(), r[1].strip(), r[2].strip(), r[3].strip()
        ln = i + 2
        if is_unnamed(nm):
            unnamed.append((ln, nm, ar, bl))
        elif len(nm) <= 2 or not any(c.isalnum() for c in nm):
            oddname.append((ln, nm, ar, bl))
        if nm and looks_like_grade(nm):
            name_is_grade.append((ln, nm, ar, bl))
        if gr == '':
            empty_g.append((ln, nm))
        elif gr == '?':
            proj_g.append((ln, nm))
        elif SUB6_LETTER.match(gr):
            sub6_g.append((ln, gr, nm))
        elif not STD_GRADE.match(gr):
            other_g.append((ln, gr, nm))
        try:
            blocks[(ar, bl)].append((float(r[4]), float(r[5]), nm))
        except ValueError:
            pass

    # duplicate names within a block (split real vs placeholder)
    dup_real, dup_ph = 0, 0
    for items in blocks.values():
        c = Counter(n.lower() for _, _, n in items)
        for n, k in c.items():
            if k > 1:
                if n in PLACEHOLDER or LETTER_LABEL.match(n):
                    dup_ph += 1
                else:
                    dup_real += 1

    # coordinate issues
    out_range = swapped = 0
    for items in blocks.values():
        for la, lo, _ in items:
            if not (CH_LAT[0] <= la <= CH_LAT[1] and CH_LON[0] <= lo <= CH_LON[1]):
                if CH_LAT[0] <= lo <= CH_LAT[1] and CH_LON[0] <= la <= CH_LON[1]:
                    swapped += 1
                else:
                    out_range += 1
    internal_split = []
    for (ar, bl), items in blocks.items():
        cs = {(round(la, 6), round(lo, 6)) for la, lo, _ in items}
        if len(cs) > 1:
            cl = list(cs)
            d = max(hav(cl[i], cl[j]) for i in range(len(cl)) for j in range(i+1, len(cl)))
            internal_split.append((d, ar, bl))
    # centroid collapse: blocks sharing an identical coord with others
    coord_blocks = defaultdict(set)
    for (ar, bl), items in blocks.items():
        rep = Counter((round(la, 6), round(lo, 6)) for la, lo, _ in items).most_common(1)[0][0]
        coord_blocks[(ar, rep)].add(bl)
    collapsed = sum(len(v) for v in coord_blocks.values() if len(v) > 1)

    # stub/duplicate blocks
    all_names = {n.lower() for items in blocks.values() for _, _, n in items}
    stub_blocks = [bl for (ar, bl) in blocks
                   if re.search(r'duplicate|\?|destroyed|removed', bl, re.I)]

    print(f"\n{'='*72}\n{name}  ({len(body)} climbs, {len(blocks)} blocks)\n{'='*72}")
    print(f"  UNNAMED / placeholder / letter-label names : {len(unnamed)}")
    print(f"  odd/short/punctuation-only names           : {len(oddname)}")
    print(f"  name looks like a grade (data error)       : {len(name_is_grade)}")
    print(f"  empty grades                               : {len(empty_g)}")
    print(f"  project '?' grades                         : {len(proj_g)}")
    print(f"  nonstandard sub-6 letter grades (5A/5B/5C) : {len(sub6_g)}")
    print(f"  other invalid grades                       : {len(other_g)}  {[g for _,g,_ in other_g][:12]}")
    print(f"  duplicate names in a block  real / placeholder : {dup_real} / {dup_ph}")
    print(f"  coords out-of-range / swapped              : {out_range} / {swapped}")
    print(f"  blocks split internally (climbs disagree)  : {len(internal_split)}"
          f"  worst: {sorted(internal_split, reverse=True)[:3]}")
    print(f"  blocks collapsed on a shared point         : {collapsed}")
    print(f"  stub/duplicate-labelled blocks             : {len(stub_blocks)}  {stub_blocks[:8]}")
    return dict(climbs=len(body), unnamed=len(unnamed), oddname=len(oddname),
                empty_g=len(empty_g), other_g=len(other_g), sub6=len(sub6_g),
                proj=len(proj_g), dup_real=dup_real, collapsed=collapsed,
                outrange=out_range, swapped=swapped, stub=len(stub_blocks),
                split=len(internal_split))

def main():
    tot = Counter()
    for p in sorted(glob.glob(os.path.join(RES, '*.csv'))):
        for k, v in audit(p).items():
            tot[k] += v
    print(f"\n{'#'*72}\nTOTALS across all areas\n{'#'*72}")
    for k in ('climbs','unnamed','oddname','empty_g','proj','sub6','other_g',
              'dup_real','collapsed','split','outrange','swapped','stub'):
        print(f"  {k:12s}: {tot[k]}")

if __name__ == '__main__':
    main()
