# BitLost — Feature Study: Liquid Edge Drawers + 3D Block Navigation

**Date:** 2026-07-03 · **Author:** Claude (feasibility study for Manfredi)
**Status:** Exploration — no code written, no branch. A thinking document.

---

## 1. The idea (as pitched)

Inspired by the way iOS deforms the screen's black edge — a liquid "blob"
bulging inward — near the volume buttons when you touch them.

The original pitch used **finger hover** to reveal an edge blob. Hover isn't
possible on iPhone (see §2), so the mechanic is **touch-driven liquid edge
drawers** instead. Two edges, decided:

- **Right edge → 3D block navigation** — a 3D arrow giving **direction and
  elevation** to a selected block (see the sketch: heading arrow, a big
  "340 mt" readout, a compass ring, and a "selected block" card). **This is now
  the confirmed content of the right page.** Full design in §4.
- **Left edge → back to area selection** — a more discoverable path than the
  logo tap (left = back, right = forward/more).

**Topo credits stay on the map, full stop** — they are *not* moving into a
drawer. (Supersedes the earlier suggestion in this doc.)

---

## 2. Can an iPhone detect a hovering finger? — **No.**

Not on iPhone, and not by any App Store-legal route. The load-bearing finding:

- **The hardware can, but the OS won't tell us.** A capacitive digitizer can
  physically sense a finger a few millimetres off the glass (near-field
  capacitance). Some old Android phones exposed this ("Air View," "floating
  touch"). **Apple surfaces none of that raw capacitance to apps.** A `UITouch`
  is created only once the finger contacts the glass.
- **The "hover" APIs that exist are for pointers, not bare fingers:**
  `UIHoverGestureRecognizer` / `.onHover` / `.hoverEffect` fire for a
  trackpad/mouse pointer (iPad + Magic Keyboard, Mac Catalyst) or Apple Pencil;
  **Apple Pencil hover** is iPad Pro M2+/Air M2 only; Vision Pro uses eye-gaze.
  BitLost is **iPhone-only, portrait** — none apply.
- Any workaround needs **private APIs = App Store rejection.**

**Conclusion:** drop hover as an input. Everything else survives.

### Bonus: what the volume-button effect actually is

That gooey deformation is iOS 26's **Liquid Glass** system rendering, triggered
by the **physical button press** (a touch event, not proximity). System-level;
apps can't invoke it. The inspiration is press-driven, so re-basing on touch is
faithful, not a downgrade.

---

## 3. The buildable shell: touch-driven liquid edge drawers

Instead of hover, the blob reacts to **touch and edge-drag**.

- A thin (~20 pt) invisible strip down each active edge is the gesture target.
- **Drag-in** from the edge → a **yellow metaball blob** stretches out and
  follows the finger (rubber-band, gooey, snaps) — same liquid family as the
  v3.11 morphing chevron, dialled up.
- Past a threshold (or a tap on the blob) → the page slides in.
- Haptics at peek → snap → open (vocabulary already in `Theme`).

**Right edge → 3D navigation** (§4). **Left edge → area selection** (keep the
logo tap too, as a redundant + accessible fallback).

**Discoverability** (the real job hover was doing): a subtle always-present
edge handle that **breathes/pulses** (like `ChevronHint`), and/or a one-time
**peek** on first launch.

---

## 4. The right drawer in depth: 3D block navigation

A compass-style "point me to the boulder" view. Not a map — a **wayfinder**.

### 4.1 What it shows (from the sketch)

- **A 3D directional arrow** that points, in real space, toward the selected
  block — it swings as you rotate the phone, like Find My pointing at an AirTag.
- **A large readout** ("340 mt") — the **distance** to the block, and an
  **elevation delta** (e.g. "↑ 40 m" — the boulder is above/below you).
- **A compass ring** the arrow floats over (the horizontal plane).
- **A "selected block" card** naming the current target (block + sector), with a
  way to change it.

### 4.2 Entry points (your UX)

- **Block already selected → swipe right** → nav opens straight to that block.
- **Swipe right with nothing selected** → a **chooser** first: a search bar to
  pick a **block or a line** (reusing the v3.11/3.12 ranked search we already
  built; picking a line navigates to its block, since coordinates are
  block-level). Then nav.
- From nav, a tap on the "selected block" card returns to the chooser to
  re-target.

### 4.3 Sensors & math — all already within reach

| Need | Source | Status |
|---|---|---|
| User position | `CLLocationManager` (when-in-use) | **already used** for the blue dot |
| Phone heading (which way it faces) | `CLLocationManager.startUpdatingHeading()` → `CLHeading.trueHeading` | new, no extra permission |
| Bearing user→block | great-circle formula from two lat/lon | trivial math |
| Horizontal distance | `CLLocation.distance(from:)` | trivial — this is the "340 mt" |
| Elevation delta | block altitude − device altitude | **needs block elevations** (see 4.4) |

The arrow's on-screen angle = `bearing(user→block) − deviceHeading`. Rotate the
phone, the arrow keeps pointing at the boulder. Tilt it up/down by the vertical
angle `atan2(elevationDelta, distance)`, or just surface the "↑ 40 m" readout.

### 4.4 Elevation data — the one new dependency

Our CSVs have lat/lon but **no elevation**. Two clean options:

- **Bake it (recommended).** swisstopo publishes a free **height service**
  (`api3.geo.admin.ch` height endpoint over their DEM). A one-time script looks
  up every block's altitude and writes a new `elevation` CSV column. Keeps the
  app **fully offline at runtime** and preserves the "Data Not Collected"
  posture (no runtime network calls). Nice swisstopo synergy again.
- Device altitude comes from `CLLocation.altitude` (GPS, ±10–30 m) or barometric
  relative change via `CMAltimeter`. GPS altitude is the weak link, but for
  "≈40 m up" it's directionally fine.

### 4.5 Rendering the 3D arrow

Cheapest → richest:

1. **SwiftUI `.rotation3DEffect` on a stylised 2D arrow** — fast MVP to validate
   the sensor UX; won't have the extruded/ridged look in the sketch.
2. **SceneKit (`SCNView`) — recommended.** Real 3D: an extruded arrow
   (`SCNGeometry` or a bundled `.usdz`), a `SCNTorus` ring, lighting,
   mocha/chartreuse materials. Rotate the arrow node by bearing, tilt by
   elevation. This is exactly the sketch, and it's tractable — the classic
   "compass arrow in 3D" use case. **No AR, no ARKit** — works anywhere,
   battery-friendly.
3. **RealityKit / ARKit (AR mode)** — arrow composited over the live camera,
   AR-walking-directions style. Cooler, but heavier: camera permission, world
   tracking that wobbles under canopy/cliffs, more battery, more failure modes.
   **Recommend as a later optional mode, not v1.**
4. **Metal** — full control, most work. Only if we want custom liquid/refraction
   on the arrow itself.

Optional flourish: `CoreMotion` device attitude (pitch/roll) so the arrow feels
gravity-aware. Not required for a flat compass.

### 4.6 Accuracy & honesty (important for a climbing app)

Bouldering areas sit in **forested valleys under cliffs** — the worst case for
both sensors:

- **GPS** can be ±10–30 m and jumpy there → the arrow will wobble. Smooth
  heading + location with low-pass filters.
- **Compass** needs calibration and is thrown off by metal (via ferrata,
  MagSafe/magnet cases). Watch `CLHeading.headingAccuracy`; show the figure-8
  calibration prompt when it's poor.
- **Frame it as a directional aid, not turn-by-turn** — "the boulder is that
  way, ~340 m, ~40 m up." It gets you to the block; the topo does the rest.
  This matches BitLost's whole ethos and honest voice.
- **Degrade gracefully:** no/low-accuracy location → show distance-only or a
  friendly "can't get a fix here" state instead of a confidently-wrong arrow.

### 4.7 Privacy

No posture change: heading needs **no new permission** beyond the location we
already have; everything stays **on-device**; baking elevations (4.4) keeps
runtime **fully offline**. The "Data Not Collected" label still holds.

---

## 5. How the liquid blob works (edge-drawer shell tech)

Rendering the goo, cheapest → richest:

1. **Custom `Shape` "liquid pull"** *(recommended start).* Two circles joined by
   a smooth bezier "neck" that thins and **snaps** past a threshold — the
   dragged-bubble shape. Deterministic, animatable via `animatableData`; same
   technique as our `ChevronShape`.
2. **`Canvas` metaball** — blurred circles + `addFilter(.alphaThreshold(...))`
   fuse into one liquid mass. Gooiest look, less controllable.
3. **Metal shader** via `.distortionEffect`/`.layerEffect` (iOS 17+) for true
   refraction that bends the map behind the blob. Most premium, most work.
4. **Real Liquid Glass** (`.glassEffect`) — iOS 26+ only (see §6).

**Interaction:** `UIScreenEdgePanGestureRecognizer` or an edge-scoped
`DragGesture`; rubber-band with the `pow(distance, 0.72)` damping already used
on the bottom sheet; snap on distance/velocity; haptics per state change.

---

## 6. iOS version / availability strategy

- **Deployment target: iOS 17.** Real Liquid Glass (`.glassEffect`,
  `GlassEffectContainer`): **iOS 26+.** SceneKit for the 3D arrow: **iOS 17 fine.**
- **Options:** (1) **hand-roll the goo on iOS 17** so every tester gets the same
  look *(recommended)*; (2) `if #available(iOS 26, *)` real glass with a
  hand-rolled fallback (two looks to maintain); (3) raise the floor to iOS 26 —
  **no**, cuts off the install base for a cosmetic API.

---

## 7. Integration risks & requirements

- **Map gesture conflict.** Edge strips overlap `MKMapView`, which greedily
  eats pans. The edge-pan recogniser must win **only** in the thin strip.
  `UIScreenEdgePanGestureRecognizer` is built for this but needs device testing.
- **System gestures.** Bottom edge = Home indicator (reserved). Left/right
  vertical edges are free here (no nav stack). Drawers move horizontally, so
  they don't fight the vertical bottom sheet / search / selection bar.
- **Sensors & battery.** Heading + location updates while the nav view is open;
  stop them when it closes. Non-AR keeps battery reasonable; AR would not.
- **Accessibility.** Edge gestures are invisible to VoiceOver → each drawer must
  also be a real accessible control. The 3D arrow needs a **text equivalent**
  ("Head north-east, 340 m, 40 m up"). Hit targets ≥ 44 pt.
- **Reduce Motion.** Blob → plain slide; the nav arrow is *functional* motion so
  it stays, but offer the numeric/text readout as the calm alternative.

---

## 8. Effort estimate

| Piece | Effort |
|---|---|
| Edge-drawer shell (blob + slide + haptics), option 1 | Moderate — the "juice" |
| Left edge → area selection | Low (logic exists via logo tap) |
| Right chooser (reuse existing ranked search) | Low–Moderate |
| Bake block elevations from swisstopo DEM (one-time script + CSV column) | Low–Moderate (data task) |
| Sensor fusion: heading + bearing + distance + smoothing + calibration UX | Moderate |
| 3D arrow in SceneKit (arrow, ring, materials, rotate/tilt) | Moderate–Substantial |
| Optional AR mode (ARKit) | Substantial — later |

**Suggested phasing** (de-risks the big one):
- **Phase 1:** edge-drawer shell + left=areas + right chooser + a **flat**
  rotating arrow with distance & elevation readouts (SwiftUI, no SceneKit).
  Validates the sensor UX cheaply.
- **Phase 2:** upgrade the flat arrow to the **SceneKit 3D** arrow + ring.
- **Phase 3 (optional):** AR camera mode.

---

## 9. Open questions for Manfredi

1. **Elevation readout:** show it as arrow **tilt**, a **"↑ 40 m" number**, or
   both? (Recommend both.)
2. **Bake elevations** offline (recommended) — OK to add a one-time build script
   + `elevation` CSV column?
3. **AR mode** — worth planning for later, or firmly out of scope?
4. **Phasing** — flat-arrow Phase 1 first (recommended), or straight to SceneKit?
5. **Both edges at once**, or right (nav) first?

---

## 10. Recommendation

Build **touch-driven liquid edge drawers** with **left = back to areas** and
**right = 3D block navigation**, hand-rolled for iOS 17 so every tester sees the
same thing. For the nav view, start with a **flat compass arrow** (distance +
elevation) to prove the sensor feel, then upgrade to the **SceneKit 3D arrow**
from the sketch. Bake block elevations from the swisstopo DEM to stay offline
and private. Frame it honestly as a *directional aid* — it points you at the
block; the topo (still credited on the map) does the rest.
