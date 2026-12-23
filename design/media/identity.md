# Identity

Covers the logo, wordmark, lockups, app icon and favicon, and how the mark behaves in each medium.

## The mark

One continuous stroke writes `muni`, and the **i-dot is the flame.** The mark is the system's principle in a single shape: everything is line, and one thing is lit.

- **Files:**
  - `assets/logos/muni-logo-{dark,light}.svg`
  - `web/public/images/muni-logo-*.svg`
  - `electronics/brand/muni-logo.svg`

  All three sets are identical.
- **Geometry:** viewBox `-60 -60 880 400`; four paths; stroke width 40; round caps and joins; i-dot `circle cx=740 cy=30 r=28`.
- **Clear space:** one i-dot diameter (56 units) on every side. The viewBox padding of 60 already provides it.
- **Minimum size:**
  - screen: 48 px tall
  - print: 8 mm wide
  - silk: the 8 mm footprint
  - Below that, use the i-dot alone (favicon).

## Color

| ground | mark | i-dot |
|---|---|---|
| dark (`#0b0907`, black, matte black mask) | `#ff6600` (the primary use) | `#ff6600` |
| paper / light | `#1a140e` | `#d45500`, the flame's light-background shade |
| orange | `#000000` | `#000000` |
| one-color (silk, laser, emboss, fax) | single color | same color |
| copper | bare ENIG, gold footprint | same |

muon's rule "no orange wordmark" applies inside the muon OS, where orange means focus. Everywhere else, the Muni mark is the brand's one licensed use of the flame as identity.

## Never

- Recolor the mark in a family neon.
- Add effects: outline, shadow, glow, gradient.
- Rotate, stretch or re-letter it.
- Set it smaller than the minimum.
- Put it on busy imagery without a `scrim`.
- Use a second orange element next to it.

## Wordmark and lockups

- **Wordmark:** lowercase `muni` in Plex Sans 600 at −0.02em (S2; v1 used Berkeley Mono 700). Use it only where the drawn mark can't render, such as plain text or a terminal.
- **Lockup:** mark + `Municipal Robotics` in Plex Mono 600 tracked caps, `label`, baseline-aligned to the mark's base, separated by one i-dot diameter.
- **Product lockups:** mark + product name in sentence case (or Title Case for hardware, S6). Never the mark colored as the product.

## Icon and favicon

The i-dot alone: a `#ff6600` circle at 56 % of the tile on a `#0b0907` square (radius 0; platforms add their own masks).
- SVG
- 32 px `favicon.ico`
- 180 px `apple-touch-icon`
- 512 px for the PWA and OG

The SVG exists (`design/site/public/icon.svg`, used by the design site). muni.works has no favicon yet.

## Sound and motion

The mark draws on as one stroke (2.4 s), then the i-dot lands on the E4 · C4 · G3 chord (motion.md).

## State

- The web header (`Header.tsx`) uses uppercase "MUNICIPAL ROBOTICS"; it should be tracked caps in Plex Mono, per the lockup.
- The PCB logo footprints exist (`muni.pretty`); only limb-controller places one, as gold copper.
