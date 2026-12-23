# PCB

Covers every Muni circuit board: mask, silk, finish, silk typography, title block, logo and labels. Values are in `tokens/media/pcb.ts`.

Outputs:
- `dist/pcb/stackup-white.kicad_sexpr` and `stackup-flame.kicad_sexpr`: paste into `(setup (stackup …))`.
- `dist/pcb/board.json`.

## The board

| | standard | source |
|---|---|---|
| mask | matte black, `#121316` (KiCad "Black" for fab) | badj, hart, nerv, kore, brain |
| finish | ENIG | every board |
| silk | **white** (family standard; every fab makes it) | STANDARD.md, hart, nerv |
| silk, flame option | orange `#FF6600`, one board at a time, after the CM confirms capability. White is the fallback | badj, set_finish.py, torc |
| copper art | bare ENIG through mask openings: the logo, phase letters | limb-controller, torc A24 |

**One flame on a board.** With white silk, the flame is the gold logo or nothing. On an orange-silk board the whole silk layer is the flame, so the board carries no other accent (P1).

## Silk typography

- **Font:** KiCad stroke font, or the vcad stroke font drawn as lines. Never TrueType. vcad's font has 54 characters and drops the rest without a warning, including the `·` and `−` this spec asks for; add those two glyphs in vcad.
- **Cap height:** at least 0.7 mm. Sizes: title 1.65, label 1.0, legend 0.8, fine 0.7 mm. badj has 17 texts below 0.8 mm and some at 0.62; fix them at the next revision.
- **Line width:** `max(0.15 mm, 0.15 × height)`. Strokes keep 0.35 mm from copper.
- **Case:** UPPER for the title block and connector labels. Values keep their own case (`0x3C`, `4L · 1.6MM`).
- **Separator:** ` · `.

## Title block

Every board carries this block, on the back if the front is crowded:

```
MUNI · BADJ
REV A1
CODE FEEAC9F          first 7 hex of the Loon master's SHA-256
4L · 1.6MM · ENIG / BLK
[ SN ________ ]       write-on box
```

Revision format: `REV <letter><n>`, so `REV A1`, `REV A2`, `REV B1`. This replaces `REV 0.1`, `rev C`, `v0 · rev A` and `REV A2.7` (P2).

## Labels and marks

- **No refdes or values on silk.** They go on the Fab layer.
- **No ratings** are printed, until they are certified.
- **Connectors:** the name (`SWD`, `CAN`, `U V W`) plus a pin-1 mark (a filled triangle or dot), and a pin legend on the back for anything a person wires by hand (`1 GND 2 STOP_NC …`).
- **Polarity and direction:** `+`/`−` at the pads; `IN` / `OUT` arrows on power paths. Bus-voltage warning triangles above 48 V.
- **Jumpers and shunts** say what they do: `SHUNT 1-2 = RUN`.
- **Test points:** `TP` plus the net name in fine size. Group them along one edge.
- **Board-ID EEPROM** on every board that hosts firmware (STANDARD.md).

## Logo

- **Footprints:** `muni:muni_logo_{8,12,16,20}mm`, with front, back and `_gold` variants (`electronics/brand/muni.pretty`). The gold variant is bare ENIG with the mask opened.
- **Placement:** one logo per board, the gold variant preferred, never smaller than 8 mm.
- **Clear space:** one i-dot diameter on every side.

## Renders

Board renders use the stackup colors: matte black mask, the chosen silk, ENIG `#D9A84C`. vcad's PCB preview defaults to a green mask and white silk; set it to black. Use the hardware loons' `pcb` green only for third-party boards.

## Migrate

- Restore `electronics/STANDARD.md` (deleted; recoverable with `git show 67474a4:electronics/STANDARD.md` in rose), pointing here.
- Fix badj's sub-0.7 mm text.
- Set the A27 torc stackup colors.
- Normalize revision strings.
- Unify the mask black: badj `#121316`, KiCad `"Black"` and lymb `#121213`.

## Decisions

- **P1: silk color.** White as standard with a gold logo (as proposed), or orange `#FF6600` silk for every board (badj, torc)? Orange is a cosmetic request that not every fab offers.
- **P2: revision format.** `REV A1`?
