#!/usr/bin/env python3
"""Build the BitLost Activity report — what happened in this repository.

Reads the git history: every commit, what it touched, how many lines of code,
data and documentation moved, and how the dataset grew. Emits one
self-contained HTML file.

    python3 scripts/atlas/build_activity.py

Output: docs/bitlost-activity.html
"""

from __future__ import annotations

import csv
import datetime
import io
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import build_atlas as atlas  # shared font/logo inlining, git helper, releases

REPO = atlas.REPO
TEMPLATE = os.path.join(REPO, "scripts", "atlas", "activity.html")
OUT = os.path.join(REPO, "docs", "bitlost-activity.html")

# Line counts are meaningless for these; they are counted as files touched only.
BINARY = {"pdf", "png", "jpg", "jpeg", "gif", "ttf", "otf", "woff", "woff2", "ico", "zip"}

# Every changed file lands in exactly one bucket.
BUCKETS = {
    "swift": "code",
    "csv": "data",
    "md": "docs",
}
BUCKET_LABELS = {
    "code": "Swift",
    "data": "Climb data",
    "docs": "Documentation",
    "other": "Project & assets",
}

TYPE_LABELS = {
    "feat": "Features",
    "fix": "Fixes",
    "docs": "Documentation",
    "ui": "UI work",
    "data": "Data work",
    "chore": "Chores",
    "merge": "Merges",
    "other": "Uncategorised",
}

CSV_DIR = "bitLost/bitLost/Resources"
TYPE_RE = re.compile(r'^([a-z]+)(\([^)]*\))?:')


def ext_of(path: str) -> str:
    name = path.rsplit("/", 1)[-1]
    return name.rsplit(".", 1)[-1].lower() if "." in name else ""


def classify(subject: str) -> str:
    if subject.startswith("Merge "):
        return "merge"
    match = TYPE_RE.match(subject)
    if match and match.group(1) in TYPE_LABELS:
        return match.group(1)
    return "other"


def climb_rows(blob: str) -> int:
    """Count seedable climbs in a CSV blob, the way SeedData does."""
    rows = 0
    for fields in csv.reader(io.StringIO(blob)):
        if len(fields) < 6:
            continue
        try:
            lat = float(fields[4])
        except ValueError:
            continue
        if fields[0] and fields[3] and lat != 0:
            rows += 1
    return rows


def collect() -> dict:
    raw = atlas.git("log", "--reverse", "--numstat", "--date=short",
                    "--format=\x01%H\x02%ad\x02%an\x02%s")
    commits = []
    current = None
    for line in raw.splitlines():
        if line.startswith("\x01"):
            sha, date, author, subject = line[1:].split("\x02", 3)
            current = {
                "sha": sha[:7], "date": date, "author": author, "subject": subject,
                "type": classify(subject),
                # per bucket: [added, deleted]
                "churn": {"code": [0, 0], "data": [0, 0], "docs": [0, 0], "other": [0, 0]},
                "add": 0, "del": 0, "files": 0, "paths": [],
            }
            commits.append(current)
            continue
        if not line.strip() or current is None:
            continue
        added, deleted, path = (line.split("\t", 2) + ["", "", ""])[:3]
        current["files"] += 1
        current["paths"].append(path)
        if added == "-" or ext_of(path) in BINARY:
            continue
        added, deleted = int(added or 0), int(deleted or 0)
        current["add"] += added
        current["del"] += deleted
        bucket = current["churn"][BUCKETS.get(ext_of(path), "other")]
        bucket[0] += added
        bucket[1] += deleted

    dataset, totals = [], {}
    for commit in commits:
        touched = [p for p in commit["paths"]
                   if p.startswith(CSV_DIR) and p.endswith(".csv")]
        if not touched:
            continue
        for path in touched:
            blob = atlas.git("show", f"{commit['sha']}:{path}")
            totals[path] = climb_rows(blob) if blob else 0
        dataset.append({"date": commit["date"], "climbs": sum(totals.values()),
                        "subject": commit["subject"]})

    return {
        "commits": commits,
        "dataset": dataset,
        "typeLabels": TYPE_LABELS,
        "bucketLabels": BUCKET_LABELS,
    }


def main() -> None:
    payload = collect()
    payload["releases"] = atlas.history()["releases"]

    css_fonts = "".join([
        atlas.font_face("Ojuju", "Ojuju-Bold.woff2", "700"),
        atlas.font_face("PlexMono", "IBMPlexMono-Regular.woff2", "400"),
        atlas.font_face("PlexMono", "IBMPlexMono-Bold.woff2", "700"),
    ])

    html = open(TEMPLATE, encoding="utf-8").read()
    html = html.replace("/*__FONTS__*/", css_fonts)
    html = html.replace("<!--__LOGO__-->", atlas.logo())
    html = html.replace("/*__DATA__*/", json.dumps(payload, separators=(",", ":")))
    html.encode("ascii")

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(html)

    lines = sum(c["add"] + c["del"] for c in payload["commits"])
    print(f"wrote {os.path.relpath(OUT, REPO)}  ({len(html) / 1024:.0f} KB · "
          f"{len(payload['commits'])} commits · {lines:,} lines moved)")


if __name__ == "__main__":
    sys.exit(main())
