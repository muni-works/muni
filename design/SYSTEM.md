# Muni design system: Pilot Light

One system for everything Muni makes: web pages, papers, circuit boards, terminals, product UI, machines, renders, film, sound and words. It is muon's **Pilot Light** treatment, adopted on 2026-10-07 in muon commit `d5a2993`, extended to every medium Muni works in.

> A pilot light is the small flame that stays lit so the big machine can start. […] a dark, warm, quiet room with exactly one flame in it.
> muon `docs/design.md`

**Status: proposal.** Values marked *S-n* depend on a decision listed at the end. Each one lives in a single token, so a decision changes one line.

## Principles

1. **One flame.** In any view, page, board face or object, orange marks one thing: where you are, or the thing that is alive. It is never decoration, never a fill and never a heading colour. If two things are orange, one is wrong.
2. **Quiet until it matters.** Healthy is plain. Colour appears for exceptions: yellow needs a look, red has failed, cyan is data in flight. Faults are steady and loud. They never fade, pulse or auto-dismiss.
3. **Cells, not pixels.** Screens are drawn on a character cell. The GUI is the TUI at a higher resolution, and print and silk follow the same ladder. If a detail cannot be said in text, it does not belong in the picture.
4. **Warm, dark, plain.** Warm black and paper, hairlines, zero radius, no gradients and no shadows. Depth comes from surface steps.
5. **Honest numbers.** Never show fake data. Every spec says whether it is *measured*, *derived* or *modelled*. Units take a non-breaking space. Numbers come before adjectives.
6. **Words are for people.** Sentence case. Short. No hype, no exclamation marks, no emoji. Rose is "it".

## Foundations

All values are in `tokens/foundation.ts`. Run `npm run check` to verify every theme's contrast promises.

| | |
|---|---|
| **Flame** | `#ff6600` on dark *(S1)*, `#d45500` on paper, `#ff7a1a` in high contrast. Black ink on it (7.15:1). Orange text exists only as the caret of the focused input. |
| **Themes** | **dark** (default): bg `#0b0907`, surface `#15110d`, raised `#1e1813`, line `#2a2119`, line-hi `#4a3a2a`, text `#e8e1d2`, label `#a08d70`. **light** (paper): bg `#f3eee4`, text `#1a140e`. **hc**: pure black, 2px edges. |
| **Status** | ok `#4fd88a`, warn `#e9c84a`, fault `#ff5a4a`, info `#4cc8e0` (dark). Each means exactly one thing. The light and hc sets are in the tokens. |
| **Families** | Neon is identity, never status: make `#39ff14`, world `#00f0ff`, body `#ff2052`, power `#ffd400`, mind `#ff5f00`, silicon (label). Products: tang `#ffd400`, vcad `#ff2052`, phyz `#00f0ff`, frog `#39ff14`, ribt `#b388ff`. |
| **Type** | IBM Plex Sans for words, IBM Plex Mono for values (both OFL, so they ship anywhere). Plex Serif is for long-form reading only. Weights are 400 / 500 / 600. Tracked caps (mono 600, +0.12em) are for structure only. *(S2)* |
| **Shape** | Radius 0 everywhere. The one exception is the round pilot light dot *(S5)*. Hairlines are 1px on screen, 0.5pt in print and 2px in hc. No shadows. Glow is reserved for the pilot light. |
| **Grid** | Cells: desktop 9×20, large 11×24, tablet and phone 12×24 with 2-cell (48px) rows, tty 1×1. |
| **Motion** | One curve, `cubic-bezier(0.2, 0, 0, 1)`. Select 80ms, overlay and toast 140ms, column 180ms, workspace 220ms. Exits are instant. The live pilot light breathes at 3.2s. Nothing else moves. Never animate readouts, text, faults or layout. Reduced motion sets everything to 0. |
| **Glyphs** | `─│┌┐└┘├┤┬┴┼━ ■□ ›‹↑↓↵ ▁…█ ▞ °·×−±`. Trust is shown as ■ measured, ● derived, ◐ modelled, ○ none, never as colour. No Nerd Font, no emoji. |

## Media

Each medium has a spec, and where there's a machine format, a build output.

| medium | spec | outputs (`npm run build`) |
|---|---|---|
| Identity: logo, wordmark, lockups, icons | [media/identity.md](media/identity.md) | `assets/logos/` |
| Web: muni.works, the shop, posts, OG cards | [media/web.md](media/web.md) | `dist/system.css`, `dist/pilot-light.css` (synced to `web/src/styles/`) |
| GUI: product UI, apps, consoles, data viz | [media/gui.md](media/gui.md) | `dist/system.css`, `dist/tokens.json`, `components/` |
| Print: papers, datasheets, manuals, cards | [media/print.md](media/print.md) | `dist/system.typ` |
| Text: voice, copy, naming, plain text, CLI, TUI | [media/text.md](media/text.md) | `dist/terminal/*` (ghostty, alacritty, kitty, Xresources, ansi.json) |
| PCB: silk, mask, labels, board art | [media/pcb.md](media/pcb.md) | `dist/pcb/*` |
| Industrial: CMF, lights, labels, safety | [media/industrial.md](media/industrial.md) | `dist/cmf.json` |
| 3D and renders | [media/3d.md](media/3d.md) | `dist/tokens.json` |
| Motion, video and sound | [media/motion.md](media/motion.md) | `dist/tokens.json`, `dist/sound.json` |

The pilot light component (the dot, its states and breath) is specified in [PILOT-LIGHT.md](PILOT-LIGHT.md).

## Legacy (v1, rover era)

`tokens/{color,typography,spacing,motion}.ts`, `build/{css,tailwind,typst}.ts`, the design site, `paper/lib/template.typ`, `paper/graphics-manual.typ` and `docs/design-language.md` describe the BVR-era system: Berkeley Mono plus Space Grotesk, a stone/black palette, Tailwind easings and springs. They still build and nothing that consumes them breaks. New work uses the foundations above, and v1 consumers migrate one at a time (see each medium's "migrate" list). Where v1 and Pilot Light disagree, Pilot Light wins.

## Decisions for Cam

The pilot light dot's own decisions are in PILOT-LIGHT.md (D-PL1 to D-PL11). The system-wide ones:

- **S1 The flame value.** Six oranges are in use:
  - `#ff6600`: logo, silk, nav, video
  - `#ff6a00`: muon, shop, home server
  - `#ff5f00`: papers, posts
  - `#F25C1F` / `#F92672`: vcad spec / vcad app
  - `oklch(0.705 0.213 47.6)`: v1 tokens

  Proposed: `#ff6600` as the Muni flame, `#ff5f00` retired into `neon.orange` (hero art only), muon keeps `#ff6a00`.
- **S2 House type.** IBM Plex (muon, papers, posts, OG, shop, forgejo, lore, Yurei) or Berkeley Mono plus Space Grotesk (v1 tokens, web globals, design site)? Proposed: Plex everywhere. Berkeley Mono becomes a personal override, as muon allows.
- **S3 What orange means.** muon says focus only, never "on" or "current". The nav and Kywy use it for current and alive. Proposed: Muni's flame means "here or alive" (principle 1), and muon stays stricter.
- **S4 Neon vs warm.** The papers colour families with the neon set (`#39ff14`…) and also use those colours for status. Proposed: neon for identity only, the warm set for status everywhere, including print.
- **S5 Round exceptions.** Radius 0 everywhere except the pilot dot. The papers also use 999px pills and 50 % dots. Keep just the dot?
- **S6 Product name case.** The vision lowercases product names (tang, vcad), while the shop and marketing title-case them (Torc Mini, Kywy). Proposed: lowercase for software and families, Title Case for physical products and Rose. Final call is Cam's.
- **S7 Product colour drift.** vcad: `#F25C1F` (spec), `#F92672` (app) or `#ff2052` (family)? ribt: `#b388ff`, `#b26bff` or `#a77bff`? Proposed: the family neon wins.
- **S8 v1 retirement.** Delete v1 after migration, or keep it frozen for the BVR archive? Proposed: freeze it and tag it with the archive.
