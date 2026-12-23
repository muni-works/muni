# Pilot Light

The Muni design treatment for "one flame": a single orange mark in a dark, warm, quiet room. This document covers what the flame means, how it is built, the tokens and component that implement it, where it appears, and what is settled and still open.

Part of rhym, the Muni design system: see [SYSTEM.md](SYSTEM.md). The system used to be called Pilot Light too; now only this dot is. Values: `tokens/pilot.ts`. CSS export: `dist/pilot-light.css` (built by `npm run build`; `npm run sync:web` copies it to `web/src/styles/pilot-light.css` when the site adopts it). Component: `components/PilotLight.tsx`. Demo: design site, `/components` → Pilot Light.

## Origin

Pilot Light started as muon's design system. muon is the OS (`ecto/muon`, `docs/design.md`). Cam adopted it on 2026-10-07 in commit `d5a2993` ("design: adopt Pilot Light treatment in design.md + palette"), from a treatment by an outside studio (`design/agency/treatment/{index.html,NOTES.md,tokens.toml}`). The definition, from muon's `docs/design.md:7-13`:

> A pilot light is the small flame that stays lit so the big machine can start. muon's interface is a dark, warm, quiet room with exactly one flame in it: an orange mark that shows where your keys and fingers will land. Everything else is words, numbers and hairlines on a character grid. […] Status colours stay dark until something needs a person.

How it spread (first commit per repo):

| repo | commit | date | note |
|---|---|---|---|
| muon | `d5a2993` | 2026-10-07 | adopted ("orange only on the focus path … glow only on the focused window edge") |
| frog | `f57d0fec` | 2026-10-08 | Quickshell window "in muon's Pilot Light design" |
| muni | `c97fba5` | 2026-10-14 | master plan paper, "Styled to the muon 'Pilot Light' treatment" |
| phyz | `5b777d7` | 2026-10-27 | site restyle, neon green flame |
| vcad | `61591b4bb` | 2026-11-07 | launch page, "one flame per page; vcad's flame is coral #ff2052" |
| home | `1581288` | 2026-12-08 | forgejo theme, then homepage and the Paseo theme |
| lore | `21c0d17` | 2026-12-09 | web redesign |
| shop | `e256160` | 2026-12-16 | "pilot light night theme" |

The nav dot (`site-nav-pilot`) was written on 2026-12-22, after Cam asked to "make the dropdown more pilot-light style". It has not been committed yet.

Muni's surfaces cite it directly:

- The papers: "muon 'Pilot Light' treatment" (`paper/vision/vision.typ:2`).
- The shop: "Pilot Light, shop edition" (`web/shop/src/styles/tokens.css:1`).
- Kywy's product copy uses the literal meaning: "the tip alone stays lit as the pilot light".

## Principles

1. **One flame.** On any screen, page or object, orange marks one thing. If two things are orange, one of them is wrong. The other product hues (tang yellow, vcad red, phyz cyan, frog green, ribt purple) are family names, not flames.
2. **Lit means "here" or "alive".** The flame marks either where you are (focus, the current page) or the thing that is on and ready (the standby tip, a running service). It never decorates. A solid orange fill is only for the focused or selected thing. Whether one main button per page may also be orange is **open** (SYSTEM.md O1).
3. **Quiet until it matters.** Healthy is plain. Colour appears for exceptions. A fault is steady and loud. It never breathes.
4. **It breathes slowly or not at all.** Only the live flame moves, at the pace of a resting breath. Everything else is still. Whether the vision post's art keeps its slow fade is **open** (O2).

> muon's rule 1 is stricter than principle 2: orange "marks the focus path and nothing else. never decoration, brand, on-state, the current workspace". Muni's rule is wider on purpose: muni.works uses the flame for the *current page*, and Kywy uses it for *on* (D-PL2).

## Anatomy

```
        glow  ── soft blur, 10px/1px at 67 %  (breathes to 6px/0 at 40 %)
       ring   ── 2px spread, 15 %            (breathes to 8 %)
      dot     ── 6px circle, solid flame (#ff6600; #d45500 on light)
```

| part | token | value |
|---|---|---|
| dot | `--pilot-size-sm` / `md` / `lg` | 6px (canonical) / 8px / 12px |
| ring | `--pilot-size-ring` | 2px spread, constant across sizes |
| glow | `--pilot-glow-high` | `0 0 0 2px` flame at 15 %, `0 0 10px 1px` flame at 67 % |
| shape | | circle (`border-radius: 50%`), the only round thing in the system |

## States

| state | meaning | fill | glow | motion | used today |
|---|---|---|---|---|---|
| **off** | not available | transparent, 1px inset hairline in the idle colour | none | none | proposed |
| **idle** | available, not here | `--pilot-idle` (**open**; `#6b5a44` for now) | none | none | nav menu rows |
| **warm** (hover) | you are about to go here | `--pilot-warm` (flame at 67 %) | `--pilot-glow-warm` | 0.2s ease in | nav menu hover |
| **on** (active) | you are here / it is alive | `--pilot-flame` | `--pilot-glow-high` ↔ `--pilot-glow-low` | breath 3.2s | nav current page |
| **alert** | needs a person | `--pilot-alert` (the one alert red) | `--pilot-glow-alert` | **none**: steady | proposed |

`warm` applies automatically to an idle light inside a hovered `a` or `button`. Use `still` / `data-static` to burn without breathing, for example when many lights share a screen.

## Tokens

| token | dark | light | from |
|---|---|---|---|
| `--pilot-flame` | `#ff6600` | `#d45500` | `FLAME` in `tokens/foundation.ts` |
| `--pilot-warm` | `#ff6600aa` | `#d45500aa` | flame at 67 % |
| `--pilot-idle` | `#6b5a44` | `#8a7a64` | `faint` role; **open** (O3) |
| `--pilot-alert` | `#ff5a4a` | `#c42020` | `fault` role |
| `--pilot-off-border` | as idle | as idle | |
| `--pilot-glow-high` | `0 0 0 2px #ff660026, 0 0 10px 1px #ff6600aa` | same, from `#d45500` | chrome.css |
| `--pilot-glow-low` | `0 0 0 2px #ff660014, 0 0 6px 0 #ff660066` | same, from `#d45500` | chrome.css keyframe |
| `--pilot-glow-warm` | `0 0 6px #ff660066` | same, from `#d45500` | chrome.css hover |
| `--pilot-glow-alert` | `0 0 0 2px #ff5a4a26, 0 0 10px 1px #ff5a4aaa` | same, from `#c42020` | |
| `--pilot-breath` / `--pilot-breath-ease` | `3.2s` / `ease-in-out` | | chrome.css |
| `--pilot-change` / `--pilot-change-ease` | `0.2s` / `ease` | | chrome.css |

**Changing the orange is one line:** `FLAME` in `tokens/foundation.ts`. The light, pressed, caret and high-contrast shades, the glows, Typst, KiCad silk, terminal themes, CMF and render materials are all computed from it. Run `npm run build && npm run check` afterwards. Three things don't follow: the logo SVGs, the CMYK and Pantone references, and the values quoted in these docs.

**Themes.** `pilot-light.css` follows the OS unless the page picks a theme. A page that is always dark must set `data-theme="dark"` (or `.dark`) on `<html>`, or it gets the light flame when the OS is light.

Typst: `dist/tokens.typ` exports `muni-pilot` and `muni-pilot-dot(size: 4.5pt)`. Print has no glow and no breath.

## Motion

- **Breath:** `@keyframes pilot-breathe`, 3.2s, `ease-in-out`, infinite. The element's own shadow (`glow-high`) is both ends; 50 % is `glow-low`. Only the shadow moves, never the dot's size or fill. One breath every 3.2s is about 19 a minute, close to a resting human breath. It reads as alive without asking to be looked at.
- **State change:** background and box-shadow, 0.2s `ease`.
- **Never:** blinking, scale pulses, opacity pulses on the dot, or a breathing alert.

## Accessibility

- **Contrast.** On dark, `#ff6600` is 7.15:1 on black and 6.73:1 on the site's dark background (`oklch(0.147 0.004 49.25)`). On light it would be 2.94:1 on white and 2.54:1 on paper, under the WCAG 1.4.11 minimum of 3:1 for non-text, so light backgrounds use `#d45500`: 4.12:1 on white and 3.56:1 on paper.
- **Not colour alone.** The light always sits next to a label (the nav row name, `aria-current="page"`). The `PilotLight` component is `aria-hidden` unless you give it a `label`, in which case it becomes `role="img"` with that name.
- **Reduced motion.** `prefers-reduced-motion: reduce` stops the breath. The light holds at `glow-high`, which is still clearly "on". The export also drops the state transition. chrome.css stops its own animation in the same media query. Loaders stop too; where a stopped loader's light rests is **open** (O4), with the middle as the placeholder.
- **Idle is faint on purpose.** It is decoration, not information. The row's text carries the meaning.

## Do / don't

| do | don't |
|---|---|
| one flame per view | orange headings, buttons, borders and a flame on the same screen |
| put it next to a label | use it as the only signal |
| let the live one breathe | breathe idle, hover or alert lights |
| keep alerts steady and red | turn an alert orange or make it pulse |
| use the tokens (`var(--pilot-*)`) | hand-copy hex values and shadow strings |
| `still` when many lights share a screen | twenty breathing dots |

## Usage

```html
<link rel="stylesheet" href="pilot-light.css" />
<span class="pilot-light" data-state="on"></span>
<span class="pilot-light" data-state="idle" data-size="md"></span>
```

```tsx
import { PilotLight } from "@muni/design/components";
<PilotLight state="on" label="Live" />
```

Or keep your own selectors and use only the variables, as the nav does:

```css
@import "./pilot-light.css";
.site-nav-menu a[aria-current]::before {
  background: var(--pilot-flame);
  box-shadow: var(--pilot-glow-high);
  animation: pilot-breathe var(--pilot-breath) var(--pilot-breath-ease) infinite;
}
```

### Adopting it in chrome.css

`web/src/styles/chrome.css` (the nav and footer shared by the Next site and the shop) is still uncommitted work on the shop-fold branch. The token refactor ships as a patch: `assets/pilot-light/chrome.css.diff`. It imports `pilot-light.css`, swaps every literal for a `var(--pilot-*)`, and replaces `@keyframes site-nav-pilot` with `pilot-breathe`. Run `npm run sync:web` first so the site has the file.

Adopting it changes two things you can see: the idle dots take the open grey (O3), and on light the flame becomes `#d45500`. Nothing else changes: with the old idle grey put back, a headless Chromium harness rendered the dark nav byte for byte the same before and after, with the breath frozen at 0, 800 and 1600 ms and with a row hovered. Samples are in `assets/pilot-light/chrome-*-{before,after}-*.png`.

**StatusIndicator** is the square task-status dot (complete / active / pending / error / offline). `error` is steady and uses the one alert red. `statusToPilot` maps it onto pilot states: active → on, pending → idle, error → alert, offline → off. `complete` has no pilot equivalent. Whether `active` ("In progress") keeps its pulse is still open (D-PL4); it already stops under reduced motion.

## Where it lives

| surface | artifact | flame | notes |
|---|---|---|---|
| muni.works nav | `web/src/styles/chrome.css:186-213` (in progress, not yet on main) | `#ff6600` dot, glow, 3.2s breath | the reference implementation for these tokens |
| muni.works logo | `MuniLogo.tsx`, `Header.tsx:25`, `design/assets/logos` | `#ff6600` i-dot, r=28 | the flame in the wordmark |
| muni.works home | `components/home/EarthriseCover.tsx:354-370` | `#ff5f00` dot on the horizon, three rings, ~2.2s | "one flame: a seed on the Moon" |
| muni.works landing | `app/page.tsx:38-45`, `landing.css:9-10` | family hues on cards; `--orange` `oklch(0.705 0.191 47.604)` | "orange stays the one flame (the vision door)" |
| research posts | `web/src/styles/post.css:7-14,282-294,416-427` | `--p-sel #ff5f00`, `p-breathe` 6s, `p-glow` 4s, probe dot | the web side of the papers |
| shop | `web/shop/src/styles/tokens.css:1-8` (PR #54), `Loader.astro`, `ProductCard.astro` | `--sel #ff6a00`, a gliding 1px loader, title-strip hover | "Pilot Light, shop edition", no radius, no glow on surfaces |
| vision paper + papers | `paper/vision/vision.typ:2-44,74-79,126,475-478` (and irys, ribt, tang, zero-context-memory, ipse) | `c-sel #ff5f00` "one flame per page"; `fam`, `brand-names` | print: four-ring sun, no motion |
| hardware silk | badj `FAB_README.md:54,69-70` | orange silk `#FF6600` on matte black `#121316` | white silk is the fab fallback |
| hardware product | Kywy (`workers/lymb/kywy/README.md:13,26`), gryp J7 (`GRYP-LOOK.md:117`) | orange tip, amber TPU | the literal pilot light: lit while off |
| electronics brand | `electronics/brand/muni-logo.svg` (rose and siblings) | `#ff6600` | |
| product UI / OS | muon `docs/design.md`, `tokens.toml` | `sel #ff6a00`, caret `#ff8a1f` | the source; focus path only |
| home server | forgejo `theme-pilot-light.css`, portal, homepage, paseo plugin | `#ff6a00` | glow stripped |

## Decisions

Settled by the nine picks (SYSTEM.md, "Settled"):

- **D-PL1: One orange.** `#ff6600`. Still to move over: the shop (`#ff6a00`), the papers, `post.css`, covers and Earthrise (`#ff5f00`), the vcad brand spec (`#F25C1F`), and `landing.css` and chrome.css (`oklch(0.705 0.191 47.604)`, Tailwind's `#f97316`). The v1 token `orange.500` now is the flame. muon and the home server keep `#ff6a00`.
- **D-PL2: What the flame means.** "Here" or "alive".
- **D-PL3: One glow, one breath.** The nav's values: 3.2 s, 2px ring, 10px glow. These move to the tokens: the post probe, `p-glow` (4 s), the shop loader (1.6 s) and the vcad mark (2.4 s). The vision post's `p-breathe` art is open (O2). Earthrise is a hero canvas (media/motion.md).
- **D-PL5: Round or square.** Only the pilot light is round. The shop's `* { border-radius: 0 !important }` does not square the nav dot, because `*` does not match `::before`. It would square a `.pilot-light` element, so exempt that class if the shop uses it.
- **D-PL6: Light mode.** `#d45500`.
- **D-PL7: Reduced motion.** Everything stops, including the shop loader, which only slows today. Where the loader rests is open (O4).
- **D-PL9: ribt purple.** `#b388ff`. It replaces `#b26bff` (muon neon violet), `#a77bff` (muon "unit") and `oklch(0.68 0.22 300)` (design chart 4, now changed).
- **D-PL10: Alert.** `#ff5a4a`, steady; `#c42020` on light. It replaces `#ff2052` as a fault colour in the posts and papers, where it is also vcad's name colour, and `#C41E3A` in the design package (now changed).

Open:

- **D-PL4: "In progress".** The error pulse is gone. Should `active` keep its 2 s pulse, use the 3.2 s breath, or hold still?
- **D-PL8: Idle grey** (O3). `#6b5a44` is a suggestion. The nav uses stone at 35 %, and the design package uses stone-500.

Later:

- **D-PL11: A stray-orange check.** muon's studio flagged "orange discipline erodes… needs a lint". A check would refuse the flame outside the pilot light, the focused or selected thing, and the logo. Not built, and not part of this work.
