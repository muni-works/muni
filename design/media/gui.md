# GUI

Covers product and app UI: muon (the OS shell and `muon-tty`), vcad, consoles, robot and arm control panels, tablets on the shop floor, and data viz. muon's `docs/design.md` is the full reference. This page is the Muni summary plus the parts muon doesn't cover.

## Model

**The GUI is the TUI at a higher resolution.** Every surface is laid out on character cells, so the same screen works over SSH on a CNC controller, on a 4K monitor and on a family tablet.

| density | cell | row | type (label / body / value / title) | targets |
|---|---|---|---|---|
| tty | 1×1 | 1 | the terminal's | keys |
| desktop | 9×20 px | 20 | 11 / 14 / 15 / 12 | pointer |
| desktop-large | 11×24 px | 24 | larger | pointer |
| tablet, phone | 12×24 px | 48 (2 cells) | 13 / 17 / 18 / 14 | 48px touch |

A coarse pointer selects tablet density automatically. Padding is 1 cell, and groups are separated by half a row.

## The focus path

- **Selection** means "here", so it is the one place orange is a solid fill: a `sel` fill with `sel-ink` (black) text and no outline. In the TUI it's truecolor `48;2;255;102;0` (generated from `FLAME`), with reverse video as the fallback.
- **Two orange marks** may appear only when they are nested on the same path: the focused window's strip and the selected row inside it.
- **Orange text** is the caret of the focused input and nothing else.
- **Glow** goes only on the focused window's edge, in the GUI only. The TUI and hc mode have none.

## States

| state | treatment |
|---|---|
| rest | text on bg |
| hover / focus | `sel` fill, black ink; 80ms in, instant out |
| pressed | `sel-press` |
| on | ■ marker or an inverted text block. Never orange (only the pilot light dot may mean "alive", and only outside the focus path; S3) |
| off | □ |
| disabled | `faint` glyphs plus a reason, in words |
| destructive | press once to arm (the label changes to say what will happen), press again to commit; disarms after 4s |
| fault | `fault` edge, ▞▞▞▞ hazard stripe, a FAULT block. Steady: never fades, pulses or auto-dismisses. Takes focus. `#ff5a4a` on dark, `#c42020` on light. |
| idle light | `#6b5a44`, or `#8a7a64` on light |
| main button | one per page may be orange at rest; the rest are outlined |

## Windows, panels, readings

- **Window:** something you work in. Its title is set into the top border in tracked caps, as in muon and the Forgejo landing page.
- **Panel:** facts you look up. Its title is an inverted bar, as on kinepedia.
- **Readings:** a small sans label over a large Plex Mono value.
- **Plate:** a render or drawing on a fine grid with corner marks, its name and facts along the bottom.

## Controls

On/off is ■/□, never an iOS-style switch. Sliders are a 1px track with a cell-wide thumb. Chip groups are inverted blocks. Overlays sit on a one-color scrim, with the title set into the top border in tracked caps. Toasts slide in over 140ms and never cover a fault.

## Data

- **Never render fake data.** If the backend is missing, hide the surface rather than show placeholders.
- **Readouts.** Plex Mono 500, tabular figures, units after a thin space. Readouts never animate; they update in place.
- **Trust glyphs:** ■ measured, ● derived, ◐ modeled, ○ unknown. Never color.
- **Charts.**
  - TUI: cell-resolution bars `▁▂▃▄▅▆▇█`.
  - GUI: may draw lines, but on the cell grid, with hairline axes in `line`.
  - Series: the first series is `text`, then `label`. Status colors appear only to mean status. Product neons are used only when the series *are* products.
  - Never orange, unless the series is the one you're focused on.
- **Robots and arms.** Machine state mirrors the hardware light language in industrial.md: steady = operating, 3.2 s breath = standby, red steady = fault or e-stop. The on-screen machine pilot light uses the same states as the physical one.

## Accessibility

Every theme meets AA; `npm run check` enforces it. hc mode doubles every edge to 2px and turns labels into values. Reduced motion sets all durations to 0 and stops every loop; lights stay lit. A stopped loader's light rests in the middle. Status is never shown by color alone: there is always a word or glyph.

## Components

`components/rhym.css` holds plain classes for buttons, toggles, chips, inputs, sliders, windows, rows, status, faults, toasts and tables. It needs `dist/rhym.css` and no framework; the design site's `/components` page shows each one live.

`components/` also holds React versions of Button, Card, StatusIndicator and PilotLight. Those are v1 Tailwind components. New GUI work reads `dist/rhym.css` roles or `dist/tokens.json`. A QML or native app reads `tokens.json` (DTCG).

## State and drift

| product | state |
|---|---|
| muon shell, muon-tty | the source of these rules. `muon-tty/src/theme.rs` and the ghostty theme still use pre-Pilot-Light "command-center" values (bg `#070605`, accent `#ff8a1f`, which is not Muni's flame); they should read `[warm]` |
| vcad app | own system: Inter + Berkeley Mono, radii 3–20px, accent `#F92672`, a pink-red. Its brand spec (zero radius, hairlines, orange `#F25C1F`) is close to rhym (S7) |
| frog (iOS, macOS) | Apple-native, green accent: intentionally off-system (G1) |
| StatusIndicator | square; errors are steady. "In progress" holds steady |

## Decisions

- **G1:** Are native Apple apps (frog) exempt, or do they take the warm palette, Plex and the flame?
- **G2:** Sound in the GUI. muon has none; the v1 sound library has UI ticks. Opt-in only (see motion.md)?
