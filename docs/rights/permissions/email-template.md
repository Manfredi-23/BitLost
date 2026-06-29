# Permission-Request Email Template

A short, honest request to a guidebook publisher / app owner / data compiler for
permission to use climbing data (names, grades, block locations) in BitLost.

Tips before sending:
- Send from a real name and address, not a no-reply alias.
- Keep it short. Rights holders get vague "can I use your stuff" emails all the
  time; specificity and honesty stand out.
- Attach or link a screenshot of the app so they can see exactly what you mean.
- One ask per email. Don't bury the request.
- If you don't hear back in ~2 weeks, send one polite follow-up, then move on to
  a different data source rather than assuming silence = yes (it doesn't).

Replace everything in `[brackets]`.

---

## Template A — Guidebook publisher / author

**Subject:** Permission to reference [AREA] block locations in a small climbing app

Hi [Name / Publisher],

I'm [Your Name], the (one-person) developer of **BitLost**, a small iOS app that
helps boulderers find their way to climbing blocks in [region, e.g. Ticino &
Graubünden]. It's currently in private beta with a handful of testers and is
[free / not yet commercial].

I'd love to include [AREA] in the app, and your guidebook *[Guidebook Title]* is
the best source I know for it. Before going any further I wanted to ask
permission directly.

To be clear about scope — BitLost would only show **block-level location
information**: a pin on a map for each block, its number, and the problem names
and grades. It does **not** reproduce your topo lines, route drawings, photos,
descriptions, or page layouts, and it isn't meant to replace the guidebook —
if anything I'd happily point people to it.

Specifically, I'm asking whether you'd be willing to let me use:
- problem **names and grades** for [AREA], and
- approximate **block coordinates**,

with clear attribution to *[Guidebook Title]* / [Publisher] in the app.

I'm very open to how this works for you — attribution wording, a link to buy the
guidebook, a usage limit, a licence fee, or a simple "yes, with credit." If it's
a no, that's completely fine and I'll leave [AREA] out.

Thanks for the work you've put into documenting these areas — it's the reason any
of this exists.

Best,
[Your Name]
[email] · [optional: app link / TestFlight / website]

---

## Template B — App owner / online database (e.g. a climbing platform)

**Subject:** Permission / licence to use [AREA] route data in a small app

Hi [Team / Name],

I'm [Your Name], an independent developer building **BitLost**, a small iOS app
that helps boulderers navigate to blocks in [region]. It's in private beta with
a few testers right now.

I'd like to include problem **names, grades, and block locations** for [AREA].
I know data like this is often covered by your terms of use, so rather than
assume anything, I wanted to ask directly: **is there a way to use this data
with your permission** — an API, a data licence, a partnership, or written
consent with attribution?

For scope: BitLost only shows block-level pins on a map plus names and grades.
It does not copy your descriptions, photos, topos, ratings, or page/screen
layouts.

If there's a proper channel for this (licensing, API access, a data agreement),
I'm happy to follow it. And if the answer is no, I understand and will source
the data elsewhere.

Thanks for your time,
[Your Name]
[email] · [optional: app link]

---

## After you get a reply

- Save the reply (PDF/`.eml`/screenshot) in this `permissions/` folder.
- Add a row to the log in `permissions/README.md`.
- Update the area's "Permission held?" box in `../data-sources.md`.
- A "yes" in email is worth keeping; a "no" or silence means use a different
  source for that area.
