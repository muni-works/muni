// Hart — 48 V Modular Li-Ion Battery Pack Assembly Manual (Mini, Pro, Max)
// Grounded in battery/{README,DESIGN,BUILD,BMS,SERVICE,BOM.csv,fab/README.md}
// and web/shop/data/products/hart-{mini,pro,max}.yaml

#import "lib/ikea.typ": *

#let hart-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.5, 7.5, -4.2, 4.2, step: 1.0)

  // Bottom: UL94 V-0 PC/ABS flame-retardant case base with guide rails & recessed female output window
  iso-block((-3.0, -1.8, -2.5), (6.0, 3.6, 0.75), top-fill: c-surface, right-fill: c-bg, left-fill: c-bg, stroke-col: c-line-hi, stroke-w: 0.7pt)
  // Recessed female output socket bay at +x front end
  iso-block((2.55, -0.65, -2.2), (0.5, 1.3, 0.45), top-fill: c-bg, stroke-col: c-info, stroke-w: 0.8pt)

  // Middle: 12S1P 21700 cell carrier matrix (4 x 3 Molicel P50B cells) + welded Cu/Ni busbars
  iso-block((-2.6, -1.45, -1.0), (5.2, 2.9, 0.25), top-fill: c-raised, stroke-col: c-label, stroke-w: 0.6pt)
  for ix in range(4) {
    for iy in range(3) {
      let cx = -1.9 + ix * 1.25
      let cy = -0.9 + iy * 0.9
      iso-drum((cx, cy, -0.75), 0.36, 1.15, body-fill: c-surface, top-fill: c-raised, stroke-col: c-text, stroke-w: 0.65pt)
    }
  }
  // Welded series busbars connecting pairs along top
  for ix in (0, 2) {
    let x0 = -1.9 + ix * 1.25
    iso-block((x0 - 0.18, -1.05, 0.42), (1.6, 0.35, 0.08), top-fill: c-info, stroke-col: c-text, stroke-w: 0.5pt)
    iso-block((x0 - 0.18, 0.75, 0.42), (1.6, 0.35, 0.08), top-fill: c-info, stroke-col: c-text, stroke-w: 0.5pt)
  }

  // ONE FLAME ON COVER: BMS board + bolted MIDI fuse floating above cell stack with balance tap arrow!
  iso-block((-2.1, -1.1, 1.25), (4.2, 2.2, 0.22), top-fill: c-bg, right-fill: c-surface, left-fill: c-surface, stroke-col: c-sel, stroke-w: 1.05pt)
  // Balance tap header & arrow pointing clearly from open right space
  let bh = iso(2.1, -0.35, 1.36)
  line((bh.at(0) + 1.55, bh.at(1) - 0.15), (bh.at(0) + 0.15, bh.at(1) - 0.02), stroke: 1.35pt + c-sel, mark: (end: ">", fill: c-sel, size: 0.18))
  content((bh.at(0) + 1.7, bh.at(1) - 0.15), anchor: "west", text(font: mono-m, size: 5.8pt, fill: c-sel, tracking: 0.08em)[VERIFY B−→B12 STAIRCASE FIRST])

  // Top: Gasketed lid hovering cleanly above BMS & label
  iso-block((-3.0, -1.8, 2.55), (6.0, 3.6, 0.32), top-fill: c-surface, right-fill: c-raised, left-fill: c-bg, stroke-col: c-text, stroke-w: 0.8pt)
  // Gore pressure vent disc on lid
  iso-drum((-2.1, 0.9, 2.87), 0.32, 0.06, body-fill: c-raised, top-fill: c-text, stroke-col: c-text, stroke-w: 0.5pt)

  // Explode alignment lines at front/back corners
  explode-line((-2.7, -1.5, -1.75), (-2.7, -1.5, 2.55), col: c-line-hi)
  explode-line((2.7, 1.5, -1.75), (2.7, 1.5, 2.55), col: c-line-hi)

  // Subtle labels
  content((-4.1, 2.35), anchor: "east", text(font: mono, size: 5.5pt, fill: c-label)[UL94 V-0 CASE · GASKET · GORE VENT])
  content((-4.1, -0.35), anchor: "east", text(font: mono, size: 5.5pt, fill: c-label)[12S MOLICEL P50B 21700 · CU/NI CLAD])
  content((3.95, -1.85), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[RECESSED FEMALE AS150U-F / XT90-S])
})

#show: assembly-manual.with(
  sku: "MUNI-HART",
  title: "Hart",
  subtitle: "Modular 21700 Li-Ion Battery Pack — Mini, Pro & Max Assembly, BMS Verification & Commissioning",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "IN DESIGN · NO PACK BUILT — UN38.3, BMS LAYOUT & FIRE PERMIT PENDING"),
  readouts: (
    ("Cell", "Molicel INR-21700-P50B"),
    ("Pro / Max", "12S · 43.2 V / 50.4 V"),
    ("Nameplate", "36 / 216 / 432 Wh"),
    ("Assembly SOC", "30% (~3.60 V/cell)"),
    ("Build Time", "90 min"),
  ),
  cover-art: hart-cover-art,
  safety-gate: (
    [*HIGH-ENERGY LITHIUM-ION HAZARD:* A shorted 12S `P50B` pack can source `610–1,200 A` instantaneously (`> 50 kW` arc flash). Wear ANSI Z87+ safety glasses, remove all rings/watches, use insulated (`1000 V` VDE) tools only, and keep a metal sand/vermiculite quarantine bin within arm's reach.],
    [*Assemble strictly at ~30% SOC (`3.60–3.65 V/cell`):* Match every cell within `±10 mV OCV` and `±0.3 mΩ ACIR` before loading holders. Never spot-weld cells at full charge or near flammable solvents.],
    [*No unverified claims:* Nameplate energy (`Wh`) is cell rating × count only. Hart is in design — do *not* claim UN38.3, UL 2271, IP54, runtime, or air/mail shipping until certified. US ground transport rules apply once tested.],
  ),
)

= Safety Gate & Pack Variant Matrix

#safety-callout("danger", "High-Energy 48 V Li-Ion Bench Protocol — Read Before Unpacking Cells", [Every 12S Hart pack stores `216–432 Wh` of low-impedance (`12.8 mΩ` DC / `6.5 mΩ` AC) `Molicel P50B` cells capable of instant thermal runaway if shorted. Clear the bench of all stray screws, wire clippings, and steel rulers. Work on a non-conductive ESD/silicone mat with insulated tools only, assemble strictly at `30% SOC`, and *never* leave bare series busbars exposed without fishpaper insulation. If any cell hisses, swells, smells sweet/sharp, or heats above `60 °C`, evacuate the room and call the fire service.])

All three Hart packs share a single cell supply chain (`Molicel INR-21700-P50B`, `5.0 Ah`, `60 A` cell rating) and differ only in series/parallel count and connector keying. Muni standardizes HV packs on *12S (`50.4 V` max, `49.8 V` robot mode)* so 60 V-class actuators and Nerv maintain regen voltage headroom (a `13S` pack hits `54.6 V` at rest, leaving insufficient braking margin).

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #caps(fill: c-text)[Hart Pack Family Matrix — Mini, Pro & Max (Nameplate & Design Targets)]
    #v(0.55em)
    #table(
      columns: (0.8fr, 0.75fr, 0.95fr, 1.05fr, 1.05fr, 1.25fr),
      [*Pack*], [*Config*], [*Nameplate*], [*Envelope (mm)*], [*Fuse & Output*], [*BMS & Ground Class*],
      [Hart Mini], [2S1P (2 cells)], [36 Wh · 7.2 V (8.4 V max)], [84 × 88 × 37 · ~0.24 kg], [20 A blade · `XT30` keyed LV + I²C], [2S protection + gauge · US small-battery],
      [Hart Pro], [12S1P (12 cells)], [216 Wh · 43.2 V (50.4 V max)], [178 × 88 × 73 · ~1.24 kg], [`BF1` 100 A M5 · `AS150U-F` / `XT60E-F`], [`hart-bms-hv` / Daly 12S · ≤ 300 Wh highway],
      [Hart Max], [12S2P (24 cells)], [432 Wh · 43.2 V (50.4 V max)], [139 × 81 × 168 · ~2.23 kg], [`BF1` 125 A / `MEGA 70 V` · `AS150U-F` / `XT90-S`], [`hart-bms-hv` / Daly 12S · Class 9 full DG],
    )
  ],
)

#tools-strip((
  ("Spot Welder", "Cu/Ni Clad Rated", "kWeld/DC class for 0.3 Cu + 0.1 Ni; coupon pull-test"),
  ("ACIR Meter & DMM", "1 kHz YR1035 · 10 MΩ", "Cell matching (±0.3 mΩ, ±10 mV) & balance staircase"),
  ("Insulation Tester", "500 V DC Megger", "Pack-to-case insulation check before sealing lid"),
  ("Insulated Tools", "VDE 1000 V · 2.5/8 mm", "Torque M5 fuse lugs (4.5 N·m) & M3 case bolts"),
  ("Safety & Quarantine", "ANSI Z87+ · Vermiculite", "Safety glasses, no jewelry, metal quarantine bin"),
  ("Consumables", "Fishpaper · RTV", "Positive-cap rings, Kapton, 1.6 mm silicone gasket cord"),
))

#pagebreak()

#heading(level: 2, numbering: none)[Hardware Identification & Bill of Materials]

#hardware-gauge-1to1((
  ("M5×10 SHCS (MIDI)", 5.0, 10.0, "shcs", 2),
  ("M3×8 SHCS (Lid)", 3.0, 8.0, "shcs", 6),
  ("M3 Heat-Set Insert", 3.0, 5.7, "insert", 6),
  ("M3×6 SHCS (BMS)", 3.0, 6.0, "shcs", 4),
  ("M2.5×6 (Socket)", 2.5, 6.0, "shcs", 2),
  ("M4×8 SHCS (Lug)", 4.0, 8.0, "shcs", 2),
))

#parts-manifest((
  ("CELL-P50B", "Molicel INR-21700-P50B (5.0 Ah, 30% SOC Matched)", "21700 Li-Ion (2 / 12 / 24)", 12, "Match ≤ 10 mV OCV & ≤ 0.3 mΩ ACIR (< 8 mΩ max)"),
  ("HLDR-21700", "Cell Carrier Halves (Ø21.4 Pockets, 22.0 mm Pitch)", "UL94 V-0 PA12 / PC-ABS", 2, "Fit fishpaper insulator ring on EVERY + button"),
  ("STRIP-CUNI", "Laser-Cut Series Interconnect Busbars (strips.dxf)", "0.3 Cu + 0.1 Ni (Mini: 0.15 Ni)", 1, "Weld face A then face B; pull-test 1 coupon/shift"),
  ("BMS-12S-HV", "Smart BMS (hart-bms-hv / Daly 12S Bench Bridge)", "BQ76952 + CAN + 2–4 NTCs", 1, "Verify balance plug staircase BEFORE mating!"),
  ("FUSE-MIDI", "Bolt-Down MIDI Fuse (BF1 100 A Pro / 125 A Max)", "58 V / 70 V DC · M5 Lugs", 1, "Bolt to tinned copper lugs (4.5 N·m), never plastic"),
  ("CASE-V0-OUT", "UL94 V-0 Enclosure + Gasket + Recessed Female Socket", "AS150U-F / XT60E-F / XT90-S", 1, "Female socket on pack side; Ø10 Gore vent + relief"),
))

#pagebreak()

= Cell Carrier Loading, Busbar Welding & Balance Staircase Check

#build-step(
  1,
  "Match 21700 Cells, Load Carrier with Fishpaper & Spot-Weld Busbars",
  time: "30 min",
  difficulty: 3,
  parts: ("CELL-P50B ×2/12/24", "HLDR-21700 ×2", "Fishpaper Rings", "STRIP-CUNI", "26 AWG Sense + 0.5 A Links"),
  tools: ("YR1035 ACIR", "DC Spot Welder", "Pull Gauge"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.4, step: 0.9)

    // Left: Serpentine 12S1P cell polarity & Cu/Ni welded busbar map (Face A solid, Face B dashed)
    rect((-6.9, -1.7), (-0.5, 1.85), fill: c-surface, stroke: 0.8pt + c-text)
    content((-3.7, 2.1), text(font: mono-m, size: 5pt, fill: c-label)[12S1P SERPENTINE WELD MAP (22.0 mm PITCH)])

    let cols = 4
    let rows = 3
    for r in range(rows) {
      for c in range(cols) {
        let cx = -5.85 + c * 1.45
        let cy = 1.05 - r * 1.05
        let is-pos = calc.rem(r + c, 2) == 0
        circle((cx, cy), radius: 0.36, fill: c-bg, stroke: 0.75pt + (if is-pos { c-warn } else { c-info }))
        content((cx, cy), text(font: mono-sb, size: 5.5pt, fill: (if is-pos { c-warn } else { c-info }))[#(if is-pos { "+" } else { "−" })])
      }
    }
    // Face A solid busbar links (top face)
    for (x1, y1, x2, y2) in ((-5.85, 1.05, -4.4, 1.05), (-2.95, 1.05, -1.5, 1.05), (-4.4, 0.0, -2.95, 0.0), (-5.85, -1.05, -4.4, -1.05), (-2.95, -1.05, -1.5, -1.05)) {
      line((x1, y1), (x2, y2), stroke: 2.2pt + c-text)
    }
    // Face B dashed links (bottom face)
    for (x1, y1, x2, y2) in ((-4.4, 1.05, -2.95, 1.05), (-1.5, 1.05, -1.5, 0.0), (-5.85, 0.0, -5.85, -1.05), (-4.4, -1.05, -2.95, -1.05)) {
      line((x1, y1), (x2, y2), stroke: (paint: c-label, thickness: 1.3pt, dash: (2.5pt, 2pt)))
    }
    content((-3.7, -2.0), text(font: mono, size: 4.6pt, fill: c-label)[SOLID = FACE A WELD · DASHED = FACE B WELD · B− AT BOTTOM-LEFT])

    // Right: Detail loupe on positive cap fishpaper insulator ring + Cu/Ni weld spot (ONE FLAME)
    detail-loupe((-5.85, 1.05), (3.4, 0.15), 1.65, title: "+ Cap Fishpaper Ring", () => {
      // Cell can outer rim (NEGATIVE!)
      circle((0, 0), radius: 0.82, fill: c-bg, stroke: 0.9pt + c-info)
      // Fishpaper ring covering shoulder & can crimp!
      circle((0, 0), radius: 0.72, fill: c-raised, stroke: 0.7pt + c-ok)
      // Positive center button (ONE FLAME on page)
      circle((0, 0), radius: 0.34, fill: c-surface, stroke: 0.85pt + c-sel)
      // 4 weld nuggets on button
      for (wx, wy) in ((-0.12, 0.12), (0.12, 0.12), (-0.12, -0.12), (0.12, -0.12)) {
        circle((wx, wy), radius: 0.05, fill: c-text, stroke: none)
      }
      content((0, 1.08), text(font: mono-m, size: 4.3pt, fill: c-ok)[FISHPAPER OVER RIM])
      content((0, -1.08), text(font: mono, size: 4.2pt, fill: c-sel)[WELD CENTER BUTTON])
    })
  }),
  actions: (
    [*Screen & match cells at `30% SOC`:* Measure OCV and `1 kHz` ACIR on every `Molicel P50B` cell. Reject any cell outside lot mean `±3σ` or `ACIR > 8 mΩ`. Group cells for each pack within `±10 mV OCV` and `±0.3 mΩ` (`2P` parallel pairs matched tightest on Hart Max).],
    [*Apply fishpaper rings & load carrier:* Adhere an adhesive barley-paper/fishpaper insulator ring onto *every* positive cell shoulder before dropping cells into the `Ø21.4 mm` pockets (`22.0 mm` pitch) following the `wiring.csv` polarity map. Double-check every `+`/`−` orientation against the jig before welding.],
    [*Spot-weld busbars (Face A, then Face B):* Verify weld energy on a scrap coupon first (`0.3 mm Cu + 0.1 mm Ni` clad for Pro/Max; `0.15 × 8 mm` pure Ni for Mini) — the torn strip must pull nuggets cleanly without piercing the cell can. Place `4` welds per cell terminal, keeping electrodes strictly centered away from the negative can crimp.],
    [*Solder `26 AWG` balance sense leads & NTCs:* Terminate one `26 AWG` silicone wire with a `0.5 A` fusible link onto each series node tab (`B−, B1 … B12`) per `wiring.csv`, and bond `2` (Pro) or `4` (Max) `10 kΩ` NTC thermistors to inner cell bodies with Kapton tape and neutral silicone.],
  ),
  check: [Zero shorted cell groups; fishpaper ring visible around every positive terminal; every busbar weld passes light tug check; pack stack fits flush inside `HLDR-21700` halves with zero clash.],
)

#build-step(
  2,
  "Verify Sequential Balance Tap Staircase (B− → B12/B13) Before BMS Mate",
  time: "15 min",
  difficulty: 3,
  parts: ("Wired Balance Harness", "BMS-12S-HV ×1", "FUSE-MIDI ×1", "Tinned Copper Bus Lugs"),
  tools: ("Digital Multimeter", "VDE 8 mm Nut Driver"),
  torque: "4.5 N·m (M5 Fuse)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -1.75, 2.0, step: 0.9)

    // Balance plug staircase check diagram (B- -> B1 -> B2 ... -> B12/B13)
    rect((-6.9, -1.35), (0.8, 1.65), fill: c-surface, stroke: 0.8pt + c-text)
    content((-3.05, 1.88), text(font: mono-m, size: 5pt, fill: c-ok)[UNPLUGGED BALANCE CONNECTOR · MONOTONIC +3.6 V STAIRCASE])

    // Draw staircase bar graph from B- (0V) to B12 (43.2V) cleanly beneath the header label
    for k in range(13) {
      let bx = -6.4 + k * 0.54
      let bh = 0.1 + k * 0.135
      rect((bx, -0.95), (bx + 0.36, -0.95 + bh), fill: (if k == 0 { c-label } else { c-ok }), stroke: none)
    }
    content((-6.2, -1.18), text(font: mono, size: 4.5pt, fill: c-label)[B−])
    content((-4.0, -1.18), text(font: mono, size: 4.5pt, fill: c-ok)[B1 ··· B6])
    content((-0.1, -1.18), text(font: mono, size: 4.5pt, fill: c-ok)[B12 (B13)])
    content((-3.05, 1.28), text(font: mono-m, size: 4.8pt, fill: c-text)[BLACK PROBE ON B− · STEP RED PIN-BY-PIN: +3.60 V ± 0.05 V])

    // Right: Unplugged BMS waiting for verified plug + MIDI fuse M5 lug stack
    rect((2.3, -1.35), (6.9, 1.65), fill: c-bg, stroke: 0.85pt + c-info)
    content((4.6, 1.2), text(font: mono-sb, size: 5.5pt, fill: c-info)[BMS HEADER (UNMATED)])
    content((4.6, 0.62), text(font: mono, size: 4.7pt, fill: c-text)[01 · Bolt B− Power Lead First])
    content((4.6, 0.1), text(font: mono, size: 4.7pt, fill: c-text)[02 · Confirm Staircase OK])
    content((4.6, -0.42), text(font: mono, size: 4.7pt, fill: c-ok)[03 · Plug Balance Header Last])
    content((4.6, -0.94), text(font: mono, size: 4.5pt, fill: c-label)[04 · Bolt MIDI F1 (4.5 N·m M5)])

    line((0.8, 0.05), (2.3, 0.05), stroke: 1.1pt + c-ok, mark: (end: ">", fill: c-ok, size: 0.16))
    content((1.55, 0.42), text(font: mono-m, size: 4.6pt, fill: c-ok)[ONLY IF OK])
  }),
  actions: (
    [*Keep the balance plug UNMATED from the BMS.* Clip the multimeter black probe solidly to `B−` (Pin 1 of the balance plug) and probe every consecutive pin from `B1` up to `B12` (or `B13` on 13S bench builds).],
    [*Verify monotonic `+3.60 V` staircase:* At `30% SOC`, readings MUST climb smoothly: `0.0 V → 3.6 V → 7.2 V → 10.8 V … → 43.2 V` (`±0.05 V` per step), and every adjacent pin pair (`B_n` to `B_{n-1}`) MUST read `+3.60 V ± 0.02 V` with *zero* negative or double-voltage jumps.],
    [*Mount `MIDI` fuse (`BF1` 100 A Pro / 125 A Max) & connect BMS `B−`:* Bolt the `M5` MIDI fuse directly between the pack `P+` tinned copper busbar and the BMS/output copper lug (`4.5 ± 1 N·m` — never bolt into the printed plastic case). Land the thick `B−` power cable onto the BMS first, then seat the verified balance plug straight into the BMS header and connect all NTC plugs.],
  ),
  check: [BMS wakes cleanly via button/CAN without sparks or heat; every BMS cell voltage telemetry reading matches DMM within `±10 mV`; all NTC temperatures agree within `±2 °C`.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    for k in range(6) {
      rect((-1.8 + k * 0.62, -0.55), (-1.35 + k * 0.62, -0.4 + k * 0.18), fill: c-ok, stroke: none)
    }
    content((0.0, -0.88), text(font: mono, size: s-xs, fill: c-label)[Monotonic +3.6 V step at every pin → Plug in])
  }),
  [Meter every single balance pin from `B−` to `B12/B13` in order *before* plugging into the BMS; confirm uniform `+3.6 V` increments.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    for (k, h) in ((0, 0.15), (1, 0.35), (2, 0.85), (3, 0.50), (4, 0.95), (5, 1.15)) {
      rect((-1.8 + k * 0.62, -0.55), (-1.35 + k * 0.62, -0.55 + h), fill: (if k == 2 or k == 3 { c-fault } else { c-label }), stroke: none)
    }
    content((0.0, -0.88), text(font: mono, size: s-xs, fill: c-fault)[Swapped B2/B3 pin blows BQ76952 AFE])
  }),
  [Never plug an unverified balance harness into the BMS — a single swapped pair applies reverse or `2×` cell voltage and destroys the AFE.],
)

#pagebreak()

= Flame-Retardant Case, Recessed Female Output & Pre-Ship Checks

#build-step(
  3,
  "Close UL94 V-0 Case, Recessed Female Output Socket & Pre-Ship QC",
  time: "25 min",
  difficulty: 2,
  parts: ("CASE-V0 Base & Lid", "1.6 mm Silicone Cord", "Ø10 Gore Vent", "AS150U-F / XT60E-F / XT90-S", "M3×8 ×6"),
  tools: ("500 V Megger", "YR1035 ACIR", "2.5 mm hex", "EOL Load"),
  torque: "0.6 N·m (M3)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.0, 2.2, step: 0.9)

    // Left: Case enclosure cross-section showing UL94 V-0 shell, 1.6 mm silicone gasket, Gore vent, 1.0 mm relief wall, recessed female output
    rect((-6.8, -1.45), (-0.4, 1.35), fill: c-surface, stroke: 0.9pt + c-text)
    // Inner cell + BMS block
    rect((-6.3, -1.05), (-1.8, 0.85), fill: c-raised, stroke: 0.65pt + c-label)
    content((-4.05, 0.05), text(font: mono-m, size: 5.2pt, fill: c-text)[12S STACK + BMS + MIDI F1])
    content((-4.05, -0.45), text(font: mono, size: 4.6pt, fill: c-label)[SILICONE PADS · ZERO RATTLE])
    // 1.6 mm silicone gasket groove line near top
    line((-6.8, 0.95), (-0.4, 0.95), stroke: (paint: c-info, thickness: 1.0pt, dash: (2.5pt, 1.5pt)))
    // Ø10 Gore pressure vent on lid
    rect((-6.0, 1.35), (-5.0, 1.5), fill: c-ok, stroke: none)
    callout-tag((-5.5, 1.95), "1", from: (-5.5, 1.5), text-label: "Ø10 Gore Vent", side: "right")
    // 1.0 mm thinned gas-relief panel on +y side (left wall)
    rect((-6.92, -0.6), (-6.78, 0.5), fill: c-warn, stroke: none)
    content((-5.0, -1.75), text(font: mono, size: 4.6pt, fill: c-warn)[1.0 mm THINNED GAS-RELIEF WALL])

    // Recessed FEMALE output socket on right (+x) end — ONE FLAME
    rect((-1.35, -0.55), (-0.4, 0.55), fill: c-bg, stroke: 1.0pt + c-sel)
    // Shrouded female sockets recessed inside
    circle((-0.85, 0.2), radius: 0.14, fill: c-surface, stroke: 0.7pt + c-sel)
    circle((-0.85, -0.2), radius: 0.14, fill: c-surface, stroke: 0.7pt + c-sel)
    callout-tag((1.05, 0.85), "2", from: (-0.4, 0.25), text-label: "Recessed Female Socket", side: "right")

    // Right: Pre-shipment EOL QC checklist box
    rect((1.65, -1.45), (6.95, 0.35), fill: c-bg, stroke: 0.8pt + c-ok)
    content((4.3, 0.05), text(font: mono-sb, size: 5.2pt, fill: c-ok)[PRE-SHIPMENT QC GATE])
    content((4.3, -0.35), text(font: mono, size: 4.6pt, fill: c-text)[01 · 500 V DC Pack→Case > 10 MΩ])
    content((4.3, -0.72), text(font: mono, size: 4.6pt, fill: c-text)[02 · 1 kHz ACIR ≥ 60 mΩ (HV)])
    content((4.3, -1.08), text(font: mono, size: 4.6pt, fill: c-label)[03 · Ship Mode · 30% SOC · Ground])
  }),
  actions: (
    [*Terminate recessed female output socket:* Fit the shrouded *female* receptacle (`AS150U-F` 2+4 with shortened first-break pin `S3` on Pro/Max, `XT60E-F` / `XT90-S` anti-spark female panel socket on bench harnesses, or keyed `XT30` LV on Mini) flush into the `+x` bulkhead so no energized metal contact can be touched by fingers or tools.],
    [*Pre-close insulation test (`500 V DC`):* Before closing the lid, measure insulation resistance at `500 V DC` between pack terminals (`P+`/`P−`) and any conductive case boss or frame rail (`> 10 MΩ`). Confirm `D25` freewheel diode conducts from `P−` to `P+` with output FETs off.],
    [*Seal UL94 V-0 case & vent:* Seat the `1.6 mm` silicone gasket cord into the tongue-and-groove lip, install the `Ø10 mm` adhesive Gore pressure vent on the lid, verify the `1.0 mm` side gas-relief panel is unobstructed, and torque the `6 × M3 × 8` lid screws into heat-set inserts (`0.6 N·m`).],
    [*EOL commissioning & storage rule:* Verify `1 kHz` pack resistance at the plug is `≥ 60 mΩ` (HV Nerv requirement), verify `S3` breaks `≥ 5 ms` before power pins, test CAN `0x300`/`0x360` frames and 5-LED gauge, then place the pack in *ship mode* at `30% SOC`. Label lot/serial, ground-only marks, and storage warning (*never store empty — store at ~50–60% SOC and recharge every 6 months*).],
  ),
  check: [Insulation `> 10 MΩ @ 500 V DC`; HV ACIR `≥ 60 mΩ`; BMS vs DMM within `±10 mV`; output terminals read `0 V` in ship mode; recessed female socket sits flush with zero exposed live pins.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.1, -0.55), (0.9, 0.55), fill: c-surface, stroke: 0.75pt + c-text)
    rect((0.0, -0.4), (0.9, 0.4), fill: c-bg, stroke: 0.85pt + c-ok)
    circle((0.45, 0.16), radius: 0.11, fill: c-raised, stroke: 0.7pt + c-ok)
    circle((0.45, -0.16), radius: 0.11, fill: c-raised, stroke: 0.7pt + c-ok)
    content((0.0, -0.88), text(font: mono, size: s-xs, fill: c-label)[Recessed FEMALE socket (AS150U-F / XT90-S)])
  }),
  [Always terminate the battery pack with a *recessed female* anti-spark socket (`AS150U-F` / `XT60E-F` / `XT90-S`) — finger-safe and short-proof.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.1, -0.55), (0.4, 0.55), fill: c-surface, stroke: 0.75pt + c-text)
    rect((0.4, 0.1), (1.35, 0.28), fill: c-fault, stroke: none)
    rect((0.4, -0.28), (1.35, -0.1), fill: c-fault, stroke: none)
    content((0.0, -0.88), text(font: mono, size: s-xs, fill: c-fault)[Bare male pins on live 48 V pack = ARC HAZARD])
  }),
  [Never put bare *male* pins on a battery output — a dropped wrench or chassis contact triggers an instantaneous `> 600 A` dead short.],
)
