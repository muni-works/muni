# Print

Covers research papers, the vision, datasheets, manuals, one-pagers, decks, business cards and labels. Everything is set in Typst on US Letter.

## Setup

```typst
#import "/design/dist/rhym.typ": *   // rhym-dark, rhym-light, rhym-flame, rhym-neon, rhym-family, rhym-size, rhym-caps, rhym-dot
```

Fonts: the 12 IBM Plex OTFs (OFL), passed with `--font-path`. Typst reads each Plex weight as a separate family, so `weight: 600` alone prints Regular. Use `rhym-sans-strong`, `rhym-sans-medium`, `rhym-mono-strong` and `rhym-mono-medium`. Today each paper carries its own identical copy of the fonts. The target is one shared `paper/fonts/plex/`.

## Two stocks

| stock | used for | bg / text / label | flame |
|---|---|---|---|
| **dark** (screen-first PDF) | research papers, vision, decks | `#0b0907` / `#e8e1d2` / `#a08d70` | `#ff6600` (the papers still use `#ff5f00`) |
| **light** (paper you print) | datasheets, manuals, cards, labels, anything that goes through a printer | `#f3eee4` (or white stock) / `#1a140e` / `#655644` | `#d45500` on screen; spot orange CMYK `0 70 100 0`, nearest Pantone 1505 C (proof it) |

Rule: if it will be printed on an office printer, use the light stock. A full-bleed `#0b0907` page wastes toner and goes muddy.

## Page

- **Research template** (the current house style, from `paper/vision/vision.typ:156-200`):
  - Letter, single column. Margins x 1.85 in, top 1.1 in, bottom 1.05 in. Wide figures may break into the margin by up to 1.15 in.
  - Header from page 2: title in tracked caps on the left, "Municipal Robotics" on the right.
  - Footer: `Rev 1.0 · Month YYYY` / `05 / 25` / doc type.
- **Cover:** margins 0.75 / 0.7 / 0.65 in.
  1. Top rule "Municipal Robotics · Research".
  2. Logo.
  3. Art. The cover's one flame lives here.
  4. Title in Plex Sans 600 at 44 pt, −0.02em.
  5. A 2 pt rule at 22 % width in `label`.
  6. Subtitle at 13 pt in `label`.
  7. Byline in caps.
- **Datasheets and one-pagers:** light stock, margins 0.5 in, the same type ladder.

## Type ladder (pt)

| step | size | use |
|---|---|---|
| xs | 6.5 | labels, header/footer, table heads (mono caps +0.12em) |
| sm | 7.5 | table body, captions |
| body | 9 | text, leading ≈1.62, paragraph spacing 1.4em, ragged right, no hyphenation |
| md | 10.5 | h2 (Plex Sans 500) |
| lg | 13 | h1 (Plex Sans 600) |
| xl | 16 | part titles |
| display | 44 | cover title |

Math is New Computer Modern Math with Plex letters. Units take a no-break space. Use tabular figures in tables.

## Rules

- **One flame per page.** Use `flame()` / `rhym-dot()` at most once. Headings, rules and links are never orange.
- **Headings** are numbered `1.1`, with the number as a mono caps label. Parts get their own page.
- **Figures** are captioned `FIG 3` / `TABLE 2` in mono 600 caps, then the caption in sans 7.5 `label`. Table captions go on top.
- **No page may start with a figure or table.** Check with `typst query … --input figpos=1` (y < 110 pt).
- **Equations inside figures** carry `alt: "in-frame"` so the HTML export keeps them.
- **One source, two outputs:** `--input target=html` builds the web post. Guard print-only show rules with `if web`.
- **Product names** are colored by family with the `brand-names` show rule. The same mapping is `rhym-product` / `rhym-family`.
- **Status chips** use the warm status set (ok/warn/fault/info), not the neon family set (S4). Failed is `#ff5a4a` on dark stock and `#c42020` on light, never vcad's `#ff2052`.
- **Tables** get one hairline under the heads. Space separates the rows.
- **Lists** use a small square marker. **Frames** have radius 0. **Asides** have an orange caps title (that's the page's flame, so the page gets no other).
- **Revisions.** Every document carries `Rev <major>.<minor> · Month YYYY`.

## Small formats

| piece | spec |
|---|---|
| business card | 3.5 × 2 in, light stock. Logo in flame on the front; name in Plex Sans 600 9 pt; role and contact in Plex Mono 7.5 pt `label` |
| equipment label | light stock or matte black vinyl. MUNI · NAME / REV / SN in Plex Mono caps, the same title block as PCB silk. No orange except the logo dot |
| packaging | matte black or kraft. One flame mark per face, specs in Plex Mono with trust glyphs (■ measured, ● derived, ◐ modeled) |
| email signature | plain text, `-- ` then name / role / muni.works. No images |

## State and migration

- **The 8 research papers** (vision, irys, ribt, tang, vcad, recon, ipse, zero-context-memory) are on system, except for `#ff5f00` and neon status.
  - Change `c-sel` from `#ff5f00` to `rhym-flame`, and `fault` from `#ff2052` to the fault red.
  - Each pastes the same ~200-line preamble.
  - **Migrate:** extract it to `paper/lib/pilot.typ` reading `design/dist/rhym.typ`, share one fonts folder, and replace the `colfig` gap hack with a parameter.
- **Rover-era light template** (`paper/lib/template.typ`: whitepaper, BVR manuals, datasheet, one-pager, deck): v1, using Helvetica + Berkeley Mono. Rebuild it on the light stock, or freeze it with the BVR archive (S8).
- **`paper/graphics-manual.typ`** (the old brand book) bans neon, which the current papers use. SYSTEM.md supersedes it.
- **`dist/tokens.typ`** (v1) compiles again: `80ch` is now emitted as 48em.

## Decisions

- **PR1:** dark-stock papers as the default PDF, or a light-stock variant for printing?
