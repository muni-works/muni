# Industrial design

Covers the machines: Rose, the limbs (lymb), tools (gryp, chuk), Kywy, the cortex heads, nodes and enclosures. This page sets colour, material and finish (CMF), the light language, labels and safety. Values are in `tokens/media/industrial.ts`; output is `dist/cmf.json`.

## Rules

1. **Two body tones,** both satin. Black `#121213` is the default; white `#ECECE9` is the white colourway, in which metal stays black.
2. **One accent per product, at the working end:** the tool flange ring, the grip pad, Kywy's bill tip, the cortex ear panels. The accent is the product's flame and, where it lights, its pilot light.
3. **One finish family per assembly.** gryp v2 failed with "four finishes in 20 mm". Plastic is satin, metal is black anodized, and glass is the only gloss.
4. **Hide the mechanism.** No screws on visible faces. No stripes, logos or panels on links. No brown, no gradients, no decorative perforation.
5. **At most one small logo per product,** and never on the accent.

## Materials

| part | material | process | colour | finish |
|---|---|---|---|---|
| shells, sleeves | PA12 | MJF, dyed, vapour-smoothed | body | satin |
| shells (MVP → 1k units) | PETG → PC/ABS | FDM → injection moulded, MT-11010 texture | body | satin |
| structural metal | 6061 / 5052 aluminium | machined, Type II anodize | black | satin |
| accent ring or inlay | SLA resin or fluorescent masterbatch | printed or moulded, bonded flush | flame | satin |
| grip faces | TPU | printed or cast | flame | matte |
| gears, racks | POM | machined or moulded | black | as moulded |
| light pipes | PC / PMMA | moulded | clear | frosted |
| screens, windows | glass | dead-front black | black | gloss |
| fasteners | steel | black oxide | black | hidden |

**The accent colour.** Target `#ff6600`. Physical media can't hit a hex, so each process carries its own approved sample:
- a masterbatch or resin chip
- an anodize panel
- a TPU swatch

Approve against a printed Pantone 1505 C reference under D50 light. Record the approved sample's supplier code in `cmf.json` (I1).

**Family colourways** (cortex heads, product variants): the neon goes on the accent part only. Make `#39ff14`, world `#00f0ff`, body `#ff2052`, power `#ffd400`, mind the flame, silicon `#4d4d4f`.

## Light language

Every machine speaks the same light, and every screen mirrors it (gui.md).

| state | colour | pattern |
|---|---|---|
| off | none | dark |
| **standby: alive, ready** | flame | **breath 3.2 s ease-in-out.** The pilot light: the tip stays lit while the machine sleeps |
| operating | flame | steady |
| needs attention | yellow `#e9c84a` | steady |
| fault | red `#ff5a4a` (the one alert red) | steady. It never breathes, and any screen shows it as a word |
| e-stop | red | steady. Physical button: red mushroom on a yellow ground (ISO 13850) |
| camera or mic live | white | steady, wired in hardware, cannot be overridden by software |

- **One light channel per product** where possible (Kywy's bill is "the robot's single status channel").
- Light pipes are frosted, never a bare LED.
- Brightness follows ambient light.

## Labels

- **Rating plate** (where required): matte black vinyl or laser-marked. The title block follows the PCB format, `MUNI · ROSE / REV A1 / SN …`, in Plex Mono caps, plus the regulatory marks.
- **Safety labels** follow ISO 7010 pictograms and colours. They are exempt from the one-flame rule; safety colour wins.
- **Product name** appears once, small, in Plex Sans 600 sentence case or as the wordmark.

## The BVR rover (archived)

The rover-era look was safety orange or municipal yellow, powder coat, visible fasteners, amber marker lights and retroreflective chevrons. It suited a street vehicle and is kept with the archive. Its LED code made **orange = fault** (`mcu-leds`), which is the opposite of the pilot light. Don't reuse it.

## Migrate

- **lymb, kywy and the gryp renders:** the accent is `#ff6a00`, amber `g_warm` or `1.0 0.416 0` (yellow-shifted). Replace them with `rhym_flame` from `dist/render/materials.loon`.
- **body `vcad_export.py`:** its `satin_black` drifts from `#121213`.
- **nerv:** status LED colours are "OPEN". Use the table above.
- **badj:** the e-ink red pill is the fault colour, so badj's only status colour is red. It has no flame (no LED); the orange silk is its flame (P1).

## Decisions

- **I1:** physical flame references. Commission and approve masterbatch, anodize and TPU samples against `#ff6600`.
- **I2:** IEC 60204-1 indicator colours use green for normal and have no orange. Muni's flame-for-operating departs from it. Accept that for consumer and desk products, but use IEC colours on shop-floor machines (Shop stage and beyond)?
- **I3:** gryp's J7 accent. Cam floated an RGB LED; the flame ring is proposed. A light at the flange would then become the pilot light.
- **I4:** a node's status light pipe glows frog green ("There's no orange hardware"). Flame instead?
