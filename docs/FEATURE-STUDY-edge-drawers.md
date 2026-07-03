# BitLost — Feature Study: Liquid Edge Drawers

**Date:** 2026-07-03 · **Author:** Claude (feasibility study for Manfredi)
**Status:** Exploration — no code written, no branch. A thinking document.

---

## 1. The idea (as pitched)

Inspired by the way iOS deforms the screen's black edge — a liquid "blob"
bulging inward — near the volume buttons when you touch them.

The pitch: use the touchscreen's sensing to detect where a finger **hovers**
near an edge, and when it nears the **middle of the right edge**, a little
**yellow blob/arrow** oozes out from that edge to signal "you can tap here."
Tapping opens a **new page sliding in from the right** (settings, disclaimers,
whatever we decide).

**Extension (added later):** mirror the same mechanic on the **left edge**,
where dragging it open **returns to the area-selection screen** — a more
discoverable path than tapping the BitLost logo (which isn't obvious).

This document answers: *is the hover part possible, and if not, what's the
best version we can actually ship?*

---

## 2. Can an iPhone detect a hovering finger? — **No.**

Not on iPhone, and not by any App Store-legal route. This is the load-bearing
finding, so here's the full picture:

- **The hardware can, but the OS won't tell us.** A capacitive digitizer can
  physically sense a finger a few millimetres off the glass (near-field mutual
  capacitance). A few old Android phones exposed this — Samsung "Air View,"
  Synaptics "floating touch." **Apple surfaces none of that raw capacitance to
  apps.** A `UITouch` is only created once the finger actually contacts the
  glass and crosses the detection threshold. The near-field signal exists in
  the hardware and is discarded in firmware.
- **The "hover" APIs that exist are for pointers, not bare fingers:**
  - `UIHoverGestureRecognizer` / SwiftUI `.onHover` / `.hoverEffect` — fire for
    a **trackpad/mouse pointer** (iPad + Magic Keyboard, Mac Catalyst) or an
    Apple Pencil. On a normal iPhone with no pointer device, they never fire.
  - **Apple Pencil hover** — iPad Pro M2+/Air M2 only. Pencil, not finger;
    iPad, not iPhone.
  - **Vision Pro** — eye-gaze provides hover, but that's a different platform.
- **BitLost is iPhone-only, portrait.** None of the above apply.
- **Any workaround would need private APIs** to read raw capacitance =
  **guaranteed App Store rejection.**

**Conclusion:** the "finger approaches → blob emerges" *trigger* cannot be
built. We drop hover as an input. Everything else in the idea survives.

### Bonus: what the volume-button effect actually is

That gooey edge deformation is iOS 26's **Liquid Glass** system rendering, and
it is triggered by the **physical button press** — a touch/press event, **not
proximity**. It's system-level; apps can't invoke that specific effect. Note
the inspiration itself is press-driven, so re-basing our feature on **touch**
is faithful to what was admired, not a downgrade.

---

## 3. The buildable design: touch-driven liquid edge drawers

Same delight, different (and better-supported) input. Instead of hover, the
blob reacts to **touch and edge-drag**.

### Right edge — utility drawer

- A thin (~20 pt) invisible strip down the right edge is the gesture target.
- **Touch-down or drag-in** from the edge → a **yellow metaball blob** stretches
  out and **follows the finger** (rubber-band, gooey, snaps). Same liquid
  family as the morphing chevron already shipped in v3.11, dialled up.
- Past a drag threshold (or a tap on the blob) → a **page slides in from the
  right**.
- Haptics at peek → snap → open (we already have the vocabulary in `Theme`).
- **Content: TBD** (Manfredi to decide). Strong candidates: Settings, About,
  the beta disclaimer, and the **swisstopo / topo credits** — the credits home
  would also resolve audit finding #1 (a calm permanent place for credit
  instead of a gate on every area entry).

### Left edge — "back to areas" drawer

- Same mechanic, mirrored. Dragging the **left** edge open → **returns to the
  area-selection screen**.
- Mental model is natural: **left = back, right = forward/more.**
- More discoverable than the logo tap. **Keep the logo tap too** as a redundant
  affordance (and for accessibility) — the drawer is the discoverable path, the
  logo is the fallback.

### Discoverability (the real job "hover" was doing)

Hover was really about *signalling "you can tap here."* We solve that without it:

- A subtle, always-present **edge handle that breathes/pulses** (like
  `ChevronHint`), one per active edge; or
- The blob **peeks out once** on first launch as a coach hint, then tucks away; or
- Contextual auto-peek (e.g., the left "areas" handle peeks the first time you
  land on the map).

---

## 4. How the liquid blob works (technical sketch)

Four ways to render the goo, cheapest → richest:

1. **Custom `Shape` "liquid pull"** *(recommended starting point).* A path of two
   circles joined by a smooth bezier "neck" — the classic dragged-bubble /
   chat-head shape. Parameterise by pull distance; the neck thins as you drag and
   **detaches (snaps)** past a threshold. Fully deterministic, animatable via
   `animatableData` — exactly the technique behind our `ChevronShape` morph, so
   it's familiar ground.
2. **`Canvas` metaball** *(gooiest look).* Draw circles into a `Canvas`, apply
   `GraphicsContext` `.blur(radius:)` then `addFilter(.alphaThreshold(...))` —
   the standard metaball recipe where overlapping blurs fuse into one liquid
   mass. More organic, slightly less controllable.
3. **Metal shader** via `.distortionEffect(_:)` / `.layerEffect(_:)` (iOS 17+)
   for true liquid refraction that bends the map behind the blob. Most premium,
   most work, needs a small MSL shader.
4. **Real Liquid Glass** — `.glassEffect()` / `GlassEffectContainer` with shape
   morphing. **iOS 26+ only** (see §5).

**Interaction:** `UIScreenEdgePanGestureRecognizer` (purpose-built for edge
pulls) or a SwiftUI `DragGesture` scoped to the edge strip. Rubber-band with the
`pow(distance, 0.72)` damping already used on the bottom sheet; snap on a
distance **or** velocity threshold; haptics at each state change. The page can
be an **interactive transition** driven by drag progress (the blob "becomes" the
page) or, simpler, a `.transition(.move(edge: .trailing/.leading))`.

---

## 5. iOS version / availability strategy

The one real gotcha, and the "availability" question to decide:

- **BitLost deployment target: iOS 17.** Real Liquid Glass APIs
  (`.glassEffect`, `GlassEffectContainer`): **iOS 26+.**
- **Options:**
  1. **Hand-roll the goo on iOS 17** *(recommended).* Options 1–3 above all work
     on iOS 17, so **every tester gets the identical look.** Full control.
  2. **Availability-gate:** `if #available(iOS 26, *)` → real Liquid Glass, else
     hand-rolled fallback. More work; two divergent looks to maintain.
  3. **Raise the deployment floor to iOS 26** — **no**, it would cut off most of
     the install base for a cosmetic API.
- **Recommendation:** ship #1 now. Optionally layer #2 later if the real glass
  proves worth the divergence.

---

## 6. Integration risks & requirements

- **Map gesture conflict.** The edge strips overlap `MKMapView`, which greedily
  consumes pans. The edge-pan recogniser must win **only** in the thin edge
  strip and yield everywhere else. `UIScreenEdgePanGestureRecognizer` is designed
  for exactly this and coexists with other recognisers — but it needs testing so
  it never steals the map's panning.
- **System gestures.** Bottom edge = Home indicator (reserved). Left/right
  vertical edges are free on this screen (no navigation stack to trigger the
  system back-swipe). The new drawers move on the **horizontal** axis, so they
  don't fight the vertical bottom sheet, search, or selection bar.
- **Accessibility.** Edge gestures are invisible to VoiceOver, so each drawer
  **must** also be a real accessible element/button (e.g. keep the logo tap for
  areas; add a visible control for the right page). Hit targets ≥ 44 pt.
- **Reduce Motion.** Fall back to a plain slide with no goo, consistent with the
  rest of the app.

---

## 7. Effort estimate

| Piece | Effort |
|---|---|
| Side page + slide-in transition | Low (≈ a day) |
| Liquid blob that stretches with the finger (option 1) | Moderate — the "juice" |
| Left/right edge-pan wiring without breaking the map | Moderate — needs device testing |
| Metal-shader refraction (option 3) | Higher — optional polish |
| Discoverability handle + first-run peek | Low |

Nothing here is research-risky; it's all standard UIKit/SwiftUI plus animation
craft in the same family as work already shipped.

---

## 8. Open questions for Manfredi

1. **What goes in the right page?** (Settings? About? Credits? Disclaimer? A mix?)
2. **Both edges at once, or right-first?** Left = area selection is well-defined;
   right is waiting on Q1.
3. **Keep the logo tap** as well as the left drawer? (Recommended: yes, for
   redundancy + accessibility.)
4. **Availability:** hand-roll for all (recommended) or gate real Liquid Glass
   for iOS 26? (See §5.)

---

## 9. Recommendation

Drop "hover," keep everything else. Build **touch-driven liquid edge drawers**:
**left = back to areas**, **right = utility page**, each with a breathing handle
for discoverability, hand-rolled so every tester sees the same thing on iOS 17.
You keep 100% of the delight you're chasing and lose only an input method the
iPhone fundamentally cannot provide.
