// Torc — Integrated Single-Motor Field-Oriented Controller Assembly & Bring-Up Manual
// Grounded in torc/hardware/README.md, A27/{DESIGN-BASIS,POWER-COPPER,fab/jlc/README}.md, torc-a27-bom-lcsc.csv & shop/data/products/torc.yaml

#import "lib/ikea.typ": *

#let torc-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.5, 7.5, -4.0, 4.0, step: 1.0)

  // Exploded isometric stack of Torc inside a machined aluminum rear actuator cap:
  // Bottom: Machined aluminum rear actuator cap + stator shaft carrying diametrically magnetized encoder magnet
  iso-drum((0, 0, -2.95), 2.55, 0.85, body-fill: c-surface, top-fill: c-bg, bore: 0.72, bolt-circle: 2.05, bolt-count: 8)
  // Motor rotor hub + diametrically magnetized encoder magnet on center axis
  iso-drum((0, 0, -2.10), 0.34, 0.42, body-fill: c-raised, top-fill: c-info, stroke-col: c-info)

  // Middle: Compliant silicone thermal gap pad ring under Q1-Q6 bridge FETs
  iso-drum((0, 0, -0.82), 2.05, 0.24, body-fill: c-surface, top-fill: c-surface, bore: 0.88, stroke-col: c-label)

  // Top: Torc 4-layer 2 oz circular/57-78 mm FOC PCB
  iso-drum((0, 0, 0.55), 2.38, 0.26, body-fill: c-surface, top-fill: c-raised, bolt-circle: 1.98, bolt-count: 8)
  // 6x TDSON-8 bridge FETs (Q1-Q6) along upper arc
  for (fx, fy) in ((-0.95, 0.85), (-0.32, 1.05), (0.32, 1.05), (0.95, 0.85), (-0.62, 0.35), (0.62, 0.35)) {
    iso-block((fx - 0.16, fy - 0.14, 0.81), (0.32, 0.28, 0.12), top-fill: c-bg, stroke-col: c-text)
  }
  // Dual daisy-chain XT30PW(2+2) connectors (J4, J5) + USB-C (J6)
  iso-block((-1.75, -0.65, 0.81), (0.65, 0.42, 0.36), top-fill: c-surface, stroke-col: c-text)
  iso-block((1.10, -0.65, 0.81), (0.65, 0.42, 0.36), top-fill: c-surface, stroke-col: c-text)
  iso-block((-0.32, -1.78, 0.81), (0.64, 0.42, 0.22), top-fill: c-surface, stroke-col: c-info)

  // ONE FLAME ON COVER: On-axis 21-bit magnetic encoder alignment axis (0.5-1.5 mm air gap)
  let mag-top = iso(0, 0, -1.68)
  let enc-bot = iso(0, 0, 0.55)
  line(mag-top, enc-bot, stroke: (paint: c-sel, thickness: 1.5pt, dash: (3pt, 2pt)))
  circle(mag-top, radius: 0.12, fill: c-sel, stroke: none)
  circle(enc-bot, radius: 0.12, fill: c-sel, stroke: none)
  line((0.35, -0.55), (3.15, -0.55), stroke: 0.65pt + c-sel)
  content((3.28, -0.55), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[ON-AXIS ENCODER \ 0.5 – 1.5 mm GAP])
})

#show: assembly-manual.with(
  sku: "MUNI-TORC",
  title: "Torc",
  subtitle: "Integrated Single-Motor FOC Controller · Reference Assembly & Bring-Up Manual",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "ON HOLD · REFERENCE BUILD · DO NOT FABRICATE OR POWER A27"),
  readouts: (
    ("MCU", "STM32G431CBT6"),
    ("Gate Driver", "DRV8353S + 6× 100 V"),
    ("Encoder", "MT6835 · 21-Bit Axis"),
    ("Bus", "12S Max · CAN-FD 5M"),
    ("Build Time", "~60 min"),
  ),
  cover-art: torc-cover-art,
  safety-gate: (
    [*Engineering hold — DO NOT FABRICATE OR POWER A27:* The `f46e6cc` A27 layout has mirrored `J4`/`J5` XT30PW(2+2) lands, an undersized `VBUS48` copper neck at `Q7`, and open plug-in/VM-clamp items (`DESIGN-BASIS.md`). No current, voltage, or thermal rating is measured or locked.],
    [*Fused 12S supply & 1.0 A bench first power-up:* There is *no fuse on the Torc PCB*. Always power from a current-limited `48 V / 1.0 A max` bench supply first (no motor attached), and use an external `Eaton PV-20A10F` (`20 A`, `1000 V DC`) fuse on any 12S battery.],
    [*Silent CAN = coast (no holding brake):* Loss of CAN-FD commands for `0.1 s` latches a fault and tri-states all 6 bridge FETs. A gravity-loaded arm or leg will drop immediately — run all open-shaft calibration unloaded.],
  ),
)

= Overview & Hardware Architecture

Torc is a single-motor Field-Oriented Control (FOC) driver designed to sit directly inside the rear aluminum bay of a RobStride RS00-class actuator (or on a bench dev mount). One `STM32G431CBT6` MCU drives a `TI DRV8353S` 100 V gate driver and six `Infineon BSC040N10NS5` (`4.0 mΩ`) TDSON-8 MOSFETs while reading a rear-mounted, shaft-centered `MT6835` 21-bit magnetic encoder over SPI.

Two combined power-and-CAN-FD ports (`J4`, `J5`) let drivers daisy-chain down a limb, and an onboard `USB-C` receptacle (`J6`) handles bench telemetry and recovery without an external dongle.

#tools-strip((
  ("Digital Multimeter", "Ω · Diode · Continuity", "Mandatory pre-power rail & plug polarity verification"),
  ("Soldering Station", "380 °C · 3.2 mm chisel", "High-thermal-mass chisel tip for 2 oz U / V / W pads"),
  ("Bench Power Supply", "48 V · 1.0 A current limit", "First power-up limit protects TVS on reversed polarity"),
  ("Feeler / Depth Gauge", "0.1 mm resolution", "Verify 0.5 – 1.5 mm encoder magnet air gap (1.0 mm nom)"),
  ("SWD Debug Probe", "ST-LINK / J-Link + pogo", "Required one-time BOOT0 option-byte flash via SWD"),
  ("Torque Driver", "0.35 N·m · 2.0 mm hex", "Uniform M2.5 mounting ring torque (zero MLCC flex)"),
))

#hardware-gauge-1to1((
  ("M2.5×6 SHCS (PCB)", 2.5, 6.0, "shcs", 8),
  ("Magnet Ø6×2.5", 6.0, 2.5, "pin", 1),
  ("Thermal Pad 1.5", 1.5, 18.0, "insert", 1),
  ("16 AWG U/V/W Strip", 1.6, 4.5, "pin", 3),
  ("M3×8 Cap Cover", 3.0, 8.0, "shcs", 4),
  ("1210 Bus Cap Ref", 2.5, 3.2, "standoff", 26),
))

#parts-manifest((
  ("TORC-PCB", "Torc 4-Layer 2 oz / 1 oz ENIG FOC Controller PCBA", "FR4 TG155 · Black", 1, "HOLD: verify corrected J4/J5 lands & power copper"),
  ("TORC-CAP", "Machined Aluminum Rear Actuator Housing / Heatsink Cap", "6061-T6 / 7075-T6", 1, "Degrease thermal boss; check ≥ 2.5 mm phase clearance"),
  ("TORC-PAD", "Compliant Electrically Isolating Thermal Gap Pad", "Silicone · 1.5 – 2.0 mm", 1, "Bridges Q1–Q6 FET thermal via array to aluminum cap"),
  ("TORC-MAG", "Diametrically Magnetized On-Axis Encoder Magnet", "Ø6 × 2.5 mm N35SH / SmCo", 1, "MUST be diametric (not axial!); mount on non-magnetic hub"),
  ("TORC-CON", "Dual Power + CAN-FD Daisy-Chain Connectors (J4, J5)", "XT30PW(2+2)-M (or pads)", 2, "Check + farthest from signals & CAN_H nearer mating face"),
  ("TORC-FUS", "External Supply Fuse + DIN Holder (Mandatory on Pack)", "Eaton PV-20A10F (20 A)", 1, "1000 V DC rated; never substitute 32 V auto blade fuses"),
))

#pagebreak()

= Board Inspection & Thermal Seating

Perform a full visual and multimeter screen *before* placing Torc into the aluminum housing or applying solder.

#build-step(
  1,
  "Visual Inspection, Multimeter Rail Screen & Thermal Pad Seating",
  time: "15 min",
  difficulty: 2,
  parts: ("TORC-PCB ×1", "TORC-CAP ×1", "TORC-PAD ×1", "M2.5×6 ×4..8"),
  tools: ("Loupe", "Multimeter", "2.0 mm hex"),
  torque: "0.35 N·m (M2.5)",
  loctite: "243 (light)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.3, 2.4, step: 0.9)

    // Left: Pre-power multimeter check map on Torc PCB top view
    circle((-4.55, 0.05), radius: 1.85, fill: c-surface, stroke: 0.85pt + c-text)
    // U1 MCU + U2 DRV8353 + Q1-Q6 bridge
    rect((-5.45, 0.82), (-3.65, 1.38), fill: c-raised, stroke: 0.7pt + c-text)
    content((-4.55, 1.10), text(font: mono-m, size: 5.5pt, fill: c-text)[Q1–Q6 BRIDGE])
    rect((-5.08, -0.32), (-4.02, 0.32), fill: c-bg, stroke: 0.65pt + c-info)
    content((-4.55, 0.0), text(font: mono, size: 5.2pt, fill: c-info)[U1 / U2])
    // J4 / J5 XT30PW(2+2)
    rect((-6.15, -0.82), (-5.50, -0.35), fill: c-raised, stroke: 0.7pt + c-text)
    rect((-3.60, -0.82), (-2.95, -0.35), fill: c-raised, stroke: 0.7pt + c-text)
    content((-5.82, -0.58), text(font: mono-m, size: 5pt, fill: c-text)[J4])
    content((-3.28, -0.58), text(font: mono-m, size: 5pt, fill: c-text)[J5])
    content((-4.55, -1.38), text(font: mono-m, size: 5.5pt, fill: c-ok)[VBUS–GND > 10 kΩ])

    // Right: Cross-section of Torc PCB seating onto thermal pad inside machined aluminum cap
    // Machined aluminum cap wall & thermal boss
    line((-0.65, -1.45), (4.65, -1.45), (4.65, 0.65), (4.12, 0.65), (4.12, -0.88), (-0.12, -0.88), (-0.12, 0.65), (-0.65, 0.65), close: true, fill: c-surface, stroke: 0.85pt + c-text)
    // Thermal pad under FET array (leaving center open for U3 encoder!)
    rect((0.15, -0.88), (1.35, -0.52), fill: c-info, stroke: 0.6pt + c-info)
    rect((2.65, -0.88), (3.85, -0.52), fill: c-info, stroke: 0.6pt + c-info)
    // Torc PCB hovering slightly above boss
    rect((-0.05, 0.25), (4.05, 0.58), fill: c-raised, stroke: 0.85pt + c-text)
    // Rear-mounted MT6835 encoder centered at x=2.0
    rect((1.65, 0.02), (2.35, 0.25), fill: c-bg, stroke: 0.7pt + c-ok)
    content((2.0, 0.85), text(font: mono-m, size: 5.5pt, fill: c-text)[TORC PCB (4L 2 oz)])

    // ONE FLAME ON PAGE: PCB seating drop arrow onto thermal pad + M2.5 bosses
    motion-arrow((2.0, 1.92), (2.0, 1.15), flame: true, label: "SEAT TO BOSSES")

    // Callouts placed cleanly on far right with zero overlap
    callout-tag((5.25, -0.68), "1", from: (3.85, -0.68), text-label: "1.5–2 mm Pad", side: "right")
    callout-tag((5.25, -1.45), "2", from: (4.65, -1.25), text-label: "6061 Cap", side: "right")
  }),
  actions: (
    [*Visual & hand check:* Under magnification, verify solder fillets on `U1` (`STM32G431CBT6`), `U2` (`DRV8353S`), `U3` (`MT6835`), and `Q1–Q6`. Lay a real `XT30PW(2+2)-M` plug against `J4`/`J5` to confirm land hand and polarity match before soldering.],
    [*Pre-power multimeter check:* Measure resistance on `VBUS48–GND`, `VM–GND`, `5V–GND`, `3V3–GND`, and across `U–V–W` pads. Confirm every rail reads `> 10 kΩ` (rising as capacitors charge) and zero dead shorts. Confirm `JP1` (`120 Ω` CAN termination) is *open* on pass-through nodes and *bridged* only on the distal limb end node.],
    [*Thermal pad placement:* Wipe the aluminum cap's machined thermal boss with isopropyl alcohol. Cut and press the `1.5–2.0 mm` electrically isolating silicone gap pad over the `Q1–Q6` thermal via array, keeping the *center encoder aperture completely clear* of pad material.],
    [Seat `TORC-PCB` onto the machined `M2.5` standoffs (on `R = 28 mm` ring for the 78 mm rear-bay layout) and torque `M2.5×6` screws in an opposing cross pattern to `0.35 N·m` — zero board warp near the `1210` ceramic bus capacitors.],
  ),
  check: [Thermal pad shows uniform `~20%` compression with zero bridged solder points to aluminum; `U3` (`MT6835`) sits cleanly centered over the shaft aperture; `VBUS48`, `U`, `V`, `W` all read `OPEN (> 10 MΩ)` to the anodized housing.],
)

#pagebreak()

= Stator Phase Soldering & On-Axis Encoder Air Gap

Heavy `U / V / W` phase joints and a precise `0.5–1.5 mm` magnetic encoder air gap are the two mechanical tolerances that govern smooth, silent FOC commutation.

#build-step(
  2,
  "Solder Heavy U / V / W Stator Leads & Verify 0.5–1.5 mm Encoder Air Gap",
  time: "20 min",
  difficulty: 3,
  parts: ("3× Stator Leads", "TORC-MAG Ø6×2.5", "Non-Mag Shaft Hub"),
  tools: ("380 °C chisel iron", "Flux + solder", "Feeler gauge"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.4, 2.5, step: 0.9)

    // Left: U / V / W phase pad array with low-profile flat leads
    rect((-6.6, -1.25), (-2.1, 1.55), fill: c-surface, stroke: 0.8pt + c-text)
    content((-4.35, 1.82), text(font: mono-m, size: 5.8pt, fill: c-text)[PHASE ORDER: U · V · W])
    for (idx, lbl) in ("U", "V", "W").enumerate() {
      let px = -5.65 + idx * 1.3
      rect((px - 0.38, 0.25), (px + 0.38, 1.15), fill: c-raised, stroke: 0.75pt + c-info)
      content((px, 0.70), text(font: mono-sb, size: 7pt, fill: c-text)[#lbl])
      // Flat trimmed silicone lead entering from bottom
      line((px, -1.65), (px, 0.55), stroke: 2.6pt + c-label)
      line((px, 0.25), (px, 0.85), stroke: 1.6pt + c-ok)
    }
    content((-4.35, -1.92), text(font: mono, size: 5.5pt, fill: c-label)[FLUSH FILLET · ≤ 1.8 mm HIGH])

    // Right: Section of shaft + diametric magnet + MT6835 air gap + detail loupe!
    // Aluminum shaft + non-magnetic brass/316SS carrier
    rect((0.95, -1.95), (2.15, -0.75), fill: c-surface, stroke: 0.8pt + c-text)
    // Diametrically magnetized N | S magnet
    rect((1.05, -0.75), (1.55, -0.32), fill: c-info, stroke: 0.7pt + c-text)
    rect((1.55, -0.75), (2.05, -0.32), fill: c-raised, stroke: 0.7pt + c-text)
    content((1.30, -0.54), text(font: mono-sb, size: 5.5pt, fill: c-bg)[N])
    content((1.80, -0.54), text(font: mono-sb, size: 5.5pt, fill: c-text)[S])

    // Torc PCB + MT6835 IC centered above magnet
    rect((0.05, 0.65), (3.05, 0.98), fill: c-raised, stroke: 0.85pt + c-text)
    rect((1.08, 0.35), (2.02, 0.65), fill: c-bg, stroke: 0.75pt + c-ok)
    content((1.55, 1.24), text(font: mono-m, size: 5.5pt, fill: c-ok)[U3 · MT6835 (TSSOP-16)])

    // ONE FLAME ON PAGE: 0.5-1.5 mm air gap callout between magnet & MT6835!
    line((1.55, -0.32), (1.55, 0.35), stroke: 1.35pt + c-sel, mark: (start: "<", end: ">", fill: c-sel, size: 0.14))
    content((0.68, 0.02), anchor: "east", text(font: mono-sb, size: 6pt, fill: c-sel)[0.5–1.5 mm])

    // Magnifying detail loupe on magnetic field geometry & air-gap tolerance
    detail-loupe((1.55, 0.02), (5.25, 0.15), 1.42, title: "MT6835 Air Gap", () => {
      rect((-0.68, 0.55), (0.68, 0.85), fill: c-bg, stroke: 0.7pt + c-ok)
      rect((-0.55, -0.82), (0.0, -0.38), fill: c-info, stroke: 0.65pt + c-text)
      rect((0.0, -0.82), (0.55, -0.38), fill: c-raised, stroke: 0.65pt + c-text)
      // Horizontal field lines parallel to PCB plane (B ~ 90-105 mT)
      bezier((-0.38, -0.38), (0.38, -0.38), (-0.42, 0.12), (0.42, 0.12), stroke: (paint: c-info, thickness: 0.6pt, dash: (2pt, 1.6pt)))
      content((0.0, 0.28), text(font: mono-m, size: 5.2pt, fill: c-text)[1.0 mm NOM])
      content((0.0, -1.04), text(font: mono, size: 4.8pt, fill: c-label)[Ø6×2.5 MAG])
    })
  }),
  actions: (
    [Strip `4.5 mm` from the `U`, `V`, and `W` silicone stator leads, twist tightly, and pre-tin both the wire tips and the heavy 2 oz copper phase pads (`J1`) with rosin flux.],
    [Using a `3.2 mm` chisel tip at `380 °C`, solder each lead *flat and parallel* to its pad in strict *`U / V / W`* order so the finished joint sits `≤ 1.8 mm` proud of the board with smooth, concave fillets and zero protruding strands.],
    [Bond the *diametrically magnetized* `Ø6 × 2.5 mm` (`N35SH` or `SmCo`) encoder magnet squarely into the non-magnetic shaft carrier pocket (`< 0.2 mm` radial runout; ferrous steel directly touching the magnet face distorts the field).],
    [Measure the stacked height from the magnet top face to the `U3` (`MT6835` TSSOP-16) package face using a depth micrometer or non-magnetic feeler gauge. Shim the shaft hub so the working air gap sits strictly within *`0.5 – 1.5 mm`* (`1.0 mm` nominal, `90–105 mT` parallel flux).],
  ),
  check: [Zero solder spikes above `1.8 mm` on `U / V / W`; tug test passes on all 3 leads; magnet air gap measures `0.5–1.5 mm` across a full `360°` shaft rotation with `< 0.2 mm` wobble.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    // Flush low-profile solder fillet clearing aluminum rear cover
    line((-2.4, 0.82), (2.4, 0.82), stroke: 0.8pt + c-label)
    content((1.45, 0.98), text(font: mono, size: 5pt, fill: c-label)[ALUMINUM COVER])
    rect((-2.2, -0.55), (2.2, -0.25), fill: c-raised, stroke: 0.7pt + c-text)
    bezier((-0.95, -0.25), (0.95, -0.25), (-0.45, 0.22), (0.45, 0.22), stroke: 0.9pt + c-ok)
    line((-0.85, -0.05), (0.85, -0.05), stroke: 2.0pt + c-ok)
    dim-line((-1.45, 0.15), (-1.45, 0.82), "≥ 2 mm", offset: (-0.55, 0))
    content((0.0, -0.88), text(font: mono, size: s-xs, fill: c-label)[Short flush fillet · Clears cover])
  }),
  [Form low-profile concave `U / V / W` joints flush to the pads with `≥ 2.0 mm` clearance below the rear aluminum cover.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    // Tall solder spike touching cover!
    line((-2.4, 0.82), (2.4, 0.82), stroke: 0.8pt + c-fault)
    rect((-2.2, -0.55), (2.2, -0.25), fill: c-raised, stroke: 0.7pt + c-text)
    line((-0.75, -0.25), (0.0, 0.82), (0.75, -0.25), close: true, fill: c-fault, stroke: 0.8pt + c-fault)
    circle((0.0, 0.82), radius: 0.18, fill: none, stroke: 0.8pt + c-fault)
    content((0.0, -0.88), text(font: mono, size: s-xs, fill: c-fault)[Tall spike shorts phase to cap!])
  }),
  [Never leave vertical wire stubs or tall icicle solder peaks (hard phase-to-ground shorts are *not survivable*).],
)

#pagebreak()

= Daisy-Chain Bus, SWD Flash & Open-Shaft FOC Calibration

Verify polarity at the harness plug, bring Torc up on a `1.0 A` limited bench supply, program the required `BOOT0` option bytes over SWD, and calibrate the unloaded motor axis.

#build-step(
  3,
  "Daisy-Chain CAN-FD + 48 V Connectors, SWD Flash & Open-Shaft Calibration",
  time: "25 min",
  difficulty: 3,
  parts: ("J4/J5 XT30(2+2)", "SWD Probe", "USB-C Cable (J6)"),
  tools: ("48 V / 1 A PSU", "Multimeter", "ST-LINK"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.3, 2.4, step: 0.9)

    // Left: XT30(2+2) polarity & RobStride CAN_H / CAN_L pinout map
    rect((-6.55, -1.55), (-1.85, 1.65), fill: c-surface, stroke: 0.8pt + c-text)
    content((-4.20, 1.32), text(font: mono-sb, size: 6pt, fill: c-text)[XT30(2+2) PINOUT])
    // Power + (farthest from signals) and - (adjacent to signals) — neutral/fault so BENCH PSU is the page's ONE flame!
    circle((-5.60, 0.15), radius: 0.42, fill: c-raised, stroke: 0.85pt + c-fault)
    content((-5.60, 0.15), text(font: mono-sb, size: 8pt, fill: c-fault)[+])
    circle((-4.30, 0.15), radius: 0.42, fill: c-bg, stroke: 0.85pt + c-text)
    content((-4.30, 0.15), text(font: mono-sb, size: 8pt, fill: c-text)[−])
    // Two signal pins on right (CAN_H nearer mating face)
    circle((-3.20, 0.42), radius: 0.18, fill: c-info, stroke: none)
    circle((-3.20, -0.18), radius: 0.18, fill: c-label, stroke: none)
    content((-2.90, 0.42), anchor: "west", text(font: mono-m, size: 5.5pt, fill: c-info)[CAN_H])
    content((-2.90, -0.18), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[CAN_L])
    content((-4.20, -1.05), text(font: mono, size: 5.2pt, fill: c-label)[VERIFY +/− W/ METER \ NEVER TRUST CHAMFER])

    // Right: Daisy-chain + SWD + Open-Shaft Calibration Flow
    // Bench supply 48V / 1.0A (THE PAGE'S ONE FLAME!) -> Torc #1 -> Torc #2
    rect((-0.95, 0.45), (1.35, 1.55), fill: c-surface, stroke: 0.9pt + c-sel)
    content((0.20, 1.15), text(font: mono-sb, size: 5.8pt, fill: c-sel)[BENCH PSU])
    content((0.20, 0.72), text(font: mono, size: 5.5pt, fill: c-text)[48 V · 1.0 A MAX])

    rect((2.15, 0.45), (4.45, 1.55), fill: c-raised, stroke: 0.85pt + c-text)
    content((3.30, 1.15), text(font: mono-sb, size: 6pt, fill: c-text)[TORC NODE])
    content((3.30, 0.72), text(font: mono, size: 5.5pt, fill: c-ok)[OPEN SHAFT])

    rect((5.15, 0.45), (6.85, 1.55), fill: c-surface, stroke: (paint: c-line-hi, thickness: 0.7pt, dash: "dashed"))
    content((6.00, 1.00), text(font: mono, size: 5.2pt, fill: c-label)[NEXT \ DAISY \ 120 Ω])

    line((1.35, 1.00), (2.15, 1.00), stroke: 1.1pt + c-text, mark: (end: ">", fill: c-text, size: 0.16))
    line((4.45, 1.00), (5.15, 1.00), stroke: 0.9pt + c-info, mark: (end: ">", fill: c-info, size: 0.14))

    // SWD + USB-C links from below
    rect((0.65, -1.65), (3.15, -0.65), fill: c-surface, stroke: 0.75pt + c-info)
    content((1.90, -0.98), text(font: mono-m, size: 5.5pt, fill: c-info)[SWD · PA13/PA14])
    content((1.90, -1.38), text(font: mono, size: 5.2pt, fill: c-label)[nSWBOOT0=0 nBOOT0=1])
    line((2.55, -0.65), (2.95, 0.45), stroke: 0.85pt + c-info, mark: (end: ">", fill: c-info, size: 0.14))

    rect((3.65, -1.65), (6.65, -0.65), fill: c-surface, stroke: 0.75pt + c-ok)
    content((5.15, -0.98), text(font: mono-m, size: 5.5pt, fill: c-ok)[USB-C (J6) TELEMETRY])
    content((5.15, -1.38), text(font: mono, size: 5.2pt, fill: c-label)[POLE PAIRS · ZERO · LUT])
    line((4.25, -0.65), (3.75, 0.45), stroke: 0.85pt + c-ok, mark: (end: ">", fill: c-ok, size: 0.14))
  }),
  actions: (
    [*Verify plug polarity before mating:* With Torc unpowered, probe the mating `XT30(2+2)` cable plug with a meter against the moulded `+` and `−` marks (`+` is the power pin farthest from the two CAN pins; `CAN_H` is nearer the mating face). Never rely on the housing chamfer alone.],
    [*Current-limited first power-up:* Connect a bench supply set to *`48.0 V`, current limit `1.0 A max`* (`1.0 A` caps TVS dissipation to `~1 W` on an accidental reverse-polarity fault) with no mechanical load on the shaft. If the supply enters current limit immediately, switch off and re-check polarity.],
    [*Mandatory SWD option-byte programming:* Because `CAN_RX` shares `PB8/BOOT0` (held high by idle `TJA1051`), run the one-time SWD command below before flashing FOC firmware so the MCU boots from flash instead of ROM bootloader.],
    [*Open-shaft FOC calibration:* Connect over `USB-C` (`J6`), confirm `MT6835` SPI burst angle reads smoothly over `360°` (`0.00–360.00°`), run phase R/L measurement, pole-pair detection, electrical-zero offset, and `MT6835` non-linearity LUT calibration with the shaft spinning freely, then save parameters to flash.],
  ),
  check: [Idle supply current at `48 V` is `< 60 mA`; `MT6835` angle noise `< 0.05°` at rest; open-shaft velocity loop spins silently in both directions; unplugging CAN-FD drops the bridge to coast within `0.1 s`.],
)

#wide-spread(
```sh
# Mandatory one-time STM32G431 option-byte setup over SWD (prevents PB8/BOOT0 lock-in):
STM32_Programmer_CLI -c port=SWD -ob nSWBOOT0=0 nBOOT0=1
```
)
