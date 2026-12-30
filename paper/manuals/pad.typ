// Muni Pad 600W — Wireless Floor Charging Pad + Foot RX Receiver Manual
// Grounded in electronics/pad/{README,foot-rx/README}.md and full/pad/{README,pad.loon}

#import "lib/ikea.typ": *

#let pad-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.5, 7.5, -4.2, 4.2, step: 1.0)

  // Bottom layer: 4 mm 6061-T6 aluminum cold plate + 2x slim Mean Well UHP-500-48 PSUs + center pad-tx PCB
  iso-block((-3.2, -2.8, -2.5), (6.4, 5.6, 0.22), top-fill: c-surface, right-fill: c-bg, left-fill: c-bg, stroke-col: c-line-hi, stroke-w: 0.65pt)
  // Rear PSU (under heels) & Front PSU (under toes)
  iso-block((-2.7, -1.9, -2.28), (1.3, 3.8, 0.55), top-fill: c-raised, stroke-col: c-label, stroke-w: 0.65pt)
  iso-block((1.5, -1.9, -2.28), (1.3, 3.8, 0.55), top-fill: c-raised, stroke-col: c-label, stroke-w: 0.65pt)
  // Center dual-channel pad-tx 140 x 95 mm PCB
  iso-block((-0.9, -1.0, -2.28), (1.8, 2.0, 0.32), top-fill: c-bg, stroke-col: c-info, stroke-w: 0.75pt)

  // Exploded middle layer: Humpless 38 mm standing deck + 2x 10T Litz TX coils (260 mm c-c)
  iso-block((-3.5, -3.1, -0.35), (7.0, 6.2, 0.38), top-fill: c-surface, right-fill: c-raised, left-fill: c-bg, stroke-col: c-text, stroke-w: 0.85pt)

  // Two TX coils seated at y = +/- 1.55 (representing y = +/- 130 mm, 260 mm c-c)
  for cy in (-1.55, 1.55) {
    iso-drum((0.15, cy, 0.03), 1.15, 0.14, body-fill: c-raised, top-fill: c-bg, stroke-col: c-text, stroke-w: 0.7pt, bore: 0.48)
    // 5 mm EPDM foot-guiding rim outline around coil
    let rx = 1.45
    let ry = 0.85
    let c = iso(0.15, cy, 0.18)
    circle(c, radius: (rx, ry), fill: none, stroke: 0.9pt + c-label)
  }

  // 3 flush AprilTag fiducials along front edge (+x)
  for fy in (-1.9, 0.0, 1.9) {
    iso-block((2.35, fy - 0.3, 0.03), (0.55, 0.55, 0.06), top-fill: c-text, stroke-col: c-text, stroke-w: 0.5pt)
  }

  // ONE FLAME ON COVER: 100 kHz resonant wireless flux field between right TX coil & hovering Foot-RX!
  let tx-c = iso(0.15, -1.55, 0.25)
  let rx-c = iso(0.15, -1.55, 1.85)
  for rz in (0.65, 1.05, 1.45) {
    let rc = iso(0.15, -1.55, rz)
    circle(rc, radius: (1.05, 0.58), fill: none, stroke: (paint: c-sel, thickness: 0.9pt, dash: (3pt, 2pt)))
  }
  line((tx-c.at(0), tx-c.at(1) + 0.1), (rx-c.at(0), rx-c.at(1) - 0.15), stroke: 1.3pt + c-sel, mark: (end: ">", fill: c-sel, size: 0.18))

  // Hovering Foot-RX assembly (sole cavity + 68 x 74 mm foot-rx PCB)
  iso-drum((0.15, -1.55, 1.85), 0.95, 0.16, body-fill: c-raised, top-fill: c-surface, stroke-col: c-sel, stroke-w: 0.9pt, bore: 0.4)
  iso-block((-0.45, -2.15, 2.35), (1.25, 1.15, 0.22), top-fill: c-surface, stroke-col: c-text, stroke-w: 0.8pt)
  explode-line((0.15, -1.55, 2.05), (0.15, -1.55, 2.35), col: c-line-hi)

  // Labels
  content((3.95, 2.15), anchor: "west", text(font: mono-m, size: 5.8pt, fill: c-sel, tracking: 0.08em)[300 W × 2 · 100 kHz · 10 mm GAP])
  content((-4.1, 1.65), anchor: "east", text(font: mono, size: 5.5pt, fill: c-label)[38.0 mm HUMPLESS DECK · 360° RAMP])
  content((-4.1, -1.75), anchor: "east", text(font: mono, size: 5.5pt, fill: c-label)[2 × UHP-500-48 ON 4 mm COLD PLATE])
  content((4.15, -1.15), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[3 × FLUSH APRILTAGS])
})

#show: assembly-manual.with(
  sku: "MUNI-PAD-600W",
  title: "Pad 600W & Foot RX",
  subtitle: "Humpless Dual-Channel 100 kHz Wireless Floor Charging Pad & Sole Receiver Assembly",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "DRAFT V1/V3 · ROUTED & MCAD VERIFIED — SINGLE-COIL BENCH LCR TEST PENDING"),
  readouts: (
    ("Footprint", "824 × 768 × 38 mm"),
    ("Power", "600 W (2 × 300 W)"),
    ("Resonance", "100 kHz SS · 10 mm Gap"),
    ("PSUs", "2 × UHP-500-48 Fanless"),
    ("Build Time", "90 min"),
  ),
  cover-art: pad-cover-art,
  safety-gate: (
    [*Mains AC & 48 V DC energy:* The two `UHP-500-48` supplies accept `115/230 VAC` mains. Bond earth ground (`PE`) solidly to the aluminum cold plate and verify `< 0.1 Ω` continuity before applying AC power.],
    [*High-voltage resonant tank:* At `300 W`, each `100 kHz` Series-Series capacitor bank swings to `~123 Vpk` (`~9 A rms`). Never probe `C1`/`C2` or Litz terminals while transmitting; wait `60 s` after power-off.],
    [*Foreign Object & Ferrite care:* `TDK PC95` MnZn ferrite tiles are brittle ceramic — bond stress-free with neutral-cure silicone only. Never test wireless power with coins, keys, or loose steel fasteners on the standing deck.],
  ),
)

= Overview & System Architecture

Muni Pad 600W delivers `600 W` (`300 W` per foot, `93.5%` calculated 48 V-to-battery efficiency) into Rook Full while standing naturally on a completely flat, humpless *`38.0 mm`* deck. Both fanless `31 mm` `Mean Well UHP-500-48` power supplies and the `140 × 95 mm` dual-channel `pad-tx` inverter sit completely underneath the structural 6061-T6 aluminum frame, leaving a smooth 360° rubber feather-edge ramp with zero raised console or trip hazard.

Inside each Rook Full shoe, a mirror-symmetric `68 × 74 mm` `foot-rx` PCB couples inductively across a `10.0 mm` total air/sole gap (`±10 mm` alignment tolerance) and regulates an isolated `50.2 V` / `6.8 A` CC-CV charge path up through the shin and knee AWG 20 wires straight to the battery pack's charge input via Nerv Pro `J9`.

#tools-strip((
  ("Hex & Torque", "2.0 · 2.5 · 3.0 mm", "Cold-plate M3/M4 screws & deck perimeter fasteners"),
  ("LCR Meter (100 kHz)", "L, Q, Rs @ 100 kHz", "Measure L1, L2 & coupling k before first power"),
  ("Thermal Compound & Pad", "Paste + 1.5 mm 3 W/m·K", "Paste under UHP-500-48 PSUs; pad under foot-rx"),
  ("Neutral-Cure Silicone", "RTV / Kapton Tape", "Stress-free PC95 ferrite & Litz coil bonding"),
  ("Multimeter & Clamp", "Ω · DC V · AC Earth", "PE earth bond (< 0.1 Ω), RX_GND isolation check"),
  ("Thermal Camera", "IR Imaging", "Mandatory 45 min 300 W single-coil & FOD soak"),
))

#hardware-gauge-1to1((
  ("M3×8 SHCS (PSU/PCB)", 3.0, 8.0, "shcs", 16),
  ("M4×10 FHCS (Deck)", 4.0, 10.0, "fhcs", 12),
  ("M4×8 SHCS (PE Lug)", 4.0, 8.0, "shcs", 2),
  ("M3×6 Standoff (TX)", 3.0, 6.0, "standoff", 4),
  ("M3×8 SHCS (Foot RX)", 3.0, 8.0, "shcs", 8),
  ("M3×12 (Frame Core)", 3.0, 12.0, "shcs", 8),
))

#parts-manifest((
  ("PAD-COLDPLT", "6061-T6 Aluminum Cold Plate (468 × 390 × 4.0 mm)", "6061-T6 Mill Finish", 1, "Check flatness ≤ 0.2 mm under both PSU footprints"),
  ("PSU-UHP500", "Mean Well UHP-500-48 Fanless Supply (232 × 81 × 31)", "48 VDC · 10.4 A · 500 W", 2, "1 per foot channel; 900 W combined @ 115 VAC"),
  ("PAD-TX-PCBA", "Dual-300 W 100 kHz Series-Series TX PCB (140 × 95)", "4-Layer · 166 nF 630 V C0G", 1, "Verify 15.2 A HW OCP & XT90/Phoenix terminals"),
  ("COIL-TX-10T", "10-Turn Planar Litz TX Coil (500 × 0.071 mm, OD 126)", "Litz + Ø134 × 3 mm PC95", 2, "260 mm c-c (x = 61.25, y = ±130) + 10 kΩ NTC"),
  ("PAD-DECK", "Humpless 38 mm Deck, 360° Ramp, 5 mm EPDM Rims", "2.5 mm G10/PC + 70A EPDM", 1, "Includes 3 × 40 × 40 mm flush AprilTags & LED bar"),
  ("FOOT-RX-KIT", "Foot RX PCB (68 × 74) + 10T RX Coil (400 × 0.071 mm)", "4-Layer + 3 mm PC95 + 1 mm Al", 2, "Mirror-symmetric L/R; fits 112 × 9 mm sole cavity"),
))

#pagebreak()

= Under-Deck Cold Plate, PSUs & Center `pad-tx` Assembly

All electronics bolt inside the structural `deck-frame` cavity (`z = 4.5..35.5 mm`) so Rook Full's `70 kg` standing mass transfers directly through the aluminum frame to the floor without ever loading a PSU housing or brittle ferrite tile.

#build-step(
  1,
  "Mount UHP-500-48 PSUs, Center pad-tx PCB & Rear AC Inlet",
  time: "25 min",
  difficulty: 2,
  parts: ("PAD-COLDPLT ×1", "PSU-UHP500 ×2", "PAD-TX-PCBA ×1", "IEC C14 + XT90 Inlet"),
  tools: ("2.5 mm hex", "Thermal paste"),
  torque: "0.8 / 1.5 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.6, 2.7, step: 0.9)

    // Top-down layout of the 468 x 390 mm cold plate & under-deck bays (x right = forward, y up = left)
    rect((-5.8, -2.2), (5.8, 2.2), fill: c-surface, stroke: 0.85pt + c-text)
    content((1.4, 2.48), text(font: mono-m, size: 5.5pt, fill: c-label)[UNDER-DECK PLAN · 6061-T6 COLD PLATE (468 × 390 × 4.0 mm)])

    // Rear PSU (under heels, x = -98..-17)
    rect((-5.1, -1.75), (-3.1, 1.75), fill: c-raised, stroke: 0.8pt + c-text)
    content((-4.1, 0.25), text(font: mono-sb, size: 5.5pt, fill: c-text)[UHP-500-48])
    content((-4.1, -0.2), text(font: mono, size: 4.8pt, fill: c-label)[REAR · HEELS])
    content((-4.1, -0.65), text(font: mono, size: 4.8pt, fill: c-info)[48 V · 10.4 A])

    // Front PSU (under toes, x = +140..+221)
    rect((3.1, -1.75), (5.1, 1.75), fill: c-raised, stroke: 0.8pt + c-text)
    content((4.1, 0.25), text(font: mono-sb, size: 5.5pt, fill: c-text)[UHP-500-48])
    content((4.1, -0.2), text(font: mono, size: 4.8pt, fill: c-label)[FRONT · TOES])
    content((4.1, -0.65), text(font: mono, size: 4.8pt, fill: c-info)[48 V · 10.4 A])

    // Center pad-tx PCB (140 x 95 mm, dead center between coils!)
    rect((-1.6, -1.1), (1.6, 1.1), fill: c-bg, stroke: 0.9pt + c-info)
    content((0, 0.55), text(font: mono-sb, size: 5.8pt, fill: c-info)[PAD-TX (140 × 95)])
    content((0, 0.05), text(font: mono, size: 4.8pt, fill: c-text)[CH A (L) · CH B (R)])
    content((0, -0.45), text(font: mono, size: 4.6pt, fill: c-label)[100 kHz SS · 166 nF C0G])

    // Dashed coil pockets above/below pad-tx (y = +/- 130 mm, 13.5 mm clear!)
    circle((0, 1.55), radius: 0.52, fill: none, stroke: (paint: c-label, thickness: 0.55pt, dash: "dashed"))
    circle((0, -1.55), radius: 0.52, fill: none, stroke: (paint: c-label, thickness: 0.55pt, dash: "dashed"))
    content((0, 1.55), text(font: mono, size: 4.5pt, fill: c-label)[TX-L])
    content((0, -1.55), text(font: mono, size: 4.5pt, fill: c-label)[TX-R])

    // ONE FLAME: Rear AC C14 + XT90 bench inlet & PE earth bond routing underneath rear ramp
    rect((-7.0, -0.55), (-6.15, 0.55), fill: c-raised, stroke: 0.85pt + c-sel)
    content((-6.58, 0.15), text(font: mono-m, size: 4.8pt, fill: c-sel)[C14])
    content((-6.58, -0.22), text(font: mono, size: 4.4pt, fill: c-text)[XT90])
    line((-6.15, 0.25), (-5.1, 0.25), stroke: 1.0pt + c-sel, mark: (end: ">", fill: c-sel, size: 0.14))
    content((-6.58, -0.9), text(font: mono-m, size: 4.6pt, fill: c-sel)[REAR CHANNEL])

    // DC bus lines from PSUs to pad-tx J1
    line((-3.1, 0.0), (-1.6, 0.0), stroke: 0.8pt + c-ok, mark: (end: ">", fill: c-ok, size: 0.14))
    line((3.1, 0.0), (1.6, 0.0), stroke: 0.8pt + c-ok, mark: (end: ">", fill: c-ok, size: 0.14))
    content((-2.35, 0.35), text(font: mono, size: 4.6pt, fill: c-ok)[48 V])
    content((2.35, 0.35), text(font: mono, size: 4.6pt, fill: c-ok)[48 V])

    // Flush LED bar at rear plateau edge
    rect((-5.5, 1.95), (-3.2, 2.12), fill: c-ok, stroke: none)
    content((-4.35, 2.48), text(font: mono, size: 4.8pt, fill: c-ok)[LED STATUS BAR])

    callout-tag((6.45, 0.9), "1", from: (5.1, 0.9), text-label: "Paste", side: "right")
    callout-tag((6.45, -0.9), "2", from: (5.8, -0.9), text-label: "PE Lug", side: "right")
  }),
  actions: (
    [*Apply thermal compound:* Degrease the `4.0 mm` 6061-T6 aluminum cold plate (`468 × 390 mm`) and spread a thin, uniform film (`~0.1 mm`) of non-conductive thermal compound under both `UHP-500-48` PSU bases. Bolt rear PSU (`x = -98..-17 mm`) and front PSU (`x = +140..+221 mm`) with `M3 × 8` screws (`0.8 N·m`, `9–10 mm` clear of both TX coil pockets).],
    [*Bond protective earth (`PE`):* Crimp a green/yellow `16 AWG` ring lug from the recessed rear IEC `C14` earth pin directly to a bare-metal star-washer `M4` boss on the cold plate (`1.5 N·m`). Route AC `L/N` in double-insulated sleeving along the perimeter edge away from DC signals.],
    [*Mount center `pad-tx` PCB (`140 × 95 mm`):* Install four `M3 × 6` standoffs dead center (`x = -6..+134, y = -47.5..+47.5`), giving symmetric `13.5 mm` clearance to left and right coil pockets. Wire the 48 V bus (and optional recessed `XT90` bench bypass port) into `J1` (`AMASS_XT90PW-M`), checking `+` / `−` polarity before latching.],
    [*Route flush rear LED status bar:* Feed the low-voltage status LED ribbon into the `x = -110, z = 38.0` inlay slot and plug into `pad-tx`. Confirm the power cord exits flat through the rear underside ramp channel with zero floor rock.],
  ),
  check: [Earth continuity from IEC `C14` PE pin to cold plate and structural `deck-frame` reads `< 0.1 Ω`; AC `L/N` to cold plate reads `OPEN (> 20 MΩ)`; DC `48 V` rails match `48.0 V ± 0.3 V` with zero load.],
)

#pagebreak()

= TX Coil Pockets, Humpless Deck & AprilTag Alignment

#build-step(
  2,
  "Wind & Seat 10-Turn Litz TX Coils, Ferrite Tiles, Deck & EPDM Rims",
  time: "30 min",
  difficulty: 3,
  parts: ("COIL-TX-10T ×2", "10 kΩ NTC ×2", "PAD-DECK + 360° Ramp", "EPDM Rims ×2", "AprilTags ×3"),
  tools: ("100 kHz LCR", "RTV", "2.5 mm hex"),
  torque: "1.2 N·m",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.5, 2.7, step: 0.9)

    // Left: Orthographic cutaway of TX coil stack inside deck-frame (z = 0..43 mm)
    // Floor rubber grip (z = 0..1.5)
    rect((-6.9, -2.0), (-0.8, -1.78), fill: c-raised, stroke: 0.5pt + c-line-hi)
    // Aluminum cold plate + deck-frame support walls
    rect((-6.9, -1.78), (-0.8, -1.35), fill: c-surface, stroke: 0.7pt + c-text)
    rect((-6.9, -1.35), (-5.8, 0.9), fill: c-surface, stroke: 0.75pt + c-text)
    rect((-1.9, -1.35), (-0.8, 0.9), fill: c-surface, stroke: 0.75pt + c-text)
    // Recessed coil pocket floor (z = 29.5)
    rect((-5.8, -0.3), (-1.9, -0.05), fill: c-surface, stroke: 0.65pt + c-text)
    // 3.0 mm PC95 ferrite tile (z = 29.5..32.5)
    rect((-5.6, -0.05), (-2.1, 0.35), fill: c-raised, stroke: 0.75pt + c-info)
    content((-3.85, 0.15), text(font: mono, size: 4.8pt, fill: c-info)[3.0 mm TDK PC95 FERRITE])
    // 2.5 mm 10-turn Litz spiral (z = 32.5..35.0)
    rect((-5.4, 0.35), (-2.3, 0.72), fill: c-bg, stroke: 0.8pt + c-sel)
    content((-3.85, 0.53), text(font: mono-m, size: 4.8pt, fill: c-sel)[10T LITZ · OD 126 / ID 54])
    // 2.5 mm G10/FR4/PC flat top deck (z = 35.5..38.0)
    rect((-6.9, 0.9), (-0.8, 1.25), fill: c-raised, stroke: 0.85pt + c-text)
    content((-3.85, 1.07), text(font: mono-m, size: 4.8pt, fill: c-text)[2.5 mm G10 / PC FLAT DECK (z = 38.0)])
    // 5.0 mm sloped EPDM foot-guiding rims (z = 38..43)
    line((-6.3, 1.25), (-5.9, 1.85), (-5.4, 1.85), (-5.1, 1.25), close: true, fill: c-surface, stroke: 0.75pt + c-ok)
    line((-2.6, 1.25), (-2.3, 1.85), (-1.8, 1.85), (-1.4, 1.25), close: true, fill: c-surface, stroke: 0.75pt + c-ok)
    content((-3.85, 2.2), text(font: mono, size: 4.8pt, fill: c-ok)[5 mm 70A EPDM RIM · 30° LEAD-IN])

    // Total 38.0 mm dim line
    dim-line((-6.9, -2.0), (-6.9, 1.25), "38.0", offset: (-0.45, 0))
    content((-3.85, -2.3), text(font: mono-m, size: s-xs, fill: c-label)[A · ZERO-LOAD TX COIL POCKET SECTION])

    // Right: Top plateau layout (260 mm c-c coils, 3 flush AprilTags, 360° ramp)
    rect((0.6, -1.8), (6.8, 1.85), fill: c-surface, stroke: 0.75pt + c-line-hi)
    rect((1.35, -1.25), (6.05, 1.3), fill: c-bg, stroke: 0.8pt + c-text)
    // Left & Right foot pockets (260 mm c-c)
    for px in (2.6, 4.8) {
      rect((px - 0.85, -0.85), (px + 0.85, 0.75), fill: c-surface, stroke: 0.9pt + c-ok, radius: 0.35)
      circle((px, -0.05), radius: 0.58, fill: none, stroke: 0.7pt + c-info)
    }
    dim-line((2.6, -0.05), (4.8, -0.05), "260 mm", offset: (0, -1.1))
    // 3 flush 40x40 AprilTags at front (+x = top of this sketch)
    for ax in (2.0, 3.7, 5.4) {
      rect((ax - 0.25, 0.9), (ax + 0.25, 1.2), fill: c-text, stroke: none)
    }
    content((3.7, 1.55), text(font: mono, size: 4.8pt, fill: c-text)[3 × 40×40 APRILTAGS (x = +246 mm)])
    content((3.7, -2.3), text(font: mono-m, size: s-xs, fill: c-text)[B · FLAT PLATEAU & 360° FEATHER RAMP])
  }),
  actions: (
    [*Bond ferrite tiles & NTC sensors:* Clean both recessed `deck-frame` pockets (`x = 61.25, y = ±130 mm`, `260 mm` c-c). Apply thin dots of neutral-cure RTV silicone and press each `Ø134 × 3.0 mm` `TDK PC95` plate flat without point loads. Bond one `10 kΩ B3950` NTC directly to each ferrite plate and plug into `pad-tx` `J4`/`J5`.],
    [*Wind & seat 10-turn Litz TX coils:* Wind `10` tight planar turns of `500 × 0.071 mm` Litz wire (`OD 126 / ID 54 mm`, `2.5 mm` thick), tack with Kapton tape, route the twisted tail straight to the `5.08 mm` `17.5 A` Phoenix terminal blocks (`J2` left / `J3` right), and verify `0.5 mm` clearance beneath the top deck.],
    [*Bolt down humpless deck & 360° ramp:* Seat the `2.5 mm` non-conductive G10/FR4/polycarbonate standing sheet flush (`z = 38.0 mm`) with `12 × M4 × 10` countersunk screws (`1.2 N·m`) and interlock the continuous 360° non-slip rubber ramp (`10.8°` front, `11.9°` sides/rear, `1.2 mm` feather edge).],
    [*Bond foot-guiding rims & flush AprilTags:* Adhere the two `5.0 mm`-tall `70A` EPDM/TPU foot rims centered over `y = ±130 mm` (`30°` inner chamfer captures `±12 mm` landing error and settles sole within `±3 mm`). Seat the three `40 × 40 mm` AprilTag fiducials flush on the horizontal front plateau (`x = +246 mm, y = -180, 0, +180 mm`) clear of toe scuffing.],
  ),
  check: [Top plateau reads `38.0 mm ± 0.5 mm` flat everywhere with zero fastener heads proud; coil inductance `L1` and `Q` at `100 kHz` match within `3%` left-to-right; both NTCs read ambient room temperature on `pad-tx` telemetry.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.1, -0.55), (2.1, -0.15), fill: c-raised, stroke: 0.7pt + c-ok)
    rect((-1.8, -0.15), (1.8, 0.2), fill: c-bg, stroke: 0.7pt + c-ok)
    rect((-2.3, 0.35), (2.3, 0.6), fill: c-surface, stroke: 0.7pt + c-text)
    content((0, -0.9), text(font: mono, size: s-xs, fill: c-label)[0.5 mm air gap · Deck load on Al frame])
  }),
  [Keep `0.5 mm` Kapton/air clearance above the Litz coil so all `70 kg` robot weight bears strictly on the aluminum `deck-frame`.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.1, -0.55), (2.1, -0.15), fill: c-raised, stroke: 0.7pt + c-fault)
    line((-0.4, -0.55), (0.1, -0.15), stroke: 1.0pt + c-fault)
    line((0.5, -0.55), (0.2, -0.15), stroke: 1.0pt + c-fault)
    rect((-2.3, -0.15), (2.3, 0.15), fill: c-surface, stroke: 0.7pt + c-fault)
    content((0, -0.9), text(font: mono, size: s-xs, fill: c-fault)[Deck pressing on Litz / cracked PC95])
  }),
  [Never let the top sheet compress the coil or ferrite tile — point loads fracture `PC95` ferrite and detune resonance.],
)

#pagebreak()

= Foot RX Sole Installation & 10 mm Air-Gap / FOD Bench Test

#build-step(
  3,
  "Install Foot RX Coil & PCB into Rook Full Sole Cavity (→ Nerv Pro J9)",
  time: "20 min",
  difficulty: 2,
  parts: ("FOOT-RX-KIT ×2", "1.5 mm 3 W/m·K Thermal Pad ×2", "XT30 Isolated Knee Harness ×2"),
  tools: ("2.0 mm hex", "Multimeter", "Neutral RTV"),
  torque: "0.6 N·m (M3)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.4, step: 0.9)

    // Side cross-section of Rook Full foot & sole cavity over pad top
    // Pad top reference line
    line((-6.6, -1.55), (0.8, -1.55), stroke: (paint: c-line-hi, thickness: 0.7pt, dash: "dashed"))
    content((-2.9, -1.85), text(font: mono, size: 4.8pt, fill: c-label)[PAD DECK SURFACE (z = 38.0) · 10.0 mm COIL-TO-COIL GAP])

    // TPU Sole skin + 112 x 9 mm coil cavity
    rect((-6.6, -1.05), (0.4, -0.15), fill: c-surface, stroke: 0.75pt + c-text)
    rect((-6.2, -0.82), (-0.1, -0.25), fill: c-bg, stroke: 0.7pt + c-sel)
    content((-3.15, -0.53), text(font: mono-m, size: 4.6pt, fill: c-sel)[112×9 CAVITY: 10T LITZ · 3 mm PC95 · 1 mm Al])

    // 7 mm 7075 aluminum foot plate
    rect((-6.4, -0.15), (0.2, 0.35), fill: c-raised, stroke: 0.85pt + c-text)
    content((-3.1, 0.1), text(font: mono, size: 5pt, fill: c-text)[7 mm 7075 AL FOOT PLATE (466 g HEATSINK)])

    // 1.5 mm thermal pad + 68 x 74 mm foot-rx PCB above foot plate
    rect((-5.8, 0.35), (-0.6, 0.58), fill: c-surface, stroke: 0.6pt + c-info)
    rect((-5.8, 0.58), (-0.6, 1.1), fill: c-bg, stroke: 0.85pt + c-info)
    content((-3.6, 0.84), text(font: mono-m, size: 5pt, fill: c-info)[FOOT-RX PCB (68 × 74 · B.Cu FLAT)])

    // Wire pass-through Ø9 mm at x = 111 & J2 XT30 exit rearward up ankle
    line((-0.35, -0.25), (-0.35, 0.84), stroke: 0.8pt + c-sel)
    callout-tag((-0.35, 1.8), "1", from: (-0.35, 0.9), text-label: "Ø9 mm Pass-Thru", side: "right")

    // Right side: isolated harness to Nerv Pro J9
    line((-0.6, 0.84), (2.4, 0.84), stroke: 1.0pt + c-ok, mark: (end: ">", fill: c-ok, size: 0.16))
    rect((2.4, 0.15), (6.7, 1.5), fill: c-surface, stroke: 0.85pt + c-ok)
    content((4.55, 1.1), text(font: mono-sb, size: 5.5pt, fill: c-ok)[J2 XT30 → NERV PRO J9])
    content((4.55, 0.65), text(font: mono, size: 4.8pt, fill: c-text)[ISOLATED RX_GND / CHG_NEG])
    content((4.55, 0.32), text(font: mono, size: 4.6pt, fill: c-label)[6.8 A CC · 50.2 V CV · AWG 20])

    // Detail loupe on Hardware Protection Trio (targeted cleanly at right side of PCB, clear of text!)
    detail-loupe((-1.05, 0.84), (4.55, -1.0), 1.05, title: "HW Protections", () => {
      content((0, 0.42), text(font: mono-m, size: 4.8pt, fill: c-info)[7.05 A OCP])
      content((0, 0.0), text(font: mono-m, size: 4.8pt, fill: c-ok)[50.87 V OVP])
      content((0, -0.42), text(font: mono-m, size: 4.8pt, fill: c-warn)[75 °C OTP])
    })
  }),
  actions: (
    [*Seat RX coil stack in the `112 × 9 mm` sole cavity:* Layer from top (foot-plate side) down: `1.0 mm` aluminum eddy shield → `3.0 mm` `TDK PC95` ferrite → `10`-turn `400 × 0.071 mm` Litz spiral (`OD 106 / ID 46 mm`). Feed the twisted Litz leads upward through the foot plate's `Ø9 mm` hole at `(111, 0)` and seal the `1.5 mm` sole cover flush.],
    [*Couple `foot-rx` (`68 × 74 mm`) to the 7075 foot plate:* Place the `1.5 mm` `3 W/m·K` silicone thermal pad flat against `B.Cu` (zero bottom components) in the forefoot bay (`x = 65..133, y = -37..+37`, `3 mm` clear of `front-block`). Mirror-symmetric geometry fits both left and right feet identically; torque `4 × M3 × 8` to `0.6 N·m`.],
    [*Terminate isolated DC output (`J2`, XT30):* Land the coil leads onto `J1`, then route the dedicated two-wire `J2` (`CHG_POS` / `CHG_NEG`) harness rearward over `front-block`, up the front ankle loop and parallel `AWG 20` knee wires straight to `nerv pro` `J9` / pack charge input. *Never* bond `RX_GND` / `CHG_NEG` to the aluminum foot plate or motor `GND`.],
  ),
  check: [Multimeter verifies `OPEN (> 10 MΩ)` between `CHG_NEG` / `RX_GND` and the 7075 foot plate; inner shoe upper clears tallest `12.6 mm` cap by `≥ 2.9 mm`; total coil-to-coil vertical gap measures `10.0–10.5 mm` under standing load.],
)

#build-step(
  4,
  "Run Bench 10 mm Air-Gap Transfer, Foot-Lift OCP & FOD Calibration",
  time: "15 min",
  difficulty: 3,
  parts: ("Assembled Pad + 1 Foot-RX Fixture", "48 V Lab PSU (Bench Test)", "50 V Electronic Load"),
  tools: ("Thermal Camera", "Oscilloscope", "Test Coin / Key"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -1.6, 1.75, step: 0.9)

    let checks = (
      (-5.3, "1 · 10 mm GAP", "k ≈ 0.657 @ 104 kHz", "300 W · Eff ≥ 93%", c-ok),
      (-1.8, "2 · ±10 mm SHIFT", "k ≈ 0.628 Offset", "VC1 ≤ 123 Vpk", c-info),
      (1.8, "3 · FOOT-LIFT", "k → 0.08 Step", "HW OCP @ 15.2 A pk", c-sel),
      (5.3, "4 · FOD COIN", "INA240 ΔP + NTC", "Cut < 2 s · < 65 °C", c-ok),
    )
    for (idx, ch) in checks.enumerate() {
      let (cx, t, l1, l2, col) = ch
      rect((cx - 1.55, -0.95), (cx + 1.55, 0.95), fill: c-surface, stroke: 0.8pt + col)
      content((cx, 0.55), text(font: mono-sb, size: 5.5pt, fill: col)[#t])
      line((cx - 1.35, 0.25), (cx + 1.35, 0.25), stroke: 0.4pt + c-line-hi)
      content((cx, -0.1), text(font: mono, size: 4.8pt, fill: c-text)[#l1])
      content((cx, -0.55), text(font: mono-m, size: 4.8pt, fill: col)[#l2])
      if idx < 3 {
        line((cx + 1.55, 0), (cx + 1.95, 0), stroke: 0.8pt + c-label, mark: (end: ">", fill: c-label, size: 0.14))
      }
    }
    content((0, -1.35), text(font: mono, size: 5pt, fill: c-label)[SINGLE-CHANNEL BENCH BRING-UP FIRST VIA RECESSED XT90 PORT BEFORE DUAL-FOOT 600 W SOAK])
  }),
  actions: (
    [*Single-channel 10 mm gap bring-up:* Power one channel via the `XT90` bench port from a current-limited `48 V` supply with `foot-rx` spaced `10.0 mm` above the deck into a `46 V` electronic load (`6.5 A` = `300 W`). Confirm resonant capacitor peak `V_C1 ≤ 123 Vpk` and steady-state `foot-rx` diode temp `< 65 °C` over a `45 min` IR soak.],
    [*Verify `±10 mm` lateral misalignment:* Slide the foot fixture `10 mm` in X and Y; confirm link stays ZVS-locked (`I1 ≤ 9.5 A rms`) and `foot-rx` output clamps cleanly at `≤ 6.8 A` CC / `≤ 50.2 V` CV.],
    [*Prove hardware foot-lift OCP (`TIM1_BKIN`):* Rapidly lift the loaded `foot-rx` off the deck (`k → 0.08`). Confirm `TLV1805` trips hardware OCP at `15.2 A pk` in `< 200 ns` and latches PWM off cleanly with zero FET overshoot.],
    [*Calibrate Foreign Object Detection (FOD):* Place a steel washer, coin, and foil strip sequentially on the deck during low-power ping and active transfer. Verify `INA240A2D` input-power loss delta (and `65 °C` coil NTC cutoff) halts transmission within `2 s` and turns the rear LED bar amber/fault.],
  ),
  check: [Both channels deliver `300 W` continuously (`600 W` total), foot aluminum frame stabilizes `≤ 50 °C` at `25 °C` ambient, off-pad `LM5050-1` ideal diode blocks battery backfeed (`< 1 mA`), and FOD reliably trips on metallic debris.],
)
