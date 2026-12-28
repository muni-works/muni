# Municipal Robotics — Product Assembly Manuals

User-facing hardware assembly, wiring, and commissioning manuals for every product in the Municipal Robotics lineup. Set in [Typst](https://typst.app) using the Muni Research Blog house style (`rhym` / Pilot Light tokens, IBM Plex Sans + IBM Plex Mono) paired with IKEA-inspired isometric/exploded CeTZ illustrations, 1:1 millimeter fastener gauges, detail loupes, and DO / DO NOT checks.

## Two Editions from One Source

Every `<product>.typ` compiles to two PDF stocks (plus optional HTML for `muni.works`):

- **`<product>-manual.pdf`** (`--input stock=dark`, default): Warm-black Pilot Light screen edition (`#0b0907` background, `#e8e1d2` ink, `#a08d70` labels, strictly one `#ff6600` flame per page), matching the Muni Research blog.
- **`<product>-manual-print.pdf`** (`--input stock=light`): Warm paper bench-print edition (`#f3eee4` / `#fbf8f2` stock, `#1a140e` ink, `#d45500` flame) so printing at 100% scale on a shop laser/inkjet printer uses minimal toner and preserves exact 1:1 fastener gauge dimensions.

## Product Lineup

| Category | SKU | Source | Screen PDF | Bench-Print PDF |
|---|---|---|---|---|
| **Robots** | `MUNI-ROOK-FULL` | `rook-full.typ` | `rook-full-manual.pdf` | `rook-full-manual-print.pdf` |
| | `MUNI-ROOK-MINI` | `rook-mini.typ` | `rook-mini-manual.pdf` | `rook-mini-manual-print.pdf` |
| | `MUNI-LYMB` | `lymb.typ` | `lymb-manual.pdf` | `lymb-manual-print.pdf` |
| | `MUNI-SKUL` | `skul.typ` | `skul-manual.pdf` | `skul-manual-print.pdf` |
| | `MUNI-FROG` | `frog.typ` | `frog-manual.pdf` | `frog-manual-print.pdf` |
| | `MUNI-KYWY` | `kywy.typ` | `kywy-manual.pdf` | `kywy-manual-print.pdf` |
| **Tools** | `MUNI-CHUK-V3` | `chuk.typ` | `chuk-manual.pdf` | `chuk-manual-print.pdf` |
| | `MUNI-GRYP` | `gryp.typ` | `gryp-manual.pdf` | `gryp-manual-print.pdf` |
| | `MUNI-KNUB` | `knub.typ` | `knub-manual.pdf` | `knub-manual-print.pdf` |
| **Electronics & Power** | `MUNI-NERV` | `nerv.typ` | `nerv-manual.pdf` | `nerv-manual-print.pdf` |
| | `MUNI-PAD-600W` | `pad.typ` | `pad-manual.pdf` | `pad-manual-print.pdf` |
| | `MUNI-NOGN` | `nogn.typ` | `nogn-manual.pdf` | `nogn-manual-print.pdf` |
| | `MUNI-HART` | `hart.typ` | `hart-manual.pdf` | `hart-manual-print.pdf` |
| | `MUNI-TORC` | `torc.typ` | `torc-manual.pdf` | `torc-manual-print.pdf` |

## Building

All builds use the bundled OFL IBM Plex OTFs (`fonts -> ../vision/fonts`) with `--ignore-system-fonts` for bit-reproducible layout:

```bash
make -j8          # Build all 14 screen PDFs + all 14 bench-print PDFs (28 PDFs)
make web-docs     # Copy all PDFs into ../../web/public/docs/manuals/
make png          # Render 130 PPI page PNGs into out/ for visual inspection
```
