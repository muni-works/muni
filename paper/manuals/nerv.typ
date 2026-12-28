// Nerv & Nerv Pro — Power Distribution, Electronic Breaker & FDCAN Spine Manual
// Grounded in electronics/{nerv,nerv-pro,nerv-fw,brake,stop-cable,BEFORE_FIRST_SESSION,SERVICE_CHECKS,BUS_VOLTAGE}.md
// and web/shop/data/products/nerv.yaml

#import "lib/ikea.typ": *

#let nerv-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.5, 7.5, -4.2, 4.2, step: 1.0)

  // Bottom: 6061-T6 aluminum chassis mounting plate + 4x M3 standoffs
  iso-block((-2.9, -2.5, -2.5), (5.8, 5.0, 0.25), top-fill: c-surface, right-fill: c-bg, left-fill: c-bg, stroke-col: c-line-hi, stroke-w: 0.65pt)
  for (sx, sy) in ((-2.4, -2.0), (2.4, -2.0), (-2.4, 2.0), (2.4, 2.0)) {
    iso-drum((sx, sy, -2.25), 0.22, 0.95, body-fill: c-raised, top-fill: c-surface, stroke-col: c-label, stroke-w: 0.6pt)
    explode-line((sx, sy, -1.3), (sx, sy, -0.35), col: c-line-hi)
  }

  // Middle: Nerv Pro 110 x 100 mm 6-layer matte-black PCB
  iso-block((-2.8, -2.4, -0.35), (5.6, 4.8, 0.3), top-fill: c-surface, right-fill: c-raised, left-fill: c-bg, stroke-col: c-text, stroke-w: 0.85pt)

  // Battery XT90 input on front-left edge
  iso-block((-2.6, -2.2, -0.05), (1.1, 0.85, 0.55), top-fill: c-raised, stroke-col: c-text)
  // 5x Actuator ports (2x XT90(2+2) legs + 3x XT30(2+2) arms/waist) along right & back edges
  for py in (-1.7, -0.5) {
    iso-block((1.7, py, -0.05), (1.05, 0.85, 0.48), top-fill: c-raised, stroke-col: c-text)
  }
  for px in (-1.6, -0.3, 1.0) {
    iso-block((px, 1.65, -0.05), (0.85, 0.65, 0.38), top-fill: c-raised, stroke-col: c-text)
  }
  // STM32H723VGT6 LQFP-100 MCU in center
  iso-block((-0.75, -0.55, -0.05), (1.2, 1.2, 0.14), top-fill: c-bg, stroke-col: c-info, stroke-w: 0.7pt)

  // ONE FLAME ON COVER: Bolted 80 A MIDI fuse F1 hovering above M5 brass spacers!
  iso-drum((-1.55, -0.45, -0.05), 0.24, 0.45, body-fill: c-raised, top-fill: c-surface, stroke-col: c-sel, stroke-w: 0.7pt)
  iso-drum((-1.55, 1.05, -0.05), 0.24, 0.45, body-fill: c-raised, top-fill: c-surface, stroke-col: c-sel, stroke-w: 0.7pt)
  explode-line((-1.55, -0.45, 0.4), (-1.55, -0.45, 1.45), col: c-sel)
  explode-line((-1.55, 1.05, 0.4), (-1.55, 1.05, 1.45), col: c-sel)
  // MIDI fuse body floating above
  iso-block((-1.85, -0.75, 1.45), (0.6, 2.1, 0.32), top-fill: c-bg, right-fill: c-surface, left-fill: c-surface, stroke-col: c-sel, stroke-w: 1.1pt)
  // M5 screws floating above fuse lugs
  iso-fastener((-1.55, -0.45, 2.2), target-3d: (-1.55, -0.45, 1.77), len: 0.32)
  iso-fastener((-1.55, 1.05, 2.2), target-3d: (-1.55, 1.05, 1.77), len: 0.32)
  // Flame callout label
  let fl = iso(-1.55, 0.3, 1.77)
  line((fl.at(0) - 0.35, fl.at(1) + 0.1), (-4.3, 2.05), stroke: 0.8pt + c-sel)
  content((-4.45, 2.05), anchor: "east", text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[F1 · 80 A MIDI FUSE])

  // Subtle bus labels
  content((4.1, -0.65), anchor: "west", text(font: mono, size: 5.8pt, fill: c-label)[J11–J12 LEGS · XT90(2+2)])
  content((2.6, 2.45), anchor: "west", text(font: mono, size: 5.8pt, fill: c-label)[J13–J15 ARMS & WAIST · XT30(2+2)])
  content((-4.3, -1.75), anchor: "east", text(font: mono, size: 5.8pt, fill: c-label)[J1 · 48 V PACK IN])
})

#show: assembly-manual.with(
  sku: "MUNI-NERV",
  title: "Nerv & Nerv Pro",
  subtitle: "Power Distribution, Electronic Breaker & FDCAN Spine — Installation, Wiring & Commissioning",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "ROUTED · PRE-FAB HOLD — VERIFY Q1, PORT FETS & BENCH GATES BEFORE LIVE PACK"),
  readouts: (
    ("Nerv (Mini)", "90 × 75 mm · 4 CAN · 28 A"),
    ("Nerv Pro (Full)", "110 × 100 mm · 5 CAN · 80 A"),
    ("MCU", "STM32H723VGT6"),
    ("Bus Range", "12S · 36–50.4 V DC"),
    ("Build Time", "60 min"),
  ),
  cover-art: nerv-cover-art,
  safety-gate: (
    [*Not safety-rated.* Hardware E-stop latches (`U4`) and electronic breakers cut motor power in hardware, but Nerv carries no functional-safety certification. Any USB or network software stop is a convenience, *never* an E-stop.],
    [*Never power from a live battery on first bring-up.* All initial checks use a current-limited bench PSU (`15 V / 0.5 A` for `Q1`, `48 V` limited for startup). Nobody within `1.5 m` of robot feet (or `2.5 m` of a loaded arm) while motors are armed.],
    [*`BEFORE_FIRST_SESSION` hold:* Confirm external E-stop cable (`stop-cable`), overhead hoist support, external battery cut-off, and hand-measured `Q1` & port-FET diode checks before enabling any actuator port.],
  ),
)

= Overview & Variant Matrix

Nerv is the spinal cord of every Muni robot: 48 V battery entry, ideal-diode polarity protection, main electronic breaker (`TPS48111`), per-port eFuses, hardware E-stop latches (`U4` `SN74AUP1G74`), regenerative braking channel(s), and isolated Classic CAN 2.0B / CAN-FD buses driven by an `STM32H723VGT6` microcontroller.

Two boards share the same `nerv-fw` Rust firmware codebase (selected at compile time via `--features nerv` or `--features nerv-pro`) and safety state machine, scaled for Rook Mini and Rook Full:

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #caps(fill: c-text)[Nerv vs. Nerv Pro Architecture Comparison]
    #v(0.55em)
    #table(
      columns: (1.1fr, 1.35fr, 1.45fr),
      [*Subsystem*], [*Nerv (Rook Mini)*], [*Nerv Pro (Rook Full)*],
      [PCB Outline & Stackup], [90 × 75 mm · 8-layer · 1.6 mm ENIG], [110 × 100 mm · 6-layer · 1 oz inner & outer],
      [Battery Input & Main Fuse], [`J1` XT60 · soldered 40 A fuse `F1`], [`J1` XT90 · bolted 80 A 58 V MIDI fuse `F1` (2.5 kA)],
      [Total / 1 s Current Cap], [*28 A* (5 ms) · 15 A 1 s avg (`Q1` thermal rule)], [*80 A* (5 ms) · 35 A 1 s avg · legs 40 A/0.45 s, 50 A/0.30 s],
      [Actuator CAN Ports], [*4 buses* (`J11–J14`, XT30(2+2)) · *25 motors*], [*5 buses* (`J11–J12` XT90(2+2) legs, `J13–J15` XT30) · *31 motors*],
      [Port Pre-Charge], [Per-port `PP_GO` 150 ms pulse resistors (78% lock)], [Shared `LM5013` (`U39`) 2.5 A current source (83% lock)],
      [Brake Channels], [1 channel (`BRK_OK` / `BRK_VS`, `F3` + `WH100` 6.8 Ω)], [2 channels (`BRK1` + `BRK2`, independent resistors)],
      [Head & Aux Power], [Fused 48 V out (`J2`) to external 16.8 V converter], [On-board 16.8 V 2 A head supply + `J8` 48 V thigh fans (`U43 GPIO0`)],
      [Charger Input], [Direct to battery pack (never through Nerv)], [Shared charger return bay `J9` (isolated from `VBUS48` motor bus)],
    )
  ],
)

#tools-strip((
  ("Hex Keys & Nut Driver", "2.0 · 2.5 · 8 mm", "M3 board standoffs & M5 brass fuse lug nuts"),
  ("Torque Wrench", "0.6 – 4.5 N·m", "0.6 N·m M3 standoffs; 4.5 N·m M5 MIDI fuse lugs"),
  ("Multimeter", "Diode + DC V + Ω", "Mandatory Q1, port-FET & 120 Ω bus checks"),
  ("Bench Power Supply", "0–60 V · Current Limit", "15 V @ 0.5 A for Q1 check; 48 V limited for bring-up"),
  ("SWD / USB-C Probe", "Tag-Connect TC2030", "J6 TC2030-IDC-NL SWD or J3 USB-C DFU flashing"),
  ("Thermal Pad & Loctite", "3 mm soft pad · 243", "Back-side MOSFET pad on Nerv Pro; M3/M5 fasteners"),
))

#pagebreak()

#heading(level: 2, numbering: none)[Hardware Identification & Bill of Materials]

#hardware-gauge-1to1((
  ("M3×8 SHCS (Board)", 3.0, 8.0, "shcs", 4),
  ("M3×15 Standoff", 3.0, 15.0, "standoff", 4),
  ("M5×12 SHCS (F1)", 5.0, 12.0, "shcs", 2),
  ("M5×4.5 Brass Spacer", 5.0, 4.5, "standoff", 2),
  ("M4×10 (WH100)", 4.0, 10.0, "shcs", 4),
  ("M3×10 (E-Stop Plt)", 3.0, 10.0, "shcs", 4),
))

#parts-manifest((
  ("NERV-PCBA", "Nerv (90×75) or Nerv Pro (110×100) Main Board", "Matte-Black ENIG · Conformal Coated", 1, "Inspect shunts, TVS polarity & keep-out zones"),
  ("FUSE-MIDI80", "80 A 58 V DC MIDI Fuse (JDT 0498080.J / MIDA-80A)", "Bolted 30 mm M5 · Nerv Pro only", 1, "Must sit on 4.5 mm brass/Cu spacers, never PCB"),
  ("SPCR-M5-BR", "High-Current M5 Brass / Copper Spacer (Ø10 × 4.5 mm)", "C36000 Brass or C110 Cu", 2, "Carries full 80 A bus current under F1 lugs"),
  ("BRK-WH100", "Chassis-Mount Regen Brake Resistor (6.8 Ω, 100 W)", "TT Electronics WH100 (×2 on Pro)", 1, "Verify ≤ 5 µH with twisted 1.5 mm² lead"),
  ("STOP-CBL", "Dual-NC Latching E-Stop + Momentary Start Cable", "IDEC XW1E + 10 m 5-core + ODU", 1, "5-pin J4 lead; check 60 Ω / 150 Ω box resistors"),
  ("THERM-PAD", "3.0 mm Soft Silicone Thermal Pad (Nerv Pro Back)", "≥ 3 W/m·K · Electrically Insulating", 1, "Bridges 2.3 mm IPT015N10N5 FETs to Al plate"),
))

#pagebreak()

= Mechanical Mounting & High-Current Fuse Assembly

Nerv mounts on four `M3` corner standoffs (`H1`–`H4`). On Nerv Pro, all 19 power MOSFETs (`IPT015N10N5`) sit on the back face (`2.3 mm` tall) and *require* thermal coupling into the chest aluminum cold plate; bare natural convection reaches `~135 °C` at `35 A` sustained load.

#build-step(
  1,
  "Seat Thermal Pad, Standoffs & 80 A MIDI Fuse (F1)",
  time: "15 min",
  difficulty: 2,
  parts: ("NERV-PCBA ×1", "M3 Standoffs ×4", "SPCR-M5-BR ×2", "FUSE-MIDI80 ×1"),
  tools: ("2.5 mm hex", "8 mm nut"),
  torque: "0.6 / 4.5 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.5, 2.7, step: 0.9)

    // Left: Orthographic side stack of Nerv Pro thermal pad + aluminum plate + M3 standoff
    rect((-6.7, -1.8), (-1.7, -1.35), fill: c-surface, stroke: 0.75pt + c-text)
    content((-4.2, -1.58), text(font: mono, size: 5.5pt, fill: c-label)[ALUMINUM COLD PLATE])
    // Soft 3 mm thermal pad
    rect((-5.8, -1.35), (-2.6, -0.9), fill: c-raised, stroke: 0.6pt + c-info)
    content((-4.2, -1.12), text(font: mono, size: 5.2pt, fill: c-info)[3.0 mm SOFT THERMAL PAD])
    // Back-side MOSFETs pressing into pad
    for mx in (-5.3, -4.4, -3.5) {
      rect((mx, -0.9), (mx + 0.55, -0.62), fill: c-bg, stroke: 0.55pt + c-text)
    }
    // Nerv Pro PCB
    rect((-6.5, -0.62), (-1.9, -0.35), fill: c-surface, stroke: 0.85pt + c-text)
    content((-4.2, -0.49), text(font: mono-m, size: 5.2pt, fill: c-text)[NERV PRO 6L PCB])
    // M3 Standoffs on corners
    rect((-6.35, -1.35), (-6.05, -0.62), fill: c-raised, stroke: 0.6pt + c-text)
    rect((-2.35, -1.35), (-2.05, -0.62), fill: c-raised, stroke: 0.6pt + c-text)
    callout-tag((-6.2, 0.55), "1", from: (-6.2, -0.35), text-label: "M3×8 · 0.6 N·m", side: "right")
    content((-4.2, -2.2), text(font: mono-m, size: s-xs, fill: c-label)[A · BACK-SIDE FET COOLING STACK])

    // Right: Exploded section of Nerv Pro F1 80 A MIDI fuse on M5 brass spacers (ONE FLAME)
    rect((0.6, -1.35), (6.6, -1.05), fill: c-surface, stroke: 0.8pt + c-text)
    content((3.6, -1.20), text(font: mono, size: 5.2pt, fill: c-label)[PCB F1 M5 POWER PADS (30.0 mm C-C)])
    // Two 4.5 mm brass spacers
    rect((1.75, -1.05), (2.45, -0.25), fill: c-raised, stroke: 0.75pt + c-info)
    rect((4.75, -1.05), (5.45, -0.25), fill: c-raised, stroke: 0.75pt + c-info)
    // MIDI fuse body (hangs 4 mm below lugs!)
    rect((1.6, 0.55), (5.6, 0.78), fill: c-raised, stroke: 0.85pt + c-text)
    rect((2.55, 0.08), (4.65, 0.88), fill: c-surface, stroke: 0.85pt + c-text)
    content((3.6, 0.48), text(font: mono-m, size: 5.5pt, fill: c-text)[80 A MIDI F1])
    // Dashed alignment lines
    line((2.1, -0.25), (2.1, 1.55), stroke: (paint: c-line-hi, thickness: 0.5pt, dash: (2pt, 2pt)))
    line((5.1, -0.25), (5.1, 1.55), stroke: (paint: c-line-hi, thickness: 0.5pt, dash: (2pt, 2pt)))
    // M5 bolt heads above
    rect((1.9, 1.55), (2.3, 1.85), fill: c-raised, stroke: 0.65pt + c-text)
    rect((4.9, 1.55), (5.3, 1.85), fill: c-raised, stroke: 0.65pt + c-text)
    // Page's ONE FLAME arrow cleanly centered between the bolts
    motion-arrow((3.6, 2.0), (3.6, 1.15), flame: true)
    content((3.6, 2.25), text(font: mono-m, size: s-xs, fill: c-sel)[TORQUE M5 · 4.5 N·m])

    // Detail loupe on brass spacer seating
    detail-loupe((2.1, -0.65), (-0.45, 1.35), 1.0, title: "M5 Brass", () => {
      rect((-0.55, -0.55), (0.55, -0.35), fill: c-surface, stroke: 0.55pt + c-text)
      rect((-0.32, -0.35), (0.32, 0.25), fill: c-raised, stroke: 0.65pt + c-info)
      rect((-0.55, 0.25), (0.55, 0.45), fill: c-raised, stroke: 0.55pt + c-text)
      content((0, -0.05), text(font: mono-m, size: 5pt, fill: c-info)[4.5 mm])
    })

    dim-line((2.1, -1.35), (5.1, -1.35), "30.0 mm", offset: (0, -0.45))
    content((3.6, -2.2), text(font: mono-m, size: s-xs, fill: c-text)[B · BOLTED F1 FUSE (NERV PRO)])
  }),
  actions: (
    [*Mount Nerv (Mini):* Thread four `M3 × 15 mm` standoffs (`14 mm` fallback) onto the chassis rail and secure `H1`–`H4` with `M3 × 8` SHCS to `0.6 N·m`. Keep all four `H1`–`H4` pads clear of uninsulated chassis shorts — Nerv maintains the robot's *single* resistive frame tie.],
    [*Mount Nerv Pro (Full):* Place the `3.0 mm` electrically insulating thermal pad squarely over the back-side `IPT015N10N5` FET array before seating onto the chest aluminum cold plate (`31 mm` total envelope height). Torque `H1`–`H4` evenly in a cross pattern.],
    [*Install Nerv Pro `F1` (`80 A` MIDI fuse):* Place two `Ø10 × 4.5 mm` *brass or copper* spacers directly onto the `30.0 mm`-pitch `F1` board pads. The MIDI fuse housing hangs `~4 mm` below its metal lugs and cannot sit flush on the PCB.],
    [Seat the `0498080.J` / `MIDA-80A` fuse across both spacers, insert `M5 × 12` bolts with spring washers and locknuts, and torque to `4.5 N·m`. Confirm zero solder-mask damage beneath the fuse body.],
  ),
  check: [Board sits completely flat with zero flex; on Nerv Pro, thermal pad compresses evenly across all back-side FETs and `F1` resistance across lugs reads `< 1.5 mΩ` (four-wire check).],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.65), (2.2, -0.4), fill: c-surface, stroke: 0.7pt + c-text)
    rect((-1.4, -0.4), (-0.85, 0.05), fill: c-raised, stroke: 0.7pt + c-ok)
    rect((0.85, -0.4), (1.4, 0.05), fill: c-raised, stroke: 0.7pt + c-ok)
    rect((-1.55, 0.05), (1.55, 0.25), fill: c-raised, stroke: 0.7pt + c-ok)
    rect((-0.7, -0.2), (0.7, 0.35), fill: c-bg, stroke: 0.7pt + c-ok)
    content((0, -0.95), text(font: mono, size: s-xs, fill: c-label)[Brass/Cu spacer · 0.5 mm air under body])
  }),
  [Use solid `4.5 mm` brass or copper M5 spacers under `F1` so full `80 A` current flows cleanly into the PCB copper pads.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.65), (2.2, -0.4), fill: c-surface, stroke: 0.7pt + c-text)
    rect((-1.4, -0.4), (-0.85, 0.05), fill: c-bg, stroke: (paint: c-fault, thickness: 0.7pt, dash: "dashed"))
    rect((0.85, -0.4), (1.4, 0.05), fill: c-bg, stroke: (paint: c-fault, thickness: 0.7pt, dash: "dashed"))
    rect((-1.55, -0.25), (1.55, -0.05), fill: c-raised, stroke: 0.7pt + c-fault)
    rect((-0.7, -0.42), (0.7, 0.1), fill: c-fault, stroke: 0.7pt + c-fault)
    content((0, -0.95), text(font: mono, size: s-xs, fill: c-fault)[Stainless spacer or fuse crushing PCB])
  }),
  [Never bolt `F1` directly to the PCB (crushes plastic body & lifts lugs) or use high-resistance steel/nylon spacers.],
)

#pagebreak()

= Brake Resistor, E-Stop Cable & Actuator CAN-FD Topology

Because Nerv's input ideal diode (`Q1`) blocks reverse current into the battery, regenerative braking energy from stopping limbs has nowhere to go except the local brake resistor (`WH100`). Similarly, every hardware arming path is gated by the dual-channel `stop-cable` wired to `J4`.

#build-step(
  2,
  "Wire Regen Brake Resistor, E-Stop Cable (J4) & Actuator Bus Topology",
  time: "20 min",
  difficulty: 2,
  parts: ("BRK-WH100 ×1 (×2 Pro)", "STOP-CBL ×1", "XT30(2+2) / XT90(2+2) Harnesses", "J8 Fan Plug (Pro)"),
  tools: ("Multimeter", "2.5 mm hex", "Wire twist & sleeve"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.9, 2.7, step: 0.9)

    // Central Nerv / Nerv Pro schematic block
    rect((-2.2, -1.6), (2.2, 1.8), fill: c-surface, stroke: 0.9pt + c-text)
    content((0, 1.45), text(font: mono-sb, size: 6.5pt, fill: c-text)[NERV / NERV PRO])
    content((0, 1.0), text(font: mono, size: 5.5pt, fill: c-label)[STM32H723 · 120 Ω ON-BOARD])

    // Left top: E-Stop Box -> ODU Breakaway -> Protection Board -> J4
    rect((-7.1, 0.65), (-4.4, 2.15), fill: c-raised, stroke: 0.75pt + c-sel)
    content((-5.75, 1.7), text(font: mono-m, size: 5.5pt, fill: c-sel)[E-STOP + START])
    content((-5.75, 1.3), text(font: mono, size: 4.8pt, fill: c-text)[NC1 60 Ω · NC2 150 Ω])
    content((-5.75, 0.92), text(font: mono, size: 4.8pt, fill: c-label)[IDEC XW1E · 10 m])
    // Line to J4 (ONE FLAME on page!)
    line((-4.4, 1.4), (-2.2, 1.4), stroke: 1.1pt + c-sel, mark: (end: ">", fill: c-sel, size: 0.16))
    content((-3.3, 1.72), text(font: mono-m, size: 5.2pt, fill: c-sel)[J4 (5-PIN)])
    content((-3.3, 1.08), text(font: mono, size: 4.6pt, fill: c-label)[ODU 58 N Breakaway])

    // Left bottom: Brake Resistor WH100 (6.8 ohm)
    rect((-7.1, -1.75), (-4.4, -0.45), fill: c-bg, stroke: 0.75pt + c-info)
    content((-5.75, -0.9), text(font: mono-m, size: 5.5pt, fill: c-info)[WH100 · 6.8 Ω])
    content((-5.75, -1.35), text(font: mono, size: 5pt, fill: c-label)[53.5 V ON · ≤ 5 µH])
    line((-4.4, -1.1), (-2.2, -1.1), stroke: 0.9pt + c-info)
    content((-3.3, -0.82), text(font: mono, size: 4.8pt, fill: c-info)[TWISTED 1.5 mm²])

    // Bottom: Battery J1 + Pro Shared Charger J9 + Pro Fans J8
    rect((-2.6, -2.7), (-0.15, -2.05), fill: c-raised, stroke: 0.75pt + c-text)
    content((-1.38, -2.38), text(font: mono-m, size: 5.2pt, fill: c-text)[J1 · 48 V PACK])
    line((-1.15, -2.05), (-1.15, -1.6), stroke: 0.9pt + c-text, mark: (end: ">", fill: c-text, size: 0.14))

    rect((0.15, -2.7), (2.75, -2.05), fill: c-bg, stroke: 0.65pt + c-info)
    content((1.45, -2.38), text(font: mono, size: 4.8pt, fill: c-info)[PRO: J9 CHG · J8 FAN])
    line((1.25, -2.05), (1.25, -1.6), stroke: 0.75pt + c-info)

    // Right: Actuator CAN-FD daisy chains with far-end 120 ohm termination
    let ports = (
      (1.45, "J11 · R-LEG", "P1 · CAN1"),
      (0.55, "J12 · L-LEG", "P2 · CAN2"),
      (-0.35, "J13 · R-ARM", "P3 · CAN3"),
      (-1.25, "J14/15 · L-ARM/WAIST", "P4/5 · SPI CAN"),
    )
    for (py, lbl, bus) in ports {
      line((2.2, py), (3.3, py), stroke: 0.8pt + c-text)
      rect((3.3, py - 0.28), (5.75, py + 0.28), fill: c-raised, stroke: 0.65pt + c-text)
      content((4.52, py + 0.08), text(font: mono-m, size: 5pt, fill: c-text)[#lbl])
      content((4.52, py - 0.14), text(font: mono, size: 4.5pt, fill: c-label)[#bus])
      // Far-end 120 ohm terminator
      line((5.75, py), (6.15, py), stroke: 0.65pt + c-ok)
      rect((6.15, py - 0.18), (6.95, py + 0.18), fill: c-bg, stroke: 0.65pt + c-ok)
      content((6.55, py), text(font: mono-m, size: 4.8pt, fill: c-ok)[120 Ω])
    }

    // Center detail note inside Nerv box
    rect((-1.85, -1.35), (1.85, 0.55), fill: c-bg, stroke: 0.45pt + c-line-hi)
    content((0, 0.22), text(font: mono-m, size: 5.2pt, fill: c-text)[XT30(2+2) PINOUT (VERIFIED)])
    content((0, -0.18), text(font: mono, size: 5pt, fill: c-label)[Pin 1: +48 V   Pin 2: GND])
    content((0, -0.54), text(font: mono, size: 5pt, fill: c-info)[Pin 3: CAN_L   Pin 4: CAN_H])
    content((0, -1.0), text(font: mono, size: 4.8pt, fill: c-ok)[Bus unpowered: CANH–CANL = 60 Ω])
  }),
  actions: (
    [*Brake resistor (`WH100`, 6.8 Ω):* Bolt to the rear aluminum crossbar (`≥ 29 mm` from battery behind steel shield) using `4 × M4`. Twist the `1.5 mm²` 105 °C twin lead tightly (`≤ 1 m`, total inductance `≤ 5 µH`) and plug into the dedicated brake header (`BRK1`, plus `BRK2` on Nerv Pro).],
    [*E-stop cable (`J4`, 5-pin):* Verify pin order `1 STOP2_RET · 2 STOP_NC · 3 STOP2_NC · 4 GND · 5 START` on the protection board lead (note: ODU breakaway ring uses a different order so adjacent shorts cannot blind a loop). Route clear of 48 V cables and bond the metal entry plate to the frame rail (`< 0.1 Ω`).],
    [*Actuator CAN buses (`J11`–`J14`, plus `J15` on Nerv Pro):* Verify `XT30(2+2)` pins (`1 +48 V · 2 GND · 3 CAN_L · 4 CAN_H`) and beep out `XT90(2+2)` leg plugs on Nerv Pro before crimping (`+` is right, chamfered side is `−`). Each bus already carries a `120 Ω` resistor on Nerv; fit one `120 Ω` terminator at the far actuator of every chain.],
    [*Nerv Pro thigh fans (`J8`) & charger return (`J9`):* Seat the Molex DuraClik `502351-0200` housing into `J8` (`+48 V` is the pin nearer the brake plug; low-side switched by `U43` pin 9 `GPIO0` behind `F6` 0.5 A slow fuse). Route the isolated foot wireless charger return into `J9` without tying `CHG_NEG` to chassis metal.],
  ),
  check: [Unpowered multimeter across `CAN_H` to `CAN_L` on every populated port reads `60 Ω ± 3 Ω` (two `120 Ω` resistors in parallel). Brake loop reads `6.8 Ω ± 5%` at the plug. Both E-stop NC loops open cleanly when pressed (`∞ Ω`) and read `60 Ω` / `150 Ω` closed.],
)

#safety-callout("warn", "XT90(2+2) Signal Pin Verification on Nerv Pro", [The two side-by-side signal contacts on `AMASS_XT90PW(2+2)-M` leg plugs lack polarity markings on the vendor drawing. Beep out `CAN_H` and `CAN_L` end-to-end against `U11`/`U12` transceiver pins on the first physical board before crimping any Rook Full leg harness.])

#pagebreak()

= Firmware Flashing (`nerv-fw`) & Mandatory Bench Commissioning

Before any live battery touches Nerv, flash the verified `STM32H723VGT6` firmware and execute the `BEFORE_FIRST_SESSION` hand checks and `SERVICE_CHECKS` gates in order.

#build-step(
  3,
  "Flash STM32H723VGT6 via SWD (J6) or USB-C DFU (J3)",
  time: "10 min",
  difficulty: 1,
  parts: ("Mounted NERV-PCBA", "Tag-Connect TC2030-IDC-NL or USB-C Data Cable"),
  tools: ("ST-Link / probe-rs", "Host workstation (Rust toolchain)"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -1.9, 1.9, step: 0.9)

    // Host PC -> USB-C J3 (Logic +5V OR'd) / SWD J6 (TC2030) -> STM32H723 -> EEPROM U27 & IMU U26
    rect((-6.8, -0.75), (-4.5, 0.75), fill: c-raised, stroke: 0.75pt + c-text)
    content((-5.65, 0.2), text(font: mono-sb, size: 6pt, fill: c-text)[HOST PC])
    content((-5.65, -0.25), text(font: mono, size: 5pt, fill: c-label)[probe-rs / dfu])

    // Two horizontal paths: SWD (top) and USB-C (bottom)
    line((-4.5, 0.45), (-1.8, 0.45), stroke: 1.0pt + c-info, mark: (end: ">", fill: c-info, size: 0.16))
    content((-3.15, 0.78), text(font: mono-m, size: 5.2pt, fill: c-info)[J6 · TC2030 SWD])
    line((-4.5, -0.45), (-1.8, -0.45), stroke: 1.0pt + c-text, mark: (end: ">", fill: c-text, size: 0.16))
    content((-3.15, -0.78), text(font: mono-m, size: 5.0pt, fill: c-text)[J3 · USB-C (+5 V LOGIC)])

    // STM32H723 block
    rect((-1.8, -1.35), (1.9, 1.35), fill: c-surface, stroke: 0.9pt + c-text)
    content((0.05, 0.85), text(font: mono-sb, size: 6pt, fill: c-text)[STM32H723VGT6])
    content((0.05, 0.35), text(font: mono, size: 5.2pt, fill: c-info)[53.4 KB Flash · 21.6 KB RAM])
    content((0.05, -0.15), text(font: mono, size: 5pt, fill: c-label)[IWDG1: 2.00 ms · 200 Hz FSM])
    content((0.05, -0.65), text(font: mono, size: 4.8pt, fill: c-ok, "--features nerv | nerv-pro"))
    content((0.05, -1.05), text(font: mono, size: 4.8pt, fill: c-label)[BOOT0 = 10 kΩ GND])

    // Right: Peripherals checked at boot
    line((1.9, 0.75), (3.4, 0.75), stroke: 0.8pt + c-label, mark: (end: ">", fill: c-label, size: 0.14))
    rect((3.4, 0.25), (6.8, 1.25), fill: c-bg, stroke: 0.65pt + c-line-hi)
    content((5.1, 0.9), text(font: mono-m, size: 5.2pt, fill: c-text)[U27 · 24AA02E48 EEPROM])
    content((5.1, 0.5), text(font: mono, size: 4.8pt, fill: c-label)[I2C1 0x50 · Dual CRC32-C Lock])

    line((1.9, -0.75), (3.4, -0.75), stroke: 0.8pt + c-label, mark: (end: ">", fill: c-label, size: 0.14))
    rect((3.4, -1.25), (6.8, -0.25), fill: c-bg, stroke: 0.65pt + c-line-hi)
    content((5.1, -0.6), text(font: mono-m, size: 5.2pt, fill: c-text)[U26 · ISM330DHCX IMU])
    content((5.1, -1.0), text(font: mono, size: 4.8pt, fill: c-label)[SPI1 · Calibrate Temp Offset])
  }),
  actions: (
    [*Disconnect 48 V pack and all motor harnesses.* Connect USB-C (`J3`) to power the `+5 V` logic rail cleanly via Schottky OR-diodes `D4`/`D5` without energizing `VBUS48`.],
    [*Build the exact board target:* run `cargo build --release --features nerv` (Rook Mini) or `cargo build --release --no-default-features --features nerv-pro` (Rook Full) inside `electronics/nerv-fw/firmware/nerv-stm32`. Never flash a `nerv-pro` binary onto a `nerv` board (80 A limit exceeds Nerv's `Q1` and `F1`).],
    [*Flash via `J6` (`TC2030-IDC-NL`):* hold the pogo cable square on `PA13`/`PA14` SWD pads and run `probe-rs run --chip STM32H723VGTx`, or hold `BOOT0` high during USB-C reset for ROM DFU flashing.],
    [*Record room-temperature offset:* compare `U26` (`ISM330DHCX`) die temperature against a bench thermometer and store the calibration offset (datasheet uncalibrated tolerance is `±15 °C`, and board thermal shutoff triggers at `60 °C`).],
  ),
  check: [USB 2.0 FS enumerates cleanly (`64 B` bulk + ZLP), `nerv-proto` heartbeat telemetry streams `VBUS48 < 5 V`, board temp matches ambient, and `STOP_CLR` toggles cleanly when pressing/releasing the E-stop box.],
)

#build-step(
  4,
  "Execute Pre-Session Q1, Port-FET & Startup Safety Gate Checks",
  time: "15 min",
  difficulty: 3,
  parts: ("Flashed NERV-PCBA", "15 V / 0.5 A Test Cable (XT60/XT90)", "48 V Current-Limited Bench PSU"),
  tools: ("Multimeter (Diode + DC V)", "Bench PSU", "Stop Box"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -1.7, 1.85, step: 0.9)

    // 4-stage commissioning pipeline diagram
    let stages = (
      (-5.4, "1 · Q1 HAND CHECK", "15 V @ 0.5 A PSU", "A–B < 0.05 V DC", c-info),
      (-1.8, "2 · PORT DIODE", "C (RS1x) ↔ D (Plug+)", "> 1.5 V BOTH WAYS", c-info),
      (1.8, "3 · SHORT + 10 s", "3-Pulse Breaker Open", "VBUS ≥ 2 V · 10 s Cool", c-sel),
      (5.4, "4 · MOTOR GATE", "0x700B / 0x7028", "0x702A = 0 READBACK", c-ok),
    )
    for (idx, st) in stages.enumerate() {
      let (sx, title, sub1, sub2, col) = st
      rect((sx - 1.55, -1.05), (sx + 1.55, 1.05), fill: c-surface, stroke: 0.85pt + col)
      content((sx, 0.62), text(font: mono-sb, size: 5.5pt, fill: col)[#title])
      line((sx - 1.35, 0.3), (sx + 1.35, 0.3), stroke: 0.4pt + c-line-hi)
      content((sx, -0.05), text(font: mono, size: 5pt, fill: c-text)[#sub1])
      content((sx, -0.55), text(font: mono-m, size: 5pt, fill: col)[#sub2])
      if idx < 3 {
        line((sx + 1.55, 0), (sx + 2.05, 0), stroke: 0.9pt + c-label, mark: (end: ">", fill: c-label, size: 0.14))
      }
    }
    content((0, -1.45), text(font: mono, size: 5.2pt, fill: c-label)[ANY SINGLE FAIL OR MISMATCH ENABLES ZERO MOTORS — LOCKS PORT IN U27 EEPROM])
  }),
  actions: (
    [*Hand check `Q1` ideal diode (before EVERY session):* With pack unplugged `10 min` and `A`/`B` `< 5 V`, measure Point `A` (test cable `+`) to Point `B` (upper end of `F2`) in diode mode: `0.3–0.7 V` forward, `> 1.5 V` / `OPEN` reversed. Then apply `15 V` limited to `0.5 A` (`J2` unplugged, below `35.4 V` breaker floor): `A` to `B` MUST read `< 0.05 V` (`> 0.3 V` = dead `U1`, running on body diode — *pull board*).],
    [*Diode-check all port FET pairs (`Q11–Q14` / `Q21–Q24`):* Pack & all motors unplugged `10 min` (`VBUS48 < 0.5 V`). Measure `RS1x` (Point `C`) to port plug `+` (Point `D`) in *both* polarities (`30 s` settle): both MUST read `OPEN` or `> 1.5 V`. Anything `< 1.5 V` indicates a shorted port FET — do not power.],
    [*Breaker-open short test & `10 s` proof-off (`48 V` limited bench PSU):* Perform the E-stop press test (press Stop → tap Start → verify both NC contacts open → release Stop → hold Start `1 s`). Confirm firmware runs the 3-pulse breaker-open short test (`VBUS ≥ 2 V`), completes the `10 s` `R10` cooldown + proof-off (`VIN - VBUS ≤ 3 V`), closes the breaker, verifies `BRK_OK` high & `BRK_VS` in `10–16 V`, and latches port pre-charge (`PP_CLK`).],
    [*Motor setup & readback gate:* Before torque is allowed, verify every active motor answers Type 4 stop, writes and *reads back* `limit_torque` (`0x700B`), `limit_spd` (`0x7017`), `canTimeout` (`0x7028` = `20 ms` / `400` counts), and factory `damper` (`0x702A = 0`). Execute quarterly `SERVICE_CHECKS` (heat switch dark `10 s`, gas latch blowers `0` for `30 s` where equipped).],
  ),
  check: [Zero `U27` port locks active, all `25` (Nerv) or `31` (Nerv Pro) motors pass `0x702A = 0` readback, `VBUS` drop `< 3 V`, and pressing E-stop drops all port rails immediately without software.],
)

#safety-callout("danger", "Post-Short Component Replacement & Arming Lock", [After any real dead short on an actuator port, `nerv-fw` persists a dual-CRC lock in `U27` EEPROM across power cycles. On first-article boards, a real dead short mandates replacing all port hot-swap ICs (`U11–U14`), main breaker IC (`U2`), and the faulted port's MOSFET pair before clearing the lock via `ServiceCommand::ClearPortLock` with verified `≥ 1500 mV` diode readings.])
