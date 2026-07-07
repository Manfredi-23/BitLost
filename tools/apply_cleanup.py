#!/usr/bin/env python3
"""
apply_cleanup.py — one-shot data cleanup across the BitLost climbs CSVs.

Applies the 2026-07-06 cleanup decided in docs/DATA-AUDIT-all-areas-2026-07-06.md:
  1. Normalize unnamed climbs: placeholder variants -> "Unnamed" (keep A/B/C
     topo labels and "Project").
  2. Grades: empty -> "?"; nonstandard sub-6 letters normalized (4B->4, 5B->5,
     5C->5+, 5B+->5+).
  3. De-dupe byte-identical rows that carry a *real* name (true double-entries;
     identical placeholder rows are kept — they're distinct unnamed problems).
  4. Resolve small internally-split blocks to their majority coordinate
     (Brione #99, Cresciano Danilo, Murgtal Purity #6 & #2). Chironico
     "Schattental fiume" #3/#4 are left alone (two real boulders — flagged).
  5. Murgtal stubs: drop "Duplicate 5" (== block 5); rename "Block ?" ->
     "Selbstbehalt" (its signature line).

Line-oriented so unchanged rows stay byte-identical (minimal diff). Idempotent.
Run from repo root: python3 tools/apply_cleanup.py
"""
import csv, glob, os, io
from collections import Counter, defaultdict

RES = "bitLost/bitLost/Resources"

NORMALIZE = {'no name', 'no-name', 'noname', '...', '....', 'nameless problem',
             'senza nome', '', '?', '??', '???', '-', '—', '–', 'name', 'n/a', 'na'}
GRADE_MAP = {'': '?', '4B': '4', '5B': '5', '5C': '5+', '5B+': '5+'}
LETTER = lambda s: len(s) <= 2 and s[:1].isalpha() and (len(s) == 1 or s[1:].isdigit())
# Blocks whose internal split we collapse to the majority coordinate:
RESOLVE = {('Brione', '99'), ('Danilo', 'No Name'), ('Purity', '6'), ('Purity', '2')}

def parse(line):
    out, cur, q = [], '', False
    for ch in line:
        if ch == '"': q = not q
        elif ch == ',' and not q: out.append(cur); cur = ''
        else: cur += ch
    out.append(cur)
    return out

def serialize(fields):
    return ','.join(f'"{f}"' if (',' in f or '"' in f) else f for f in fields)

def is_real_name(nm):
    # "Unnamed" is excluded so distinct unnamed problems (which normalize to the
    # same label) are never treated as duplicates of each other.
    n = nm.strip().lower()
    return (n not in NORMALIZE and n not in ('unnamed', 'project')
            and not LETTER(nm.strip()))

def majority_coords(rows):
    by_block = defaultdict(Counter)
    for f in rows:
        if len(f) >= 6:
            by_block[(f[2].strip(), f[3].strip())][(f[4], f[5])] += 1
    return {k: c.most_common(1)[0][0] for k, c in by_block.items()}

def process(path):
    raw = open(path, encoding='utf-8').read().split('\n')
    header, body = raw[0], raw[1:]
    parsed = [parse(l) for l in body]
    maj = majority_coords([p for p in parsed if len(p) >= 6])

    stats = Counter()
    seen = set()
    out_lines = [header]
    for orig in body:
        if orig == '' and out_lines and out_lines[-1] == '':
            continue
        f = parse(orig)
        if len(f) < 6:
            out_lines.append(orig)      # keep blank/trailing lines as-is
            continue
        name, grade, area, block = f[0].strip(), f[1].strip(), f[2].strip(), f[3].strip()

        # (5) drop the Murgtal "Duplicate 5" stub (== block 5)
        if area == 'Steibrächer' and block == 'Duplicate 5':
            stats['dropped_duplicate5'] += 1
            continue
        # (3) drop byte-identical real-named duplicate rows
        if orig in seen and is_real_name(name):
            stats['deduped'] += 1
            continue
        seen.add(orig)

        new = list(f)
        # (5) rename "Block ?" -> "Selbstbehalt"
        if area == 'Steibrächer' and block == 'Block ?':
            new[3] = 'Selbstbehalt'; stats['renamed_block'] += 1; block = 'Selbstbehalt'
        # (4) collapse small internal splits to the majority coordinate
        if (area, block) in RESOLVE and (new[4], new[5]) != maj[(area, block)]:
            new[4], new[5] = maj[(area, block)]; stats['coord_resolved'] += 1
        # (2) grade normalization
        if grade in GRADE_MAP and GRADE_MAP[grade] != grade:
            new[1] = GRADE_MAP[grade]; stats['grade_fixed'] += 1
        # (1) unnamed normalization
        if name.lower() in NORMALIZE:
            new[0] = 'Unnamed'; stats['name_normalized'] += 1

        out_lines.append(serialize(new) if new != f else orig)

    open(path, 'w', encoding='utf-8').write('\n'.join(out_lines))
    return stats

def main():
    grand = Counter()
    for p in sorted(glob.glob(os.path.join(RES, '*.csv'))):
        s = process(p)
        if s:
            print(f"{os.path.basename(p):26s} {dict(s)}")
            grand.update(s)
    print(f"\nTOTAL {dict(grand)}")

if __name__ == '__main__':
    main()
