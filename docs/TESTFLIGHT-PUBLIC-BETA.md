# BitLost — Public TestFlight Pre-fill Guide

Everything to enter in App Store Connect to open the public beta, in the order
the screens ask for it. Values match the app as built: v3.10 data,
`com.bitlost.app`, iOS 17+, iPhone-only, portrait, no accounts, no data
collection.

Pages already live:

- **Privacy policy:** https://www.raccoonsthaus.com/bitlost-privacy
- **Marketing page:** https://www.raccoonsthaus.com/bitlost

---

## 0. Before you upload the build

- [ ] Bump the build number: `CURRENT_PROJECT_VERSION` 2 → **3** (both configs
      in the project settings). Every upload needs a higher build number.
      Keep `MARKETING_VERSION` at **1.0** — the in-app "v3.10" splash line is
      internal versioning, not the App Store version.
- [ ] Archive: Xcode → Product → Destination "Any iOS Device (arm64)" →
      Product → Archive → Distribute App → App Store Connect → Upload.
- [ ] Export compliance never prompts: `ITSAppUsesNonExemptEncryption = NO`
      is already declared in the project.

## 1. App record (skip if it already exists)

App Store Connect → My Apps → **+** → New App

| Field | Value |
|---|---|
| Platform | iOS |
| Name | BitLost |
| Primary Language | English (U.S.) |
| Bundle ID | `com.bitlost.app` |
| SKU | `bitlost-ios` |
| User Access | Full Access |

## 2. App Information (General section)

| Field | Value |
|---|---|
| Name | BitLost |
| Subtitle (30 chars max) | `Find your way to the boulders` |
| Primary Category | Sports *(matches `LSApplicationCategoryType` already in the binary)* |
| Secondary Category | Travel *(optional)* |
| Content Rights | **Yes — it contains, shows, or accesses third-party content** |

Content Rights is **Yes** because of swisstopo tiles + compiled climb data —
this is the answer prescribed by [`rights/README.md`](./rights/README.md).

> ⚠️ A public TestFlight link is public distribution. The per-area source
> record in [`rights/data-sources.md`](./rights/data-sources.md) still has open
> TODOs — close them (or accept the risk consciously) before sharing the link
> widely.

**Age rating questionnaire:** answer **None** to everything → expected **4+**.
One judgement call: the map has a beer/pub amenity pin. A POI icon is normal
for 4+ map apps; if you'd rather be conservative, mark alcohol references as
"Infrequent/Mild" and accept the higher rating.

## 3. App Privacy section

Not strictly required for TestFlight (it is for App Store submission), but
fill it now while it's fresh:

| Field | Value |
|---|---|
| Privacy Policy URL | `https://www.raccoonsthaus.com/bitlost-privacy` |
| "Do you or your third-party partners collect data from this app?" | **No** → label shows **Data Not Collected** |

Why "No" is the honest answer under Apple's definition of *collect*
(= transmitted off-device and retained):

- Location is when-in-use, drawn on the map **on-device only**, never
  transmitted.
- No accounts, analytics, ads, or tracking SDKs.
- Favorites/ascents live in a local SwiftData store.
- swisstopo tile requests transmit an IP transiently to serve the request —
  that's not "collection" by the app, and the policy discloses it anyway.

## 4. TestFlight → Test Information

Required before any external testing. TestFlight tab → Test Information:

| Field | Value |
|---|---|
| Beta App Description | *(text below)* |
| Feedback Email | `manfredi@raccoonsthaus.com` |
| Marketing URL | `https://www.raccoonsthaus.com/bitlost` |
| Privacy Policy URL | `https://www.raccoonsthaus.com/bitlost-privacy` |

**Beta App Description — copy/paste:**

> BitLost is a bouldering map for Switzerland: 5,984 climbs on 1,390 blocks
> across six areas — Brione, Chironico, Cresciano, Gotthard, Magic Wood and
> Murgtal — on official swisstopo maps. Find the block, favorite the line,
> log the send. No account, no tracking: everything stays on your phone.
>
> This is a beta. Block positions are field-checked, but climbing data can
> still contain errors — use your judgement (and a real guidebook) out there.
> Climbing is dangerous; BitLost only tells you where the rocks are.

## 5. Beta App Review Information

TestFlight tab → Test Information → Beta App Review Information:

| Field | Value |
|---|---|
| First Name | Manfredi |
| Last Name | Calamai |
| Phone | *(your reachable number, with country code)* |
| Email | `manfredi@raccoonsthaus.com` |
| Sign-in required | **Off** — the app has no accounts |

**Review Notes — copy/paste:**

> BitLost is an offline bouldering guide for Switzerland. No account or
> sign-in — the full climb dataset ships in the app bundle. Location
> permission is optional (when-in-use) and only draws the user's position on
> the map; nothing is collected or transmitted (see privacy policy). Map tiles
> load from the Swiss Federal Geoportal (wmts.geo.admin.ch) with © swisstopo
> attribution shown in-app. First launch shows a safety disclaimer and
> per-area topo credits. iPhone-only, portrait.
>
> Quick test path: pick an area on the splash screen → tap a diamond pin on
> the map → log an ascent with the ✓ button.

## 6. External group + public link

1. TestFlight → External Testing → **+** → group name e.g. `Public Beta`.
2. Add the new build (1.0, build 3) to the group → answer "no sign-in
   required" → **Submit for Beta App Review**. The first external build gets
   a light review, typically within a day or two.
3. Once approved: **Enable Public Link** on the group. Optionally cap testers
   (limit is 10,000).
4. Put the public link on the marketing page
   (https://www.raccoonsthaus.com/bitlost).

## 7. What to Test (per build)

Testers see this in TestFlight for the build. For build 3 / v3.10:

> All 1,390 block positions were re-surveyed in the field for this build.
> When you're at a boulder: does the pin match where you're standing? Also
> worth exercising: favorites (swipe in All Climbs), logging ascents, both
> map layers (base/aerial), and search. Report anything odd to
> manfredi@raccoonsthaus.com or via TestFlight feedback.

## 8. Final checks

- [ ] Privacy page opens in a **private browser window** with no login and no
      cookie wall — Apple's reviewer must be able to reach it. *(Couldn't be
      verified from the build environment; the site rejects proxy traffic.)*
- [ ] Marketing page shows a way to contact you.
- [ ] Latest Apple Developer Program agreements accepted (App Store Connect →
      Business / Agreements) — a stale agreement silently blocks TestFlight
      submissions.
- [ ] Content-rights TODOs in `docs/rights/` closed or consciously accepted.
