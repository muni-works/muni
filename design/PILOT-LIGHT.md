# Pilot Light

The Muni design treatment for "one flame": a single orange mark in a dark, warm, quiet room. This document covers what the flame means, how it is built, the tokens and component that implement it, where it appears, and the open decisions.

Part of the Muni design system: see [SYSTEM.md](SYSTEM.md). Values: `tokens/pilot.ts`. CSS export: `dist/pilot-light.css` (built by `npm run build`, synced to `web/src/styles/pilot-light.css`). Component: `components/PilotLight.tsx`. Demo: design site, `/components` → Pilot Light.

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
2. **Lit means "here" or "alive".** The flame marks either where you are (focus, the current page) or the thing that is on and ready (the standby tip, a running service). It never decorates, and it is never a brand fill.
3. **Quiet until it matters.** Healthy is plain. Colour appears for exceptions. A fault is steady and loud. It never breathes.
4. **It breathes slowly or not at all.** Only the live flame moves, at the pace of a resting breath. Everything else is still.

> muon's rule 1 is stricter than principle 2: orange "marks the focus path and nothing else. never decoration, brand, on-state, the current workspace". muni.works uses the flame for the *current page*, and Kywy uses it for *on*. See D-PL2.

## Anatomy

```
        glow  ── soft blur, 10px/1px at 67 %  (breathes to 6px/0 at 40 %)
       ring   ── 2px spread, 15 %            (breathes to 8 %)
      dot     ── 6px circle, solid #ff6600
```

| part | token | value |
|---|---|---|
| dot | `--pilot-size-sm` / `md` / `lg` | 6px (canonical) / 8px / 12px |
| ring | `--pilot-size-ring` | 2px spread, constant across sizes |
| glow | `--pilot-glow-high` | `0 0 0 2px #ff660026, 0 0 10px 1px #ff6600aa` |
| shape | | circle (`border-radius: 50%`). See D-PL5. |

## States

| state | meaning | fill | glow | motion | used today |
|---|---|---|---|---|---|
| **off** | not available | transparent, 1px inset hairline in the idle colour | none | none | proposed |
| **idle** | available, not here | `--pilot-idle` (stone-500 at 35 %) | none | none | nav menu rows |
| **warm** (hover) | you are about to go here | `--pilot-warm` (`#ff6600aa`) | `--pilot-glow-warm` | 0.2s ease in | nav menu hover |
| **on** (active) | you are here / it is alive | `--pilot-flame` (`#ff6600`) | `--pilot-glow-high` ↔ `--pilot-glow-low` | breath 3.2s | nav current page |
| **alert** | needs a person | `--pilot-alert` (`#ff5a4a`, muon fault) | `--pilot-glow-alert` | **none**: steady | proposed |

`warm` applies automatically to an idle light inside a hovered `a` or `button`. Use `still` / `data-static` to burn without breathing, for example when many lights share a screen.

## Tokens

| token | value | from |
|---|---|---|
| `--pilot-flame` | `#ff6600` | chrome.css, logo, silk |
| `--pilot-warm` | `#ff6600aa` | chrome.css hover |
| `--pilot-idle` | `oklch(0.553 0.013 58.071 / 35%)` | chrome.css |
| `--pilot-alert` | `#ff5a4a` | muon `tokens.toml [dark] fault` |
| `--pilot-off-border` | `oklch(0.553 0.013 58.071 / 35%)` | idle colour |
| `--pilot-glow-high` | `0 0 0 2px #ff660026, 0 0 10px 1px #ff6600aa` | chrome.css |
| `--pilot-glow-low` | `0 0 0 2px #ff660014, 0 0 6px 0 #ff660066` | chrome.css keyframe |
| `--pilot-glow-warm` | `0 0 6px #ff660066` | chrome.css hover |
| `--pilot-glow-alert` | `0 0 0 2px #ff5a4a26, 0 0 10px 1px #ff5a4aaa` | proposed |
| `--pilot-breath` / `--pilot-breath-ease` | `3.2s` / `ease-in-out` | chrome.css |
| `--pilot-change` / `--pilot-change-ease` | `0.2s` / `ease` | chrome.css |

The flame is written as sRGB hex on purpose, because every live surface uses `#ff6600`. In OKLCH it is `oklch(0.696 0.204 43.49)`, which is **not** `palette.orange[500]` (D-PL1).

Typst: `dist/tokens.typ` exports `muni-pilot` (`#ff6600`) and `muni-pilot-dot(size: 4.5pt)`. Print has no glow and no breath.

## Motion

- **Breath:** `@keyframes pilot-breathe`, 3.2s, `ease-in-out`, infinite. The element's own shadow (`glow-high`) is both ends; 50 % is `glow-low`. Only the shadow moves, never the dot's size or fill. One breath every 3.2s is about 19 a minute, close to a resting human breath. It reads as alive without asking to be looked at.
- **State change:** background and box-shadow, 0.2s `ease`.
- **Never:** blinking, scale pulses, opacity pulses on the dot, or a breathing alert.

## Accessibility

- **Contrast.** `#ff6600` is 7.15:1 on black, 6.73:1 on the site's dark background (`oklch(0.147 0.004 49.25)`), but **2.94:1 on white** and 2.81:1 on the light chrome. That is just under the WCAG 1.4.11 non-text minimum of 3:1. In light mode the flame must not carry meaning alone (D-PL6).
- **Not colour alone.** The light always sits next to a label (the nav row name, `aria-current="page"`). The `PilotLight` component is `aria-hidden` unless you give it a `label`, in which case it becomes `role="img"` with that name.
- **Reduced motion.** `prefers-reduced-motion: reduce` stops the breath. The light holds at `glow-high`, which is still clearly "on". The export also drops the state transition. chrome.css stops its own animation in the same media query.
- **Idle is faint on purpose.** At 35 % alpha it is decoration, not information. The row's text carries the meaning.

## Do / don't

| do | don't |
|---|---|
| one flame per view | orange headings, buttons, borders and a flame on the same screen |
| put it next to a label | use it as the only signal |
| let the live one breathe | breathe idle, hover or alert lights |
| keep alerts steady and red | turn an alert orange or make it pulse |
| use the tokens (`var(--pilot-*)`) | hand-copy `#ff6600aa` and shadow strings |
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

`web/src/styles/chrome.css` (the nav and footer shared by the Next site and the shop) is still uncommitted work on the shop-fold branch. The token refactor ships as a patch: `assets/pilot-light/chrome.css.diff`. It imports `pilot-light.css`, swaps every literal for a `var(--pilot-*)`, and replaces `@keyframes site-nav-pilot` with `pilot-breathe`. The rendered pixels do not change. A headless Chromium harness rendered the nav menu before and after the patch, in light and dark schemes, with the breath frozen at 0, 800 and 1600 ms and with a row hovered. All 16 screenshots match byte for byte. Samples are in `assets/pilot-light/chrome-*-{before,after}-*.png`.

**StatusIndicator** is the square task-status dot (complete / active / pending / error / offline). `statusToPilot` maps it onto pilot states: active → on, pending → idle, error → alert, offline → off. `complete` has no pilot equivalent. StatusIndicator's look is unchanged for now (D-PL4).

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

## Decisions for Cam

- **D-PL1: One orange.** Five oranges are live for one flame:
  - `#ff6600`: nav, logo, 3D, silk, Typst `muni-orange`.
  - `#ff6a00`: muon `sel`, the shop, home server.
  - `#ff5f00`: muon `[neon]`, the papers, post.css, covers, Earthrise.
  - `#F25C1F`: vcad brand spec.
  - `oklch(0.705 0.213 47.604)` ≈ `#ff6900`: `design/tokens/color.ts` `orange.500`, wrongly commented "#ff6600".

  `landing.css` and chrome.css also use `oklch(0.705 0.191 47.604)`, which is Tailwind orange-500 (`#f97316`). Recommendation: `#ff6600` for Muni (logo, silk and nav already agree), fix the `orange.500` comment or value, and leave muon its own `#ff6a00`.
- **D-PL2: What the flame means.** muon reserves orange for focus and forbids on-state and current-location. muni.works and Kywy use it for exactly those. Either Muni forks the rule (as this doc does: "here or alive"), or the nav's current-page dot loses its orange.
- **D-PL3: One glow, one breath.** The values today:
  - nav: 3.2s breath, 2px + 10px glow.
  - post probe: 2px at 90 % + 12px at 55 %.
  - p-glow: 4s. p-breathe: 6s.
  - Earthrise rings: ~2.2s. Shop loader: 1.6s. vcad mark: 2.4s.
  - StatusIndicator: Tailwind `animate-pulse`, 2s, on opacity.

  muon allows glow only on the focused window's edge, and the shop and home server strip it entirely. Recommendation: the nav values are canonical; the others adopt the tokens or document why they differ.
- **D-PL4: StatusIndicator vs PilotLight.** StatusIndicator is square and pulses on `error`, against muon's "faults never pulse". Options: render active/pending/error/offline through PilotLight, or keep it square and drop the error pulse.
- **D-PL5: Round or square.** The nav dot is round. The design system ("zero border radius"), StatusIndicator, lore's `.atlas-flame` and the shop (`border-radius: 0 !important` everywhere) are square. A round pilot light needs an explicit exemption in the shop.
- **D-PL6: Light mode.** `#ff6600` on white is 2.94:1, under 3:1. muon's light theme uses `#d45500` (3.6:1). Adopt a light-mode flame, or accept it because the light always has a label?
- **D-PL7: Reduced motion.** The nav and Earthrise stop. The shop loader only slows to 3.2s. muon sets every duration to 0. Recommendation: stop everything.
- **D-PL8: Idle colour.** The idle dot uses Tailwind stone hue 58.071, while `palette.stone` uses hue 106.424 and muon uses `faint #6b5a44`. Pick one warm grey.
- **D-PL9: ribt purple.** Three values: `#b388ff` (landing, papers), `#b26bff` (muon neon violet) and `oklch(0.68 0.22 300)` (design chart 4).
- **D-PL10: Alert.** The proposed alert is muon's `#ff5a4a`, steady. The vision paper's `fault` is `#ff2052`, which is vcad's family red. Using the same red for "failed" and "vcad" is ambiguous.
- **D-PL11: An orange lint.** muon's studio flagged "orange discipline erodes… needs a lint". A check that refuses `--pilot-flame` and `#ff6600` outside approved selectors would keep principle 1 true.
