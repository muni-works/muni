# rhym: the Muni design system

One system for everything Muni makes: web pages, papers, circuit boards, terminals, product UI, machines, renders, film, sound and words. A page, a board and a machine don't match exactly; they rhyme.

**Two names.** **rhym** (lowercase, said "rhyme") is the whole system. **The pilot light** is one part of it: the small orange dot that shows where you are or what is alive ([PILOT-LIGHT.md](PILOT-LIGHT.md)). rhym grew out of muon's Pilot Light treatment, adopted on 2026-10-07 in muon commit `d5a2993`, and muon still uses that name.

> A pilot light is the small flame that stays lit so the big machine can start. […] a dark, warm, quiet room with exactly one flame in it.
> muon `docs/design.md`

**Status: draft.** The nine picks (December 2026) are applied here. Cam settled the five questions they left on 2026-12-23. What is still a proposal is listed under [Open](#open). The flame is one token, `FLAME` in `tokens/foundation.ts`; every other orange is computed from it. Other decisions can touch more than one place.

## Principles

1. **One flame.** In any view, page, board face or object, orange marks one thing: where you are, or the thing that is alive. It is never decoration and never a heading color. A solid orange fill means "here": the focused or selected thing, or the one main button on a page. The logo is the one exception. If two things are orange, one is wrong.
2. **Quiet until it matters.** Healthy is plain. Color appears for exceptions: yellow needs a look, red has failed, cyan is data in flight. Faults are steady and loud. They never fade, pulse or auto-dismiss.
3. **Cells, not pixels.** Screens are drawn on a character cell. The GUI is the TUI at a higher resolution, and print and silk follow the same ladder. If a detail cannot be said in text, it does not belong in the picture.
4. **Warm, dark, plain.** Warm black and paper, hairlines, zero radius, no gradients and no shadows. Depth comes from surface steps.
5. **Honest numbers.** Never show fake data. Every spec says whether it is *measured*, *derived* or *modeled*. Units take a non-breaking space. Numbers come before adjectives.
6. **Words are for people.** Sentence case. Short. No hype, no exclamation marks, no emoji. Rose is "it".

## Foundations

All values are in `tokens/foundation.ts`. Run `npm run check` to verify every theme's contrast promises.

| | |
|---|---|
| **Flame** | One orange, `#ff6600` *(S1)*. On light backgrounds it darkens to `#d45500` so it clears 3:1. Pressed, caret and high-contrast shades are computed from the same token and are not separate brand colors. Black ink on it (7.15:1 on dark, 5.10:1 on light). Orange text exists only as the caret of the focused input. |
| **Themes** | **dark** (default): bg `#0b0907`, surface `#15110d`, raised `#1e1813`, line `#2a2119`, line-hi `#4a3a2a`, text `#e8e1d2`, label `#a08d70`. **light** (paper): bg `#f3eee4`, text `#1a140e`. **hc**: pure black, 2px edges. |
| **Status** | ok `#4fd88a`, warn `#e9c84a`, fault `#ff5a4a`, info `#4cc8e0` (dark). Each means exactly one thing. There is one alert red: `#ff5a4a` on dark, `#c42020` on light, where the bright one is only 2.67:1. The other light and hc values are in the tokens. |
| **Idle** | One warm gray for a light that is off duty. `#6b5a44`, or `#8a7a64` on light. *(O3)* |
| **Families** | Neon is identity, never status: make `#39ff14`, world `#00f0ff`, body `#ff2052`, power `#ffd400`, mind (the flame), silicon (label). Products: tang `#ffd400`, vcad `#ff2052`, phyz `#00f0ff`, frog `#39ff14`, ribt `#b388ff`. |
| **Type** | IBM Plex Sans for words, IBM Plex Mono for values (both OFL, so they ship anywhere). Plex Serif opens pages people sit down to read, and sets long-form text; it never appears in apps, on machines or below 20px. Silk uses vcad's stroke font. Weights are 400 / 500 / 600. Tracked caps (mono 600, +0.12em) are for structure only. *(S2)* |
| **Shape** | Radius 0 everywhere. The one exception is the round pilot light dot *(S5)*. Separate things with space first; draw a line only where space can't do the job. Hairlines are 1px on screen, 0.5pt in print and 2px in hc. No shadows. Glow is reserved for the pilot light. |
| **Grid** | Cells: desktop 9×20, large 11×24, tablet and phone 12×24 with 2-cell (48px) rows, tty 1×1. |
| **Motion** | One curve, `cubic-bezier(0.2, 0, 0, 1)`. Select 80ms, overlay and toast 140ms, column 180ms, workspace 220ms. Exits are instant. The live pilot light breathes at 3.2s. Nothing else in the interface moves. The vision post's slow drawings are art and keep their fade *(O2)*. Never animate readouts, text, faults or layout. Reduced motion stops everything, and lights stay lit, and a stopped loader rests in the middle *(O4)*. |
| **Glyphs** | `─│┌┐└┘├┤┬┴┼━ ■□ ›‹↑↓↵ ▁…█ ▞ °·×−±`. Trust is shown as ■ measured, ● derived, ◐ modeled, ○ none, never as color. No Nerd Font, no emoji. |

## Media

Each medium has a spec, and where there's a machine format, a build output.

| medium | spec | outputs (`npm run build`) |
|---|---|---|
| Identity: logo, wordmark, lockups, icons | [media/identity.md](media/identity.md) | `assets/logos/` |
| Web: muni.works, the shop, posts, OG cards | [media/web.md](media/web.md) | `dist/rhym.css`, `dist/pilot-light.css` (`npm run sync:web` copies it to `web/src/styles/`) |
| GUI: product UI, apps, consoles, data viz | [media/gui.md](media/gui.md) | `dist/rhym.css`, `dist/tokens.json`, `components/` |
| Print: papers, datasheets, manuals, cards | [media/print.md](media/print.md) | `dist/rhym.typ` |
| Text: voice, copy, naming, plain text, CLI, TUI | [media/text.md](media/text.md) | `dist/terminal/*` (ghostty, alacritty, kitty, Xresources, ansi.json) |
| PCB: silk, mask, labels, board art | [media/pcb.md](media/pcb.md) | `dist/pcb/*` |
| Industrial: CMF, lights, labels, safety | [media/industrial.md](media/industrial.md) | `dist/cmf.json` |
| 3D and renders | [media/3d.md](media/3d.md) | `dist/tokens.json` |
| Motion, video and sound | [media/motion.md](media/motion.md) | `dist/tokens.json`, `dist/sound.json` |

The pilot light component (the dot, its states and breath) is specified in [PILOT-LIGHT.md](PILOT-LIGHT.md).

## Legacy (v1, rover era)

`tokens/{color,typography,spacing,motion}.ts`, `build/{css,tailwind,typst}.ts`, `paper/lib/template.typ`, `paper/graphics-manual.typ` and `docs/design-language.md` describe the BVR-era system: Berkeley Mono plus Space Grotesk, a stone/black palette, Tailwind easings and springs. They still build and nothing that consumes them breaks. New work uses the foundations above, and v1 consumers migrate one at a time (see each medium's "migrate" list). Where v1 and rhym disagree, rhym wins.

## Settled

The nine picks, as shown to Cam on the picks page:

1. **One orange,** `#ff6600` (S1). It replaces `#ff5f00` (papers, posts), `#ff6a00` (shop), `#F25C1F` (vcad spec), `#f97316` (landing) and the v1 token `oklch(0.705 0.213 47.6)`. muon keeps its own `#ff6a00`, and the home server follows muon. The sites, papers and other repos have not been changed yet; each medium's "migrate" list covers them.
2. **Orange means "here" or "alive"** (S3). muon stays stricter: focus only.
3. **One breath, 3.2 s,** for the live light.
4. **Errors hold steady.**
5. **The flame is round; everything else is square** (S5). No pills, no rounded buttons.
6. **`#d45500` on light backgrounds.**
7. **Reduced motion stops everything.**
8. **One ribt purple** `#b388ff` (S7), **one alert red** `#ff5a4a` (`#c42020` on light), and one idle gray (O3).
9. **Later: a check that flags stray orange.** Not built.

Settled by Cam on 2026-12-23:

- **O1 Main button.** One main button per page may be orange at rest. Every other button is outlined.
- **O2 Vision post art.** The drawings keep their slow fade. They are artwork, and their timings are not system timings.
- **O3 Idle gray.** `#6b5a44` on dark, `#8a7a64` on light.
- **O4 Stopped loader.** Under reduced motion the loader's light rests in the middle.
- **D-PL4 "In progress".** It holds steady. Only the live pilot light breathes.

## Open

These were not part of the nine picks and are still proposals:

- **S2 House type.** IBM Plex (muon, papers, posts, OG, shop, forgejo, lore, Yurei) or Berkeley Mono plus Space Grotesk (v1 tokens, web globals)? Proposed: Plex everywhere. Berkeley Mono becomes a personal override, as muon allows.
- **S4 Neon vs warm.** The papers color families with the neon set (`#39ff14`…) and also use those colors for status. Proposed: neon for identity only, the warm set for status everywhere, including print.
- **S6 Product name case.** The vision lowercases product names (tang, vcad), while the shop and marketing title-case them (Torc Mini, Kywy). Proposed: lowercase for software and families, Title Case for physical products and Rose.
- **S7 vcad's color.** `#F25C1F` (spec, an orange), `#F92672` (app, a pink-red) or `#ff2052` (family)? Proposed: the family neon, `#ff2052`.
- **S8 v1 retirement.** Delete v1 after migration, or keep it frozen for the BVR archive? Proposed: freeze it and tag it with the archive.

The pilot light dot's own list is in PILOT-LIGHT.md (D-PL1 to D-PL11).
