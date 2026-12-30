// Gryp & Gryp Mini — Coaxial Parallel Gripper Assembly Manual
// Grounded in shared/hand/{README,GRYP-LOOK,gryp-chuk-plate}.md, shared/hand/numbers3.txt,
// full/hand/{ASSEMBLY,BOM}.md, mini/hand/{ASSEMBLY,BOM}.md & web/shop/data/products/gryp*.yaml

#import "lib/ikea.typ": *

#let gryp-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-8, 8, -5.0, 4.6, step: 1.0)

  // Top: Ø48 x 7 mm gryp-chuk-plate hovering above top disc
  iso-drum((0, 0, 2.55), 1.65, 0.35, body-fill: c-surface, top-fill: c-raised, bore: 0.42, bolt-circle: 1.15, bolt-count: 4)

  // Coaxial EduLite 05 actuator inside Ø64 wrist column
  iso-drum((0, 0, 0.15), 1.55, 1.55, body-fill: c-surface, top-fill: c-raised, bore: 0.38, bolt-circle: 1.05, bolt-count: 4)
  // Two 6061 heat-sink spines flanking motor
  iso-block((-1.85, -0.35, -0.45), (0.28, 0.72, 2.1), top-fill: c-raised, stroke-col: c-text)
  iso-block((1.55, -0.35, -0.45), (0.28, 0.72, 2.1), top-fill: c-raised, stroke-col: c-text)

  // Crossbar housing (motor plate + twin racks + 20T pinion + bottom plate)
  iso-block((-2.35, -1.05, -1.45), (4.7, 2.1, 0.85), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
  // Central 20T pinion gear silhouette visible in cutaway
  iso-drum((0, 0, -1.25), 0.62, 0.45, body-fill: c-bg, top-fill: c-surface, stroke-col: c-info)

  // Left & Right PA12 jaws + compliant amber TPU pads descending below crossbar
  iso-block((-1.9, -0.45, -3.25), (0.55, 0.9, 1.75), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
  iso-block((1.35, -0.45, -3.25), (0.55, 0.9, 1.75), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)

  // ONE FLAME ON COVER: parallel symmetric jaw stroke arrows + amber pad highlight!
  let l-in = iso(-1.32, 0, -2.55)
  let r-in = iso(1.32, 0, -2.55)
  line(iso(-1.33, -0.35, -3.15), iso(-1.33, -0.35, -1.95), stroke: 2.2pt + c-sel)
  line(iso(1.33, -0.35, -3.15), iso(1.33, -0.35, -1.95), stroke: 2.2pt + c-sel)
  line(l-in, r-in, stroke: 1.3pt + c-sel, mark: (start: "<", end: ">", fill: c-sel, size: 0.18))
  content((0.0, -4.85), text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[0 – 100 MM (GRYP) · 0 – 60 MM (MINI)])
})

#show: assembly-manual.with(
  sku: "MUNI-GRYP",
  title: "Gryp & Gryp Mini",
  subtitle: "Coaxial Parallel Grippers for Lymb Pro, Lymb Max & Lymb Mini",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "IN DESIGN · MEASURE REAL EL05 PINS & RACK PITCH BEFORE CUTTING"),
  readouts: (
    ("Opening", "100 mm / 60 mm"),
    ("Mass (w/ Chuk)", "591 g / 434 g"),
    ("Actuator", "RobStride EL05"),
    ("Drive", "m1 20T / 16T Pinion"),
    ("Build Time", "~60 min"),
  ),
  cover-art: gryp-cover-art,
  safety-gate: (
    [*No power during assembly or tool swap.* Rev-1 arms keep `48 V` live on wrist contacts whenever the arm port is on. Always switch the arm port OFF, wait for CAN silence + `10 s`, and verify `< 12 V` before twisting Gryp onto Lymb.],
    [*Backdrivable mechanism — does not hold without power.* Gryp holds objects via `EL05` stall current; loss of `48 V` or E-stop releases grip immediately.],
    [*Hard-anodized `6061` racks only.* Do not substitute `POM` racks: they fail in tooth bending (`62–97 MPa`) under the `EL05`'s `6 N·m` peak torque.],
    [*Gryp Mini plate bolts must be cut to `9.0 mm`.* Full-length `M3×10` flat heads protrude through the `2 mm` top disc and drive `0.7 mm` into the `EL05` rear housing.],
  ),
)

= Overview & Size Comparison

Direction D ("Wrist") stands the `RobStride EduLite 05` (`EL05`) actuator vertically on the tool axis inside a round `Ø64 mm` column that continues Lymb's wrist seamlessly. A steel module-1 pinion on the tool axis drives two opposing hard-anodized `6061` racks tucked inside a low crossbar, with `POM-C` guide bars, a `688ZZ` tail bearing, black-anodized heat-sink spines, and compliant amber `TPU 95A` grip pads.

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      caps(fill: c-text)[Gryp vs. Gryp Mini Specification Matrix (Direction D · Chuk v3)],
      caps[Same Ø48 × 7 mm Chuk Plate],
    )
    #v(0.55em)
    #table(
      columns: (1.2fr, 1fr, 1fr),
      [*Parameter*], [*Gryp (Lymb Pro / Max)*], [*Gryp Mini (Lymb Mini)*],
      [Opening / Stroke], [0–100 mm (50 mm / side)], [0–60 mm (30 mm / side)],
      [Mass (incl. `chuk` plate)], [591 g (601 g w/ 7 mm plate)], [434 g (444 g w/ 7 mm plate)],
      [Payload Left on Arm], [Pro `0.41 kg` · Max `2.41 kg` (arm limit)], [Mini `0.17 kg`],
      [Envelope (Column / Bar / Len)], [Ø64 · 145 × 60 · 141 mm to tip], [Ø64 · 104 × 57 · 123 mm to tip],
      [Pinion & Twin Racks], [m1 `20T` steel · `10×10×72` 6061], [m1 `16T` steel · `8×8×48` 6061],
      [Spines & Column Sleeve], [Flat `3.175` 6061 + `2.5"` tube sleeve], [Bent `2.032` 5052 + proud `Ø57` deck],
      [Palm Camera], [12×12 UVC module slot (optional)], [None (no camera on Mini)],
    )
  ],
)

#tools-strip((
  ("Hex Keys", "1.5 – 3.0 mm metric", "M2/M2.5 rack carriers, M3 stack bolts, M4 low-head hub bolts"),
  ("Press & Punch", "Ø1.5 / Ø2.0 mm", "Press Ø8 h6 shaft into hub & drive pinion spring pin"),
  ("Loctite Suite", "222/243/641/648/406", "Rack M2.5, hub M4, 688ZZ, pinion shaft, TPU-to-PA12 pads"),
  ("Digital Calipers", "0.01 mm resolution", "Check POM bar height (+0/−0.02), shim stack & 9.0 mm bolts"),
  ("Soldering Iron", "350 °C · fine tip", "Upward-exit XT30(2+2) wires & 4-wire Chuk contact ring"),
  ("Torque & CAN", "0.3–2.5 N·m · 1M", "Fastener torque & mandatory stall/velocity firmware caps"),
))

#hardware-gauge-1to1((
  ("M4×6 Low-Hd (Hub)", 4.0, 6.0, "shcs", 6),
  ("M2.5×16 FHCS (Rack)", 2.5, 16.0, "fhcs", 4),
  ("M3×8 FHCS (Spines)", 3.0, 8.0, "fhcs", 4),
  ("M3×10 FHCS (Chuk)", 3.0, 10.0, "fhcs", 4),
  ("M3×14 FHCS (EL05)", 3.0, 14.0, "fhcs", 4),
  ("M3×25 SHCS (Shell)", 3.0, 25.0, "shcs", 4),
))

#pagebreak()

#parts-manifest((
  ("EL05-ACT", "RobStride EduLite 05 Actuator (Ø46 × 44 mm, 242 g)", "9:1 · 6 N·m peak", 1, "Clock connector at 217°; verify 3× Ø4 pins"),
  ("HUB-PINION", "Turned Ø32×6 Hub + Ø8 h6 Shaft + Steel m1 20T/16T Pinion", "6061 + Steel + Spring pin", 1, "Ream 3× Ø4 E8 holes true to Ø8 press bore"),
  ("RACK-SET", "Twin Module-1 Racks (10×10×72 / 8×8×48) + 6061 Carriers", "Hard-anodized 6061", 2, "End-tapped 2× M2.5×8 deep; zero burrs"),
  ("GUIDE-STACK", "Bottom & Motor Plates + 2× POM-C Bars + 688ZZ Bearing", "6061 + POM-C + 8×16×5", 1, "POM height 10.40 / 8.40 (+0/−0.02 mm)"),
  ("HEAT-SPINES", "2× Spines + 2.5 mm Gap Pads + Top Disc (+ Sleeve on Gryp)", "6061 / 5052 + 3 W/mK pad", 1, "DIN 988 shim stack 1.20 (Gryp) / 1.14 (Mini)"),
  ("JAWS-SHELL", "PA12 Shell Halves (a/b), Blades, PA12 Jaws & Amber TPU Pads", "PA12 MJF + TPU 95A", 1, "2× Ø3×8 crossbar dowels; Loctite 770 + 406"),
  ("GRYP-CHUK", "Universal Chuk v3 Tool Plate (Ø48 × 7.0 mm) + Pad PCB Ring", "7075-T6 + Gold PCB", 1, "2.35 mm lugs; NEVER use obsolete 5 mm plate"),
))

#v(0.5em)

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      caps(fill: c-text)[Critical Clearances, Shims & Cut-Bolt Reference (Gryp vs. Mini)],
      caps[Check Before Final Torque],
    )
    #v(0.55em)
    #table(
      columns: (1.2fr, 1.1fr, 1.1fr),
      [*Feature*], [*Gryp (Pro / Max)*], [*Gryp Mini (Mini)*],
      [POM-C Backing Bar Height], [`10.40 +0/−0.02 mm`], [`8.40 +0/−0.02 mm`],
      [Rack Running Clearance], [`0.2 mm` Z · `0.3 mm` Y], [`0.2 mm` Z · `0.3 mm` Y],
      [Top Disc DIN 988 Shims], [`1.20 mm` nominal stack], [`1.14 mm` nominal stack],
      [Chuk Plate Mounting Bolts], [`4× M3×10` FHCS (full length)], [`4× M3×10` *cut to `9.0 mm`!*],
      [Firmware Stall / Speed Cap], [Continuous `~0.64–0.91 N·m` · `≤ 60 °C`], [Peak `≤ 3.8 N·m` · Cont. `~0.47–0.67 N·m`],
    )
  ],
)

#pagebreak()

= Coaxial Drive & Rack-and-Pinion Stack

Complete all secondary machining operations (end-tapped hard-anodized racks, reamed `Ø4 E8` hub pin bores, precision-height `POM-C` bars, and chamfered `Ø8 h6` shaft) before starting Step 1.

#build-step(
  1,
  "Press Hub Shaft, Pin 20T/16T Pinion & Seat EduLite 05",
  time: "15 min",
  difficulty: 2,
  parts: ("EL05-ACT", "Ø32×6 Hub", "Ø8 Shaft", "20T/16T Pinion", "M4×6 Low-Hd", "4× Standoffs", "Motor Plate"),
  tools: ("Press & punch", "2/2.5 mm hex"),
  torque: "1.8 / 0.9 N·m",
  loctite: "243/648",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.2, 2.3, step: 0.9)

    // Left: Exploded coaxial stack (EL05 upside-down output -> Hub -> Shaft -> Pinion)
    iso-drum((-1.55, 1.55, 0.75), 1.3, 1.15, body-fill: c-surface, top-fill: c-raised, bolt-circle: 0.85, bolt-count: 4)
    // Hub disc hovering below output face
    iso-drum((-1.55, 1.55, -0.4), 0.92, 0.34, body-fill: c-raised, top-fill: c-surface, bore: 0.24, bolt-circle: 0.62, bolt-count: 6)
    // Ø8 shaft + 20T pinion
    iso-drum((-1.55, 1.55, -1.6), 0.54, 0.45, body-fill: c-raised, top-fill: c-surface, bore: 0.22, stroke-col: c-info)
    // Exploded center axis
    explode-line((-1.55, 1.55, 0.75), (-1.55, 1.55, -1.8), col: c-info)

    // ONE FLAME ON PAGE: EL05 clocking callout (connector at 217°) — cleanly clear of drum edge!
    motion-arrow((-0.45, 1.85), (-1.45, 1.45), flame: true)
    content((-0.35, 1.92), anchor: "west", text(font: mono-m, size: 5.5pt, fill: c-sel)[PLUG AT 217°])

    // Right: Orthogonal bottom view of EL05 output 3-pin datum + 6x M4 circle
    circle((3.65, 0.15), radius: 1.65, fill: c-surface, stroke: 0.8pt + c-text)
    circle((3.65, 0.15), radius: 1.0, fill: none, stroke: (paint: c-line-hi, thickness: 0.5pt, dash: "dashed"))
    for ang in (30deg, 150deg, 270deg) {
      let px = 3.65 + 0.68 * calc.cos(ang)
      let py = 0.15 + 0.68 * calc.sin(ang)
      circle((px, py), radius: 0.14, fill: c-info, stroke: 0.5pt + c-text)
    }
    for i in range(6) {
      let a = i * 60deg
      let bx = 3.65 + 1.0 * calc.cos(a)
      let by = 0.15 + 1.0 * calc.sin(a)
      circle((bx, by), radius: 0.11, fill: c-bg, stroke: 0.6pt + c-text)
    }
    content((3.65, -1.85), text(font: mono-m, size: 5.5pt, fill: c-text)[3× Ø4 E8 PINS CENTER HUB (Ø17.7)])

    callout-tag((-5.25, 1.3), "1", from: iso(-1.55, 1.55, 1.3), text-label: "EduLite 05 (+37°)", side: "left")
    callout-tag((-5.25, -0.35), "2", from: iso(-1.55, 1.55, -0.2), text-label: "Ø32×6 Hub (M4×6)", side: "left")
    callout-tag((-5.25, -1.55), "3", from: iso(-1.55, 1.55, -1.4), text-label: "20T/16T + Spring Pin", side: "left")
  }),
  actions: (
    [*Press the `Ø8 h6` shaft* (`24.0 mm` Gryp / `20.8 mm` Mini) into the hub from below so its upper end sits `1.5 mm` below the hub's flat top. Slide the steel pinion onto the shaft (`0.2 mm` clear of bottom plate), bond with Loctite `648`, cross-drill, and drive the `Ø2×16` (`Ø1.5×12` Mini) spring pin.],
    [*Clock `EduLite 05` at `+37°`* so its `XT30(2+2)` connector faces `217°` (placing the four rear `M3` holes cleanly at `0° / 90° / 180° / 270°`).],
    [*Seat the hub onto the `EL05`'s three `Ø4 mm` output pins* (`Ø17.7 ± 0.02`, flat face, no spigot). Torque `6× M4×6` low-head `12.9` screws (`3×` on Mini) with Loctite `243`—verify `2.1–2.7 mm` engagement into the `3.0 mm` blind rotor holes.],
    [*Fit the `4× Ø7×7` standoffs* and motor plate below `EL05`: torque `4× M3×14` FHCS flush on the rack-side underside (`59.5° + 90°k` on Gryp), or `2× M3×12` FHCS at `14.5° / 194.5°` on Mini (remaining pair installs through the bottom plate in Step 2).],
  ),
  check: [Pinion rotates true with zero wobble; `M3` flat heads sit completely flush on the motor plate underside so racks cannot scrape them.],
)

#pagebreak()

#build-step(
  2,
  "Seat 688ZZ Bearing, Index Twin Racks & Close Guide Stack",
  time: "20 min",
  difficulty: 3,
  parts: ("Bottom plate", "688ZZ", "2× Racks + Carriers", "2× POM Bars", "2× Spines", "M2.5 / M3"),
  tools: ("1.5 / 2.0 mm hex", "Feeler"),
  torque: "0.6 / 0.9 N·m",
  loctite: "641/222",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.2, 2.3, step: 0.9)

    // Top-down orthographic plan view of rack-and-pinion guide stack
    rect((-3.9, -1.75), (3.9, 1.75), fill: c-surface, stroke: 0.8pt + c-text)
    rect((-3.7, 1.2), (3.7, 1.62), fill: c-raised, stroke: 0.7pt + c-info)
    rect((-3.7, -1.62), (3.7, -1.2), fill: c-raised, stroke: 0.7pt + c-info)
    rect((-3.15, 0.56), (2.25, 1.08), fill: c-bg, stroke: 0.8pt + c-text)
    rect((-2.25, -1.08), (3.15, -0.56), fill: c-bg, stroke: 0.8pt + c-text)
    for k in range(13) {
      let tx = -2.05 + k * 0.34
      line((tx, 0.56), (tx, 0.42), stroke: 0.55pt + c-text)
      line((tx, -0.56), (tx, -0.42), stroke: 0.55pt + c-text)
    }
    circle((0, 0), radius: 0.5, fill: c-raised, stroke: 0.85pt + c-info)
    circle((0, 0), radius: 0.2, fill: c-bg, stroke: 0.6pt + c-text)

    rect((-3.6, 0.56), (-3.15, 1.08), fill: c-raised, stroke: 0.75pt + c-ok)
    rect((3.15, -1.08), (3.6, -0.56), fill: c-raised, stroke: 0.75pt + c-ok)

    // ONE FLAME ON PAGE: opposing symmetric travel arrows (label centered cleanly inside upper rack!)
    motion-arrow((0.25, 0.82), (1.85, 0.82), flame: true)
    content((1.95, 0.12), anchor: "west", text(font: mono-m, size: 5.4pt, fill: c-sel)[OPEN →])
    line((-0.25, -0.82), (-1.85, -0.82), stroke: 1.3pt + c-text, mark: (end: ">", fill: c-text, size: 0.18))

    callout-tag((-4.95, 1.42), "1", from: (-3.4, 1.42), text-label: "POM-C Bar (0.3 y)", side: "left")
    callout-tag((-4.95, 0.05), "2", from: (-3.35, 0.82), text-label: "Carrier + Blade", side: "left")
    callout-tag((4.95, 1.05), "3", from: (0.42, 0.32), text-label: "688ZZ (+0.1)", side: "right")
    callout-tag((4.95, -0.88), "4", from: (2.6, -0.82), text-label: "6061 Rack", side: "right")
  }),
  actions: (
    [*Retain `688ZZ` (`8×16×5`)* in the bottom plate bore with Loctite `641` so its top face sits `0.1 mm` proud of the plate top.],
    [*Build both finger carriers:* lay each blade ear on the inner end of its hard-anodized `6061` rack, place the carrier behind it, torque `2× M2.5×16` `10.9` FHCS (Loctite `222`) axially into the rack, and secure `2× M2.5×8` (`M2×8` Mini) from the blade side into the carrier.],
    [*Index & close the rack stack:* lay both `POM-C` backing bars on the bottom plate, drop both racks in with their blades protruding down through the plate slots and both jaws symmetrically at the closed zero mark, and lower the `EL05`/pinion subassembly so the `Ø8` shaft seats smoothly into `688ZZ`.],
    [*Lock spines & frame:* stick `2.5 mm` thermal gap pads (`3 W/mK`) on both sides of the `EL05` can and drop each spine onto the motor plate tab. On *Gryp*, torque `4× M3×8` FHCS flush through spines into the tapped `POM` bars. On *Gryp Mini*, clamp bent `5052` feet, match-drill `Ø2.9`, fasten `2× M2.5×14`, and add the two `M3×25` through-bolts at `59.5°/239.5°`.],
  ),
  check: [Racks glide effortlessly across the entire stroke (`0–100 mm` / `0–60 mm`) with `0.2 mm` z and `0.3 mm` y clearance, zero binding, and both blades meet the centerline simultaneously at `0 mm`.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.65), (2.2, 0.65), fill: c-bg, stroke: 0.55pt + c-line-hi)
    rect((-1.6, 0.22), (0.6, 0.5), fill: c-raised, stroke: 0.7pt + c-ok)
    rect((-0.6, -0.5), (1.6, -0.22), fill: c-raised, stroke: 0.7pt + c-ok)
    circle((0, 0), radius: 0.2, fill: c-surface, stroke: 0.7pt + c-ok)
    content((0, -0.96), text(font: mono, size: s-xs, fill: c-label)[Symmetric zero index · 6061 hard-anodized])
  }),
  [Index both `6061` hard-anodized racks symmetrically at closed zero before closing the motor plate.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.65), (2.2, 0.65), fill: c-bg, stroke: 0.55pt + c-line-hi)
    rect((-1.9, 0.22), (0.3, 0.5), fill: c-raised, stroke: 0.7pt + c-fault)
    rect((-0.2, -0.5), (2.0, -0.22), fill: c-raised, stroke: 0.7pt + c-fault)
    circle((0, 0), radius: 0.2, fill: c-surface, stroke: 0.7pt + c-fault)
    content((0, -0.96), text(font: mono, size: s-xs, fill: c-fault)[Asymmetric 1-tooth offset or POM racks])
  }),
  [Never offset one rack by a tooth (jaws close off-center) or substitute `POM` racks (tooth failure under `6 N·m` peak).],
)

#pagebreak()

= TPU Finger Pads, Shell & Chuk Tool Plate

#build-step(
  3,
  "Mount PA12 Jaws, Bond Amber TPU Pads & Close Wrist Shell",
  time: "15 min",
  difficulty: 1,
  parts: ("2× Jaws & TPU Pads", "shell_a/b + Dowels", "M3×25 / M2.5×22", "Sleeve + Top Disc + Shims"),
  tools: ("2/2.5 mm hex", "406+770", "Iron"),
  torque: "0.8 N·m",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.1, 2.2, step: 0.9)

    // Left: Jaw + blade + hidden low-head screws + bonded TPU pad
    rect((-5.5, -1.3), (-4.1, 1.3), fill: c-surface, stroke: 0.75pt + c-text)
    rect((-4.1, -1.1), (-3.6, 1.1), fill: c-raised, stroke: 0.8pt + c-sel)
    circle((-4.25, 0.55), radius: 0.13, fill: c-bg, stroke: 0.65pt + c-info)
    circle((-4.25, -0.55), radius: 0.13, fill: c-bg, stroke: 0.65pt + c-info)
    // ONE FLAME ON PAGE: TPU pad bonding arrow
    motion-arrow((-2.45, 0.0), (-3.45, 0.0), flame: true, label: "770 + 406", label-anchor: "south")
    content((-4.8, -1.72), text(font: mono-m, size: 5.5pt, fill: c-text)[A · SCREWS UNDER PAD])

    // Right: Column sleeve, top disc shims & upward XT30 exit (centered at x = 1.65 so callouts at 4.15 clear completely!)
    iso-drum((0.95, -0.95, -1.15), 1.35, 1.48, body-fill: c-surface, top-fill: c-raised, bore: 0.5)
    iso-drum((0.95, -0.95, 0.85), 1.25, 0.24, body-fill: c-raised, top-fill: c-surface, bore: 0.42, bolt-circle: 0.85, bolt-count: 3)
    explode-line((0.95, -0.95, 0.85), (0.95, -0.95, 0.35), col: c-info)
    callout-tag((3.85, 1.35), "1", from: iso(0.95, -0.95, 1.05), text-label: "Top Disc (3× M3×10)", side: "right")
    callout-tag((3.85, 0.25), "2", from: iso(0.95, -0.95, 0.48), text-label: "Shims 1.20 / 1.14", side: "right")
    callout-tag((3.85, -0.95), "3", from: iso(0.95, -0.95, -0.45), text-label: "XT30 UP (2 mm clear)", side: "right")
  }),
  actions: (
    [*Mount jaws & compliant pads:* slide both `PA12` jaws over the aluminum blades and torque `2× M3×5` (`M2.5×5` Mini) low-head screws from the pad recess into each tapped blade. Wipe the pad seat and amber `TPU 95A` pad with Loctite `770` primer, then bond with Loctite `406`.],
    [*Wire `EL05` upward:* solder leads onto `XT30(2+2)-F` so wires exit *vertically upward* (`2 mm` radial clearance to the column wall—never straight out!), plug into `EL05`, and route up to the `160°` notch.],
    [*Close the split shell:* press `2× Ø3×8` dowels into `shell_a`'s crossbar-end bosses, close `shell_a` and `shell_b` around the frame, and torque `4× M3×25` (`M2.5×22` Mini) counterbored from below into the tapped motor plate.],
    [*Fit sleeve & shimmed top disc:* on *Gryp*, apply `1 mm` gap pads to spine outsides, slide the `2.5"` anodized sleeve onto the shell spigot, and seat the `1.6 mm` deck ring. Place `3×` `DIN 988` shim stacks (`1.20 mm` Gryp / `1.14 mm` Mini) on `EL05`'s rear face so the top disc rests flat without rocking, engage spine tabs in rim notches, and torque `3× M3×10` button heads at `0°/90°/270°`.],
  ),
  check: [Shell seam sits tight with zero visible screws above the crossbar underside; top disc does not rock on the shell/deck ring; `XT30` leads exit cleanly through the `180°` cable notch without pinching.],
)

#pagebreak()

#build-step(
  4,
  "Bolt 7.0 mm gryp-chuk-plate, Lock +45° & Set Firmware Limits",
  time: "15 min",
  difficulty: 2,
  parts: ("GRYP-CHUK (Ø48×7)", "Gold PCB Ring", "4× M3×10 (9.0 Mini)"),
  tools: ("2.0 mm hex", "Calipers", "CAN"),
  torque: "0.9 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.1, 2.3, step: 0.9)

    // Left: Section of 7.0 mm gryp-chuk-plate bolted onto top disc + 0.8 mm pad PCB covering screw heads
    rect((-6.2, -0.75), (-1.2, -0.25), fill: c-surface, stroke: 0.75pt + c-text)
    rect((-5.8, -0.25), (-1.6, 0.95), fill: c-raised, stroke: 0.8pt + c-text)
    rect((-5.4, 0.78), (-4.2, 0.95), fill: c-info, stroke: 0.5pt + c-text)
    rect((-3.2, 0.78), (-2.0, 0.95), fill: c-info, stroke: 0.5pt + c-text)
    line((-4.95, 0.76), (-4.65, 0.76), (-4.75, 0.56), (-4.75, -0.68), (-4.85, -0.68), (-4.85, 0.56), close: true, fill: c-bg, stroke: 0.6pt + c-text)
    line((-2.75, 0.76), (-2.45, 0.76), (-2.55, 0.56), (-2.55, -0.68), (-2.65, -0.68), (-2.65, 0.56), close: true, fill: c-bg, stroke: 0.6pt + c-text)
    line((-6.2, -1.05), (-1.2, -1.05), stroke: (paint: c-warn, thickness: 0.75pt, dash: "dashed"))
    content((-3.7, -1.35), text(font: mono-m, size: 5.4pt, fill: c-warn)[EL05 BACK (MINI: 0.3 MM CLEAR AT 9.0 MM)])
    dim-line((-5.8, -0.25), (-5.8, 0.95), "7.0 mm", offset: (-0.75, 0))

    // Right: +45° bayonet twist lock onto Lymb wrist Chuk
    iso-drum((2.35, -2.35, 0.45), 1.4, 0.42, body-fill: c-surface, top-fill: c-raised, bore: 0.4)
    iso-drum((2.35, -2.35, -0.9), 1.22, 0.9, body-fill: c-surface, top-fill: c-raised, bore: 0.35)
    // ONE FLAME ON PAGE: +45° twist-to-lock arc (label cleanly above top drum!)
    turn-arrow((4.08, 0.05), (1.72, 0.5), 205deg, 335deg, col: c-sel)
    content((4.08, 2.02), text(font: mono-m, size: 5.6pt, fill: c-sel)[+45° TWIST TO LOCK])
    content((4.08, -1.9), text(font: mono-m, size: 5.4pt, fill: c-ok)[4 WIRES ONLY: 90° GND · 150° 48V · 210° CAN])
  }),
  actions: (
    [*Verify screw length before bolting `GRYP-CHUK`:* use `4× M3×10` FHCS on *Gryp*, and *`4× M3×10` trimmed to `9.0 mm` overall on Gryp Mini* (`0.3 mm` clear of `EL05`'s back). Torque crosswise at `r 17.5` (`40°/−30°/±140°`) into the tapped top disc (`0.9 N·m`, Loctite `243`).],
    [*Solder the 4-wire contact ring* (`90°` inside GND, `90°` outside EN tied to GND, `150°` inside `48 V`, `210°` CANH/CANL; leave `150°` outside, `270°`, and `330°` *strictly unwired*) and seat the `0.8 mm` PCB ring flush into its pocket over the screw heads.],
    [*Twist-lock onto Lymb (power OFF):* align the `60°` keying lug into the wrist `Chuk` window, press flat against the leaf springs, and twist `+45°` until the latch clicks. Turn jaws by hand `0` to full open before energizing.],
    [*CAN ID & stall-limit commissioning:* power Bus B (`1 Mbit/s` Classic CAN), assign the gripper's unique tool CAN ID, zero-home on closed jaws, and write mandatory firmware caps: *Gryp Mini* peak torque `≤ 3.8 N·m`, jaw velocity cap `≤ 120 mm/s` (unloaded `450 mm/s` slams stops), and thermal cutback at `60 °C` metal temperature (`~0.64–0.91 N·m` continuous stall on Gryp, `~0.47–0.67 N·m` on Mini).],
  ),
  check: [Zero resistance from `EN` to `GND`; `> 10 MΩ` from `48 V` to `7075` body; jaws track commanded width `0–100 mm` (`0–60 mm` Mini) cleanly and stop smoothly on a soft `40 mm` test block without overheating.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.6), (2.2, 0.6), fill: c-bg, stroke: 0.55pt + c-line-hi)
    rect((-1.4, -0.15), (1.4, 0.35), fill: c-raised, stroke: 0.65pt + c-ok)
    line((0, 0.35), (0, -0.32), stroke: 1.5pt + c-ok)
    line((-1.4, -0.46), (1.4, -0.46), stroke: (paint: c-label, thickness: 0.6pt, dash: "dashed"))
    content((0, -0.9), text(font: mono, size: s-xs, fill: c-label)[Mini: 9.0 mm cut bolt · 0.3 mm clear])
  }),
  [On *Gryp Mini*, measure every `M3×10` cut to `9.0 mm` overall so it engages the full `2 mm` disc without touching `EL05`.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.6), (2.2, 0.6), fill: c-bg, stroke: 0.55pt + c-line-hi)
    rect((-1.4, -0.15), (1.4, 0.35), fill: c-raised, stroke: 0.65pt + c-fault)
    line((0, 0.35), (0, -0.56), stroke: 1.5pt + c-fault)
    line((-1.4, -0.46), (1.4, -0.46), stroke: (paint: c-fault, thickness: 0.8pt))
    content((0, -0.9), text(font: mono, size: s-xs, fill: c-fault)[10 mm hits motor · 8 mm < 2 mm thread])
  }),
  [Never install an uncut `M3×10` on Mini (jacks against `EL05` back!) or an `M3×8` on the `7 mm` plate (`< 2 mm` thread).],
)
