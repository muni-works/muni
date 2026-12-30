# rhym: the Muni design system

One system for everything Muni makes: web pages, papers, circuit boards, terminals, product UI, machines, renders, film, sound and words. A page, a board and a machine don't match exactly; they rhyme.

**Two names.** **rhym** (lowercase, said "rhyme") is the whole system. **The pilot light** is one part of it: the small orange dot that shows where you are or what is alive ([PILOT-LIGHT.md](PILOT-LIGHT.md)). rhym grew out of muon's Pilot Light treatment, adopted on 2026-10-07 in muon commit `d5a2993`, and muon still uses that name.

> A pilot light is the small flame that stays lit so the big machine can start. […] a dark, warm, quiet room with exactly one flame in it.
> muon `docs/design.md`

**Status: draft.** The sites, papers and other repos have not moved over yet; each medium's "migrate" list says what is left. The flame is one token, `FLAME` in `tokens/foundation.ts`; every other orange is computed from it.

## Principles

1. **One flame.** In any view, page, board face or object, orange marks one thing: where you are, or the thing that is alive. It is never decoration and never a heading color. On screens it is the pilot light, the one main button on a page, and the caret. Pointing at something, focusing it or picking it never turns it orange. The logo is the one exception. If two things are orange, one is wrong.
2. **Quiet until it matters.** Healthy is plain. Color appears for exceptions: yellow needs a look, red has failed, cyan is data in flight. Faults are steady and loud. They never fade, pulse or auto-dismiss.
3. **The thing is the interface.** Let people take hold of what they want to change. A control shows its range, catches at home and stiffens at a limit. Details wait for the part being touched. Terminals and small displays stay on the character cell.
4. **Warm, dark, plain.** Warm black and paper, zero radius, no gradients and no shadows. Space groups things; a surface means you can press it or type in it.
5. **Honest numbers.** Never show fake data. Every spec says whether it is *measured*, *derived* or *modeled*. Units take a non-breaking space. Numbers come before adjectives.
6. **Words are for people.** Sentence case. Short. No hype, no exclamation marks, no emoji. Rose is "it".

## Foundations

All values are in `tokens/foundation.ts`. Run `npm run check` to verify every theme's contrast promises.

| | |
|---|---|
| **Flame** | One orange, `#ff6600`. On light backgrounds it darkens to `#d45500` so it clears 3:1. Pressed, caret and high-contrast shades are computed from the same token and are not separate brand colors. Black ink on it (7.15:1 on dark, 5.10:1 on light). Orange text exists only as the caret of the focused input. |
| **Themes** | **dark** (default): bg `#0b0907`, surface `#15110d`, raised `#1e1813`, line `#2a2119`, line-hi `#4a3a2a`, edge `#8c7d69`, text `#e8e1d2`, label `#a08d70`. **light** (paper): bg `#f3eee4`, text `#1a140e`. **hc**: pure black, 2px edges. `raised` is anything you can press or type in, `hover` and `press` are the same thing under a pointer. `edge` marks a text field and an empty checkbox, and passes 3:1 everywhere. |
| **Status** | ok `#4fd88a`, warn `#e9c84a`, fault `#ff5a4a`, info `#4cc8e0` (dark). Each means exactly one thing. There is one alert red: `#ff5a4a` on dark, `#c42020` on light, where the bright one is only 2.67:1. The other light and hc values are in the tokens. |
| **Idle** | One warm gray for a light that is off duty. `#6b5a44`, or `#8a7a64` on light. |
| **Families** | Neon is identity, never status, in print too: make `#39ff14`, world `#00f0ff`, body `#ff2052`, power `#ffd400`, mind (the flame), silicon (label). Products: tang `#ffd400`, vcad `#ff2052`, phyz `#00f0ff`, frog `#39ff14`, ribt `#b388ff`. |
| **Type** | On screens, IBM Plex Sans for words and numbers: its digits share one width. IBM Plex Mono for code, terminals, silk, labels and printed tables (both OFL, so they ship anywhere). Berkeley Mono is a personal override, as muon allows. Plex Serif opens pages people sit down to read, and sets long-form text; it never appears in apps, on machines or below 20px. Silk uses vcad's stroke font. Weights are 400 / 500 / 600. Tracked caps (mono 600, +0.12em) are for print, silk and terminals; apps and pages use plain sentence case. |
| **Shape** | Radius 0 everywhere. The one exception is the round pilot light dot. Separate things with space first; draw a line only where space can't do the job. Hairlines are 1px on screen, 0.5pt in print and 2px in hc. No shadows. Glow is reserved for the pilot light. |
| **Grid** | Apps: 52px for a scale, 44px for a list row, 32px for a button, 48px for anything a finger presses. Terminals and TUIs use cells: desktop 9×20, large 11×24, tablet and phone 12×24 with 2-cell (48px) rows, tty 1×1. |
| **Motion** | One curve, `cubic-bezier(0.2, 0, 0, 1)`. Select 80ms, overlay and toast 140ms, column 180ms, workspace 220ms. Exits are instant. The live pilot light breathes at 3.2s. Nothing else in the interface moves. The vision post's slow drawings are art and keep their fade. Never animate readouts, text, faults or layout. Reduced motion stops everything: lights stay lit, and a stopped loader rests in the middle. |
| **Glyphs** | `─│┌┐└┘├┤┬┴┼━ ■□ ›‹↑↓↵ ▁…█ ▞ °·×−±`. Trust is shown as ■ measured, ● derived, ◐ modeled, ○ none, never as color. No Nerd Font, no emoji. |

## Media

Each medium has a spec, and where there's a machine format, a build output.

| medium | spec | outputs (`npm run build`) |
|---|---|---|
| Identity: logo, wordmark, lockups, icons | [media/identity.md](media/identity.md) | `assets/logos/` |
| Web: muni.works, the shop, posts, OG cards | [media/web.md](media/web.md) | `dist/rhym.css`, `dist/rhym.js`, `components/page.css`, `dist/pilot-light.css` (`npm run sync:web` copies it to `web/src/styles/`) |
| GUI: product UI, apps, consoles, data viz | [media/gui.md](media/gui.md) | `components/`, `dist/rhym.js`, `dist/limb.js`, `dist/qml/Rhym/` (Qt), `dist/tokens.json` |
| Print: papers, datasheets, manuals, cards | [media/print.md](media/print.md) | `dist/rhym.typ` |
| Text: voice, copy, naming, plain text, CLI, TUI | [media/text.md](media/text.md) | `dist/terminal/*` (ghostty, alacritty, kitty, Xresources, ansi.json) |
| PCB: silk, mask, labels, board art | [media/pcb.md](media/pcb.md) | `dist/pcb/*` |
| Industrial: CMF, lights, labels, safety | [media/industrial.md](media/industrial.md) | `dist/cmf.json` |
| 3D and renders | [media/3d.md](media/3d.md) | `dist/tokens.json` |
| Motion, video and sound | [media/motion.md](media/motion.md) | `dist/tokens.json`, `dist/sound.json` |

The pilot light component (the dot, its states and breath) is specified in [PILOT-LIGHT.md](PILOT-LIGHT.md).

## Legacy (v1, rover era)

`tokens/{color,typography,spacing,motion}.ts`, `build/{css,tailwind,typst}.ts`, `paper/lib/template.typ`, `paper/graphics-manual.typ` and `docs/design-language.md` describe the BVR-era system: Berkeley Mono plus Space Grotesk, a stone/black palette, Tailwind easings and springs. They still build and nothing that consumes them breaks. New work uses the foundations above, and v1 consumers migrate one at a time (see each medium's "migrate" list). Where v1 and rhym disagree, rhym wins. Once the last consumer has moved, v1 is frozen and tagged with the BVR archive, not deleted.
