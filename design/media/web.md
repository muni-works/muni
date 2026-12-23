# Web

Covers muni.works (Next.js), the shop (Astro, `web/shop`), research posts, OG cards and any page Muni publishes.

## Setup

```css
@import "./rhym.css";       /* roles: --rhym-bg, --rhym-text, --rhym-sel, … ; type, motion, families */
@import "./pilot-light.css";  /* the dot, if the page has one */
body { background: var(--rhym-bg); color: var(--rhym-text); font: var(--rhym-text-body)/1.6 var(--rhym-sans); }
```

`npm run build` in `design/` writes both files to `design/dist/` and leaves `web/` alone. When a page adopts the dot, `npm run sync:web` copies `pilot-light.css` to `web/src/styles/`. Copy `rhym.css` by hand when the first page adopts it.

Themes: dark is the default. Light follows `prefers-color-scheme` unless the page sets `data-theme`, so a page that is always dark must set `data-theme="dark"`. On light the flame is `#d45500`. hc follows `prefers-contrast: more` or `data-theme="hc"`.

## Rules

- **One flame per view.** On a page, the orange marks where you are or what is live:
  - the nav's current page (pilot light dot)
  - the focused control
  - the one hero mark (the Earthrise seed)

  Links are text-colored with an underline. Hover can tint the underline orange. Buttons are outlined and get the `sel` fill on hover or focus, as in the shop's title strip. One main button per page may be orange at rest.
- **Type.** Page and section titles are Plex Serif 400, tightly tracked (−0.02em), as on kinepedia. Body is Plex Sans 14–16px at 1.6 leading. Values, prices, specs and code are Plex Mono 500 with tabular figures. Section labels are tracked caps: mono 600, +0.12em, 11px, in `label`. Sentence case everywhere else.
- **Surfaces.** `bg`, then `surface` for cards and menus, then `raised` for inputs and pressed rows. Hairlines are `line`. Containers are outlined in `line-hi`. Buttons, inputs and menus are outlined in `edge`, which passes 3:1. No shadows, menus included: `raised` and an outline lift them.
- **Sticky headers.** The page's "on this page" strip stays at the top and marks the current section in ink, since the nav holds the one flame. Beside a wide column, section titles stick too. Neither animates.
- **Radius 0,** except the round pilot light. No pills and no rounded buttons. The shop enforces `* { border-radius: 0 !important }`. That leaves the nav dot round, because `*` does not match `::before`, but it would square a `.pilot-light` element: exempt that class if the shop uses it.
- **Motion.** `transition: background var(--rhym-dur-select) var(--rhym-ease)` on the way in, nothing on the way out. Page loads don't animate. The only loop on a page is the pilot light's 3.2 s breath, or a hero canvas. Everything stops under reduced motion, loaders included (a stopped loader's light rests in the middle). The vision post's art keeps its slow fade.
- **Families.** Product names in prose are wrapped in `.name.n-<family>` and colored with `--rhym-family-*` or `--rhym-product-*`. That's the same mechanism as `build-posts.mjs`.
- **Images and renders.** Alt text says "render" when it is one. Hero art may use neon and glow; UI may not.
- **OG cards** (`web/src/styles/og.css`): 1200×630, bg `#0b0907`, kicker in Plex Mono 500 19px +0.1em `label`, title in Plex Sans 600, logo 40px high. This is already on system.
- **Favicon.** Missing today. Spec: the i-dot alone, a flame circle (`#ff6600`) on `#0b0907`, at 32/180/512px plus SVG (see identity.md).

## Components

Pages take `components/core.css` and `components/page.css`. The site shows every part on `/pages`, and working together on `/screens/shop` and `/screens/article`.

- **Top of a site:** mark, places, one action. The pilot light marks the current place.
- **Product page:** plate, serif title, price, choices as chips, then the one main button. Then panels, a table, folds and cards.
- **Article:** Plex Serif 18px in a 660px column. Sources open in a popover next to the text. Bold is Plex Sans 600: an underline would read as a link.
- **Dialogs** are for pages only, when an answer is needed before going on.
- **Cards** light up their name bar and leave the picture alone.

## State of the sites

| surface | on system | drift |
|---|---|---|
| research posts (`post.css`) | warm palette, Plex | flame `#ff5f00`, neon status, `#ff2052` errors, 2–3px radii and pills, orange tags and buttons at rest |
| OG cards (`og.css`) | yes | Plex is loaded from Google Fonts; self-host it |
| shop (`web/shop`, PR #54) | "Pilot Light, shop edition" | flame `#ff6a00`, its own status hues, loader only slows under reduced motion |
| nav and footer (`chrome.css`, uncommitted) | warm, Plex, pilot dot | Tailwind stone oklch values, not roles |
| landing, home, viewer (`globals.css`, `landing.css`) | no: v1 | orange "Read the vision" bar at rest (`home.css:27`), Berkeley Mono + Space Grotesk, zinc `#09090b`, `--orange` `oklch(0.705 0.191 47.6)`, 0.15s ease |

### Migrate, in order

None of this is done. Every step changes the live site, so each is Cam's call.

1. Run `npm run sync:web`, then apply `assets/pilot-light/chrome.css.diff` when chrome.css lands.
2. Swap chrome.css oklch literals for `--rhym-*` roles, and drop its menu shadow (`0 20px 50px -18px`).
3. Point `post.css` `--p-*` at `--pl-*`, use the fault red for errors, and square its pills and buttons.
4. Make the shop `tokens.css` an alias layer over `rhym.css`, and stop its loader under reduced motion.
5. Move globals and landing to Plex and warm roles. The "Read the vision" bar may keep its orange fill as the page's one main button. This is the visible change; screenshot it before and after.
