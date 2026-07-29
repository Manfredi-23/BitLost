#!/usr/bin/env python3
"""Build the BitLost Atlas — a self-contained interactive map of the codebase.

Scans the Swift sources, derives the real type-reference graph between files,
inlines the app's own fonts, and writes a single HTML file that needs no
network access to run.

    python3 scripts/atlas/build_atlas.py

Output: docs/bitlost-atlas.html
"""

from __future__ import annotations

import base64
import collections
import csv
import json
import os
import re
import subprocess
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(REPO, "bitLost", "bitLost")
FONTS = os.path.join(REPO, "scripts", "atlas", "fonts")
TEMPLATE = os.path.join(REPO, "scripts", "atlas", "template.html")
OUT = os.path.join(REPO, "docs", "bitlost-atlas.html")

# --- curated metadata -------------------------------------------------------
# Structure is derived from the source; intent is not. These descriptions are
# hand-written from docs/HANDOVER.md and the code itself. Keep them honest.

LAYERS = {
    "entry": {"label": "Entry & data", "blurb": "Boot, container, seeding"},
    "core": {"label": "Core", "blurb": "State machine and design tokens"},
    "screens": {"label": "Screens", "blurb": "Composed surfaces"},
    "components": {"label": "Components", "blurb": "Reusable UI pieces"},
    "map": {"label": "Map", "blurb": "MapKit bridge and annotations"},
    "models": {"label": "Models", "blurb": "SwiftData schema and registries"},
    "framework": {"label": "Apple frameworks", "blurb": "Everything BitLost depends on"},
}

META = {
    "bitLostApp.swift": (
        "entry", "Entry point",
        "Builds the SwiftData container — with a wipe-and-recreate fallback if the store "
        "refuses to open — runs the seeder, then hands off to the splash screen."),
    "SeedData.swift": (
        "entry", "Seeding & migration",
        "CSV to SwiftData, one area at a time, so new areas reach existing installs on "
        "update. Also the in-place coordinate refresh that delivered the field survey "
        "without wiping anyone's favourites or logbook."),
    "AppState.swift": (
        "core", "State machine",
        "The entire UI state in one @Observable: selected area, sheet state, active tab, "
        "map layer, search query, selected climb and block, sort order, one-shot map focus. "
        "Every transition animates through Theme."),
    "Theme.swift": (
        "core", "Design tokens",
        "Two colours, two fonts, three springs. Navigation is calm (sheetSpring, "
        "pillSpring); payoffs overshoot (payoffSpring). The whole app animates from here."),

    "Models/Block.swift": (
        "models", "Boulder",
        "SwiftData model. Number, sector, region, latitude, longitude. Owns its climbs "
        "with a cascade delete."),
    "Models/Climb.swift": (
        "models", "Climb",
        "SwiftData model. Name, Fontainebleau grade, favourite and verified flags. "
        "isSent is derived — a climb is sent when it has ascents."),
    "Models/Ascent.swift": (
        "models", "Logbook entry",
        "SwiftData model. Date, style (flash / onsight / redpoint), attempts, notes. "
        "This is the entire logbook, and it never leaves the device."),
    "Models/BoulderingArea.swift": (
        "models", "Area registry",
        "The six areas as static values: map centre, span, camera boundary, CSV name, "
        "topo credit — and the tagline that greets you on the picker."),
    "Models/AmenityPin.swift": (
        "models", "Amenity",
        "Parking, water, toilet, beer. The non-climbing pins and the keywords that "
        "surface them."),
    "Models/AmenityStore.swift": (
        "models", "Amenity lookup",
        "Hardcoded amenity coordinates plus the keyword search that lets 'beer' find a "
        "pin instead of a climb."),

    "Map/SwisstopoMapView.swift": (
        "map", "The map",
        "UIViewRepresentable around MKMapView. Swisstopo WMTS tiles with "
        "canReplaceMapContent, so Apple's basemap never loads. Contains "
        "OverzoomTileOverlay: past a layer's native max zoom it fetches the parent tile, "
        "crops the right quadrant and scales it up, so the map never goes blank at "
        "boulder level."),
    "Map/BlockAnnotation.swift": (
        "map", "Annotation models",
        "MKPointAnnotation subclasses that carry a Block or an AmenityPin onto the map."),
    "Map/BlockAnnotationView.swift": (
        "map", "Block pin",
        "The chartreuse diamond. Star badge when the block holds a favourite, dimmed when "
        "everything on it is sent, small ? when coordinates are unverified."),
    "Map/ClusterAnnotationView.swift": (
        "map", "Cluster pin",
        "Mocha diamond with a count. Tapping it zooms in rather than doing nothing."),
    "Map/AmenityAnnotationView.swift": (
        "map", "Amenity pin",
        "The small pin for parking, water, toilet and beer."),

    "Components/SearchBar.swift": (
        "components", "Search",
        "Glassmorphic field floating over the map. Typing opens the climb list live and "
        "clearing it closes what search opened."),
    "Components/MenuBar.swift": (
        "components", "Tabs",
        "Three tabs and the layer toggle, with a sliding pill and a staggered cascade in."),
    "Components/SelectionBar.swift": (
        "components", "Selection card",
        "Appears when a climb is selected — log with ✓, dismiss with ✕ — while the map "
        "flies to its block."),
    "Components/ClimbRow.swift": (
        "components", "Climb row",
        "Grade, name, bookmark and sent indicators, verified badge. Swipe left to "
        "favourite, right to log."),
    "Components/LogAscentSheet.swift": (
        "components", "Log sheet",
        "Style, attempts, date, notes, then LOG IT. The payoff spring and the success "
        "haptic live here."),
    "Components/GradePyramid.swift": (
        "components", "Grade pyramid",
        "Sends by grade, growing from the baseline — the one chart in the app."),
    "Components/SectionTitle.swift": (
        "components", "Section heading",
        "The Ojuju heading used across every sheet."),
    "Components/ChevronHint.swift": (
        "components", "Chevron",
        "The breathing chevron that tells you the sheet pulls up, morphing as you drag it."),

    "Screens/SplashScreen.swift": (
        "screens", "Splash & area picker",
        "Chartreuse ground, logo glitch, then the logo slides up to reveal an "
        "alarm-clock wheel of areas. Tapping the logo on the map brings you back here."),
    "Screens/BetaDisclaimerView.swift": (
        "screens", "Disclaimer",
        "First launch only. \"I'LL TAKE MY CHANCES.\""),
    "Screens/TopoCreditView.swift": (
        "screens", "Topo credit",
        "Credits the guidebook each area's data references. Shown on every entry into "
        "an area, not buried in a settings screen."),
    "Screens/MainScreen.swift": (
        "screens", "The one screen",
        "Composes map, search bar, selection bar and bottom sheet into the four-layer "
        "stack. Also owns the edge drawers and LiquidEdgeBlob — the chartreuse blob that "
        "stretches off the screen edge, breathes at idle and bursts on release."),
    "Screens/AllClimbsListView.swift": (
        "screens", "All climbs",
        "Every climb in the area, sortable by grade or A–Z, with live search ranked "
        "closest-match first and sector / block rows that fly the map there."),
    "Screens/FavoritesListView.swift": (
        "screens", "Favourites",
        "Bookmarked climbs. When empty it keeps the map large instead of showing a dead "
        "sheet."),
    "Screens/UserProfileView.swift": (
        "screens", "Profile",
        "Stats grid, grade pyramid, and sessions grouped by day. Tap an ascent to edit, "
        "long-press to delete."),
    "Screens/BlockNavigationView.swift": (
        "screens", "Wayfinder",
        "The right-edge drawer: a compass that points at a chosen block, with live "
        "heading and distance from CoreLocation."),
}

FRAMEWORK_NOTE = {
    "SwiftUI": "Every view in the app.",
    "SwiftData": "Local persistence for Block, Climb and Ascent.",
    "MapKit": "MKMapView, tile overlays, annotation clustering.",
    "CoreLocation": "Coordinates, the user's dot, compass heading.",
    "UIKit": "Annotation views, haptics, keyboard insets.",
    "Foundation": "The standard library surface.",
    "Combine": "Sensor publishing for the wayfinder.",
}

DECL = re.compile(
    r'^\s*(?:@\w+(?:\([^)]*\))?\s*)*'
    r'(?:final\s+|public\s+|private\s+|internal\s+|fileprivate\s+)*'
    r'(struct|class|enum|actor|protocol)\s+([A-Za-z_][A-Za-z0-9_]*)', re.M)
IMPORT = re.compile(r'^\s*import\s+([A-Za-z_][A-Za-z0-9_]*)', re.M)


def strip_noise(text: str) -> str:
    """Remove comments and string literals so they can't fake a reference."""
    text = re.sub(r'//[^\n]*', '', text)
    text = re.sub(r'/\*.*?\*/', '', text, flags=re.S)
    text = re.sub(r'"(?:\\.|[^"\\])*"', '""', text)
    return text


def scan() -> dict:
    paths = []
    for dirpath, _, filenames in os.walk(SRC):
        for name in sorted(filenames):
            if name.endswith(".swift"):
                paths.append(os.path.join(dirpath, name))
    paths.sort()

    source, decls, owner = {}, {}, {}
    for path in paths:
        rel = os.path.relpath(path, SRC)
        text = open(path, encoding="utf-8", errors="replace").read()
        source[rel] = text
        decls[rel] = [{"name": n, "kind": k} for k, n in DECL.findall(text)]
        for entry in decls[rel]:
            owner[entry["name"]] = rel

    nodes, edges = [], []
    frameworks = collections.defaultdict(list)

    for rel in sorted(source):
        if rel not in META:
            raise SystemExit(f"No curated metadata for {rel} — add it to META.")
        layer, role, blurb = META[rel]
        loc = len(source[rel].splitlines())
        imports = sorted(set(IMPORT.findall(source[rel])))
        for fw in imports:
            frameworks[fw].append(rel)
        nodes.append({
            "id": rel, "name": os.path.basename(rel)[:-len(".swift")],
            "layer": layer, "role": role, "blurb": blurb, "loc": loc,
            "types": decls[rel], "imports": imports,
        })

        body = strip_noise(source[rel])
        counts = collections.Counter()
        for type_name, home in owner.items():
            if home == rel:
                continue
            hits = len(re.findall(r'\b%s\b' % re.escape(type_name), body))
            if hits:
                counts[home] += hits
        for target, weight in counts.items():
            edges.append({"source": rel, "target": target, "weight": weight})

    for fw in sorted(frameworks):
        nodes.append({
            "id": "fw:" + fw, "name": fw, "layer": "framework", "role": "Apple framework",
            "blurb": FRAMEWORK_NOTE.get(fw, ""), "loc": 0, "types": [], "imports": [],
            "usedBy": sorted(frameworks[fw]),
        })
        for rel in frameworks[fw]:
            edges.append({"source": rel, "target": "fw:" + fw, "weight": 1, "framework": True})

    return {"nodes": nodes, "edges": edges}


def areas() -> list:
    """Read the shipped CSVs so the dataset numbers can't drift from reality.

    Mirrors SeedData.loadCSV: a row needs a climb name, a block number and a
    non-zero latitude to count, and rows sharing block number + coordinates
    collapse into one Block.
    """
    out = []
    labels = {
        "climbs": ("Chironico", "Leventina, Ticino"),
        "climbs_brione": ("Brione", "Valle Verzasca, Ticino"),
        "climbs_cresciano": ("Cresciano", "Riviera, Ticino"),
        "climbs_gotthard": ("Gotthard", "Gotthard Pass, Ticino / Uri"),
        "climbs_magicwood": ("Magic Wood", "Avers, Graubünden"),
        "climbs_murgtal": ("Murgtal", "Murgtal, St. Gallen"),
    }
    res = os.path.join(SRC, "Resources")
    for stem, (name, region) in labels.items():
        path = os.path.join(res, stem + ".csv")
        rows = open(path, encoding="utf-8", errors="replace").read().splitlines()[1:]
        blocks, climbs = set(), 0
        for row in rows:
            fields = next(csv.reader([row])) if row.strip() else []
            if len(fields) < 6:
                continue
            climb_name, block_number = fields[0], fields[3]
            try:
                lat, lon = float(fields[4]), float(fields[5])
            except ValueError:
                lat, lon = 0.0, 0.0
            if not climb_name or not block_number or lat == 0:
                continue
            climbs += 1
            blocks.add((block_number, lat, lon))
        out.append({"name": name, "region": region, "climbs": climbs, "blocks": len(blocks)})
    out.sort(key=lambda a: -a["climbs"])
    return out


def git(*args: str) -> str:
    try:
        return subprocess.check_output(["git", "-C", REPO, *args], text=True).strip()
    except Exception:
        return ""


def logo() -> str:
    """Inline the real wordmark, recoloured to inherit the surrounding text colour."""
    path = os.path.join(REPO, "design", "BitLost_logo-01_MC_260414.svg")
    svg = open(path, encoding="utf-8").read()
    svg = re.sub(r'<\?xml.*?\?>', '', svg, flags=re.S)
    svg = re.sub(r'<defs>.*?</defs>', '', svg, flags=re.S)
    svg = svg.replace('class="cls-1"', 'fill="currentColor"')
    svg = re.sub(r'\s(id|data-name)="[^"]*"', '', svg)
    svg = svg.replace('<svg ', '<svg role="img" aria-label="BitLost" ', 1)
    return svg.strip()


def font_face(family: str, filename: str, weight: str) -> str:
    blob = open(os.path.join(FONTS, filename), "rb").read()
    b64 = base64.b64encode(blob).decode("ascii")
    return (f"@font-face{{font-family:'{family}';font-weight:{weight};font-style:normal;"
            f"font-display:block;src:url(data:font/woff2;base64,{b64}) format('woff2');}}")


def main() -> None:
    graph = scan()
    code_nodes = [n for n in graph["nodes"] if n["layer"] != "framework"]
    payload = {
        "graph": graph,
        "areas": areas(),
        "stats": {
            "files": len(code_nodes),
            "lines": sum(n["loc"] for n in code_nodes),
            "refs": len([e for e in graph["edges"] if not e.get("framework")]),
            "types": sum(len(n["types"]) for n in code_nodes),
            "packages": 0,
            "commits": len(git("log", "--oneline").splitlines()),
            "commit": git("rev-parse", "--short", "HEAD"),
            "date": git("log", "-1", "--format=%ad", "--date=short"),
        },
        "layers": LAYERS,
    }

    css_fonts = "".join([
        font_face("Ojuju", "Ojuju-Bold.woff2", "700"),
        font_face("PlexMono", "IBMPlexMono-Regular.woff2", "400"),
        font_face("PlexMono", "IBMPlexMono-Bold.woff2", "700"),
    ])

    html = open(TEMPLATE, encoding="utf-8").read()
    html = html.replace("/*__FONTS__*/", css_fonts)
    html = html.replace("<!--__LOGO__-->", logo())
    # ensure_ascii keeps the output byte-safe when opened as a local file with
    # no charset declaration to lean on.
    html = html.replace("/*__DATA__*/", json.dumps(payload, separators=(",", ":")))
    html.encode("ascii")  # fail loudly if a stray non-ASCII character sneaks in

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(html)

    print(f"wrote {os.path.relpath(OUT, REPO)}  "
          f"({len(html) / 1024:.0f} KB · {payload['stats']['files']} files · "
          f"{payload['stats']['refs']} references)")


if __name__ == "__main__":
    sys.exit(main())
