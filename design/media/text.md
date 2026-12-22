# Text

Covers how Muni writes (voice, copy, naming) and plain text as a medium: READMEs, commit messages, CLI output, terminals, the TUI and e-ink.

## Voice

Muni sounds like a competent engineer explaining something real to a smart friend: plain, specific, unhurried.

- **Short and concrete.** Use numbers instead of adjectives ("2.1 kg, 0.4 mm repeatability", not "lightweight and precise").
- **No hype.** No exclamation marks, no emoji, no "simply", "just", "revolutionary" or "seamless". The only wink allowed is on the 404.
- **Honest about maturity.** Every spec is *measured*, *derived* or *modelled*, with the source quoted. Nothing is called measured before it is. No ship dates or safety ratings until they exist.
- **Say what happened, never blame.** Errors explain the failure and the next step. A button is a verb, three words at most.
- **Section titles are laconic** (vision D18). Far-future stages may be poetic; product copy may not.
- **People words for people.** Family-facing surfaces say "mum's tablet", not `pika`.
- **Rose is never gendered.** Write "Rose" or "it".

## Case and naming

- **Sentence case** for everything people read as language: headings, buttons, menus, titles.
- **Tracked caps** (mono 600, +0.12em) for structural labels only: section labels, window titles, table heads, silk title blocks.
- **Product names** (S6, proposed):
  - software, families and research products are lowercase: tang, vcad, phyz, frog, ribt, muon.
  - physical products and Rose are Title Case: Rose, Kywy, Torc Mini, Lymb Pro.
  - SKUs are lowercase-hyphenated: `torc-mini`.
- **Stages** are four-letter places: Desk, Shop, Road, City, Home, Moon, Mars, Star (vision D25).
- **Name criteria:** pronounceable, common, poetic (vision D29).
- **The company:** "Muni" in prose, "Municipal Robotics" in formal and legal text and headers, `muni` in the wordmark and handles.

## Micro-typography

- True minus `−`, times `×` and plus-minus `±`.
- Thin or no-break space before units (`12 V`, `0.4 mm`). A number never wraps away from its unit.
- Times as `2h` / `3d`. Dates as `2026-12-22` in data and `22 December 2026` in prose.
- No ellipses in UI: text that doesn't fit clips at the cell edge.
- No italics in the TUI; emphasis is bold.

## Plain text

- **READMEs:** the first line says what it is, in one sentence. Then usage, then details. Use box-drawing trees (`├──`) for hierarchies.
- **Commits:** conventional prefixes (`feat(web):`, `paper/vision:`), imperative, lowercase after the colon.
- **Email:** plain text. The signature is `-- ` then name, role and `muni.works`. No images, no tracking pixels.

## Terminal and CLI

Outputs: `dist/terminal/` contains ghostty, alacritty, kitty and Xresources themes, plus `ansi.json`.

| ANSI | colour | role |
|---|---|---|
| 0 | `#0b0907` | bg |
| 1 | `#ff5a4a` | fault |
| 2 | `#4fd88a` | ok |
| 3 | `#e9c84a` | warn |
| 4 | `#7f93d6` | foreign only (`ls` dirs). Muni never uses it |
| 5 | `#b08ad8` | code keywords only |
| 6 | `#4cc8e0` | info |
| 7 | `#e8e1d2` | text |
| 8 | `#4a3a2a` | box drawing |
| 9–14 | brights | as 1–6 |
| 15 | `#a08d70` | label |

- **Orange is deliberately not in the 16,** so no third-party program can paint the flame.
- **Selection** is truecolor `\e[48;2;255;102;0m` (generated from `FLAME`) with black ink. When `COLORTERM` isn't truecolor, fall back to reverse video (`\e[7m`).
- **CLI output** (Rust crates owo-colors, crossterm, nu-ansi-term): use the role mapping in `tokens/media/terminal.ts` (`cliRoles`).
  - Healthy output is uncoloured. Only exceptions get colour. Respect `NO_COLOR`.
  - Progress is cell bars `▁…█`. On/off is `■ □`. The trust glyphs are `■ ● ◐ ○`.
- **Required glyph set:** `─│┌┐└┘├┤┬┴┼━ ■□ ›‹↑↓↵ ▁…█ ▞ °·`. No Nerd Font icons.

## E-ink and small displays

E-ink panels (badj: black/white/red) follow the TUI. The text is the interface, with red for fault only. Draw the glyph set as bitmap Plex Mono at the panel's cell size.

## State

- Muni has no CLI colour convention today: frog, pond, loon and vcad each pick their own. The roles above are the convention to adopt.
- muon's own `muon-tty` theme and its ghostty theme still use pre-Pilot-Light values; these outputs are the corrected set.
- The repo README still says "pairs"; vision D29 renamed it to "duet".
