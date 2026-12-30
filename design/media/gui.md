# GUI

Covers product and app UI: muon (the OS shell and `muon-tty`), vcad, consoles, robot and arm control panels, tablets on the shop floor, and data viz. muon's `docs/design.md` is the full reference. This page is the Muni summary plus the parts muon doesn't cover.

## The feel

1. **The machine is the interface.** Show the thing and let people take hold of it. Controls beside it say the same thing in numbers, and both move together.
2. **Space, not boxes.** Only what you can press or type in has a surface. No window frames, title bars or rules between rows.
3. **Quiet until you're there.** Limits, fine marks and arrows appear on the part being touched. At rest there are two text sizes and two weights.
4. **It pushes back.** A dragged value catches at home and stiffens before a limit. The math is `components/feel.ts`, and the web and native scales both run it.
5. **One orange thing.** The pilot light, or a page's one main button. On a console it is the ring on the arm's flange. The caret is the only orange text.

muon keeps its own shell rules (windows, the orange focus path); this page covers what Muni builds on top.

## Sizes

| what | pointer | finger |
|---|---|---|
| button, chip, toggle | 32px | 48px |
| text field | 36px | 48px |
| list row | 44px | 48px |
| scale | 52px | 56px |
| Stop | 40px | 56px, or docked to the bottom edge |

Text is Plex Sans 14px, readings are 22px, limits are 11px. Weight 500 marks names and buttons, 600 only Stop. A coarse pointer picks finger sizes. Terminals and TUIs stay on the character cell (see text.md).

## States

| state | treatment |
|---|---|
| rest | text on `raised`; a second choice has no surface |
| pointer | `hover`, 80ms in, instant out |
| keyboard focus | 2px ink outline; a bar beside a scale; a 2px ink line under a field. Never orange |
| pressed, held | `press` |
| on | a filled square, or an ink underline on the picked chip, tab or row |
| off | an empty square in `edge` |
| disabled | `faint` words, no surface, plus a reason, in words |
| destructive | press once to arm (the label says what will happen), press again to commit; lets go after 4s |
| fault | `fault` heading and a bar on the left, with the next step in the same block. Steady: never fades, pulses or leaves by itself. Takes focus |
| no signal | the word "lost". Never the last number |

High contrast gives every surface a 2px edge.

## Scales

- A scale shows its limits, its home, the target (a thin mark) and where it really is (the bar and the number).
- A group draws one shared range (`from`, `to`), so zeros line up and a pose can be read as a shape.
- Drag anywhere on it; the drag is relative, so nothing jumps. Shift is ten times finer. Type a number and press Enter to go there.
- Hold an arrow to keep moving. Letting go, sliding off or losing the window stops it.

## Data

- **Never render fake data.** If the backend is missing, hide the surface rather than show placeholders.
- **Readouts.** Plex Sans at 22px, tabular figures, the unit dimmer than the number. Readouts never animate; they update in place.
- **Trust glyphs:** ■ measured, ● derived, ◐ modeled, ○ unknown. Never color.
- **Charts.**
  - TUI: cell-resolution bars `▁▂▃▄▅▆▇█`.
  - GUI: may draw lines, without frames or gridlines.
  - Series: the first series is `text`, then `label`. Status colors appear only to mean status. Product neons are used only when the series *are* products.
  - Never orange, unless the series is the one you're focused on.
- **Robots and arms.** Machine state mirrors the hardware light language in industrial.md: steady = operating, 3.2 s breath = standby, red steady = fault or e-stop. The on-screen machine pilot light uses the same states as the physical one.

## Accessibility

Every theme meets AA; `npm run check` enforces it. hc mode doubles every edge to 2px and turns labels into values. Reduced motion sets all durations to 0 and stops every loop; lights stay lit. A stopped loader's light rests in the middle. Status is never shown by color alone: there is always a word or glyph.

## Consoles

- **Stop is always there.** One press, never armed, in the top bar on a desk and docked to the bottom edge on a phone. It is a software stop, not the e-stop; the red mushroom on the machine is the real one.
- **No modals.** Nothing may cover or block Stop. Commands and menus are popovers, deletes arm in place, faults are blocks in the page.
- **Escape** closes what is open, or backs out of an armed button. With nothing open it stops the machine.
- **Hold to move.** The machine moves only while the button is held. Letting go, leaving the button, losing the window or the focus all stop it.
- **After a stop** the controls lock until someone presses Start again.
- **Preview before moving.** A target shows as an outline of the arm. Pointing at a recording draws the path it will take.
- **What happened** is one line at the bottom. Press it for the history.

## Components

| file | what is in it |
|---|---|
| `components/core.css` | buttons, toggles, chips, checks, fields, menus, commands, dialogs, tabs, folds, tips, lists, facts, tables, tags, status, toasts, progress, empty states |
| `components/scale.ts`, `scale.css` | `<rhym-scale>`, a value you can grab |
| `components/limb/` | `<rhym-limb>`, the 3D arm. Needs three |
| `components/page.css` | site top and bottom, "on this page" strip, page heads, reading, sources, figures, plates, cards, buying, big readings |
| `components/console.css` | machine name, Stop, readings, faults, history |
| `components/rhym.css` | all the CSS |
| `components/rhym.ts` (`dist/rhym.js`) | the behaviors HTML doesn't have, switched on per element with `data-r`, and the scale. Call `rhym()` once |
| `components/index.ts` | React wrappers for when React owns the state: `ArmButton`, `Toggle`, `Chips`, `Dialog`, `PilotLight`. The two elements work in JSX as they are |
| `components/qml/` (`dist/qml/Rhym/`) | the native set for Qt Quick: `Button`, `Stop`, `Toggle`, `Chips`, `Field`, `Scale`, `Entry`, `Fault`, `Reading`, `Light`, `Label`, and a `Theme` built from the tokens |

A part gets in only if the shop page, the article, the console or a native app needs it. The design site shows each one live with its code. Menus, commands, dialogs, tabs, tables, toasts and the 3D arm have no native version yet. Other toolkits read `dist/tokens.json` (DTCG).

## State and drift

| product | state |
|---|---|
| muon shell, muon-tty | where rhym started; it keeps its own window and focus rules. `muon-tty/src/theme.rs` and the ghostty theme still use pre-Pilot-Light "command-center" values (bg `#070605`, accent `#ff8a1f`, which is not Muni's flame); they should read `[warm]` |
| vcad app | own system: Inter + Berkeley Mono, radii 3–20px, accent `#F92672`, a pink-red. Its brand spec (zero radius, hairlines, orange `#F25C1F`) is close to rhym. Its orange becomes the family neon, `#ff2052` |
| frog (iOS, macOS) | native Apple look, green accent. Native Apple apps keep the platform's controls, type and palette; names, words and honest numbers still follow rhym |
