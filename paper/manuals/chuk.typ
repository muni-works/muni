// Chuk — Lens-Style Tool & Neck Coupling Assembly Manual
// Grounded in mini/head/neck/chuk/{LATHE,LATCH,PINS}.md & web/shop/data/products/chuk.yaml

#import "lib/ikea.typ": *

#let chuk-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-8, 8, -4.5, 4.5, step: 1.0)

  // Exploded isometric stack of Chuk v3 lens mount:
  // Bottom: RobStride RS00 / Chest flange
  iso-drum((0, 0, -2.6), 2.3, 0.7, body-fill: c-surface, top-fill: c-bg, bore: 0.55, bolt-circle: 1.35, bolt-count: 6)

  // Middle: Chuk Arm/Chest Half (Ø60 x 10 black-anodized 7075 disc with 3 claws + pogo pockets + latch pin)
  iso-drum((0, 0, -0.5), 2.55, 0.95, body-fill: c-surface, top-fill: c-raised, bore: 0.75, bolt-circle: 1.35, bolt-count: 6)
  // 3 lens-mount bayonet claws around rim
  for ang in (30deg, 150deg, 270deg) {
    let cx = 2.15 * calc.cos(ang)
    let cy = 2.15 * calc.sin(ang)
    iso-block((cx - 0.32, cy - 0.32, 0.45), (0.64, 0.64, 0.22), top-fill: c-surface, stroke-col: c-text)
  }

  // ONE FLAME ON COVER: the active spring-loaded latch pin & 45° lock arc!
  let pin-bot = iso(1.75, -0.95, 0.45)
  let pin-top = iso(1.75, -0.95, 1.85)
  line(pin-bot, pin-top, stroke: (paint: c-sel, thickness: 1.6pt, dash: (3pt, 2pt)))
  circle(pin-bot, radius: 0.14, fill: c-sel, stroke: none)
  arc((0, 1.35), start: 205deg, stop: 325deg, radius: (2.6, 1.15), anchor: "origin", stroke: (paint: c-sel, thickness: 1.3pt), mark: (end: ">", fill: c-sel, size: 0.22))
  content((2.9, 1.75), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[+45° TWIST TO LOCK →])

  // Top: Ø48 x 5 Tool / Neck Plate hovering above
  iso-drum((0, 0, 2.1), 2.05, 0.45, body-fill: c-surface, top-fill: c-raised, bore: 0.6, bolt-circle: 1.45, bolt-count: 4)
})

#show: assembly-manual.with(
  sku: "MUNI-CHUK-V3",
  title: "Chuk",
  subtitle: "Lens-Style Quick-Release Coupling for Lymb Arms, Desk Bases & Skul Neck",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "IN DESIGN · VERIFY LATCH DOG-POINT & POGO HEIGHT BEFORE POWER"),
  readouts: (
    ("Arm Half", "Ø60 × 10 mm · 55 g"),
    ("Tool Plate", "Ø48 × 5 mm · 27 g"),
    ("Lock Angle", "+45° Bayonet"),
    ("Contacts", "Up to 10 × 2 A Pogo"),
    ("Build Time", "35 min"),
  ),
  cover-art: chuk-cover-art,
  safety-gate: (
    [*Engineering hold notice:* `chuk` lathe halves (`arm-rs00-lathe`, `arm-el05-lathe`, `arm-chest-lathe`) are pre-production designs. Measure the `M2.5 × 4` dog-point length (`1.25–1.50 mm`) and every pogo tip height (`0.60–1.10 mm`) before live use.],
    [*Zero threadlocker near the sliding button or latch pin.* A single wicked drop of Loctite 243 inside the Ø4 mm button bore will seize the release mechanism.],
    [*Check insulation on every pin* (`> 10 MΩ` to anodized 7075 body and adjacent nets) before connecting 48 V or head power.],
  ),
)

= Overview & Architecture

Chuk is the mechanical and electrical quick-release coupling shared across the Municipal Robotics line: at the wrist of every Lymb (`RS00` on Pro/Max, `EL05` on Mini), on the heavy steel Desk Base, and at the Skul neck joint on Rook Mini and Rook Full.

Unlike ring-nut changers, the lathe-turned v3 Chuk works like a camera lens mount. Three integral claws machine directly into one 7075-T6 disc (`Ø60 × 10 mm`). The mating tool or neck plate (`Ø48 × 5 mm`) drops into the 80° gaps between claws and twists `+45°` against internal leaf springs until a 17-4PH stainless latch pin clicks home. Ground makes first and enable mates last, keeping 48 V off until the lock pin seats.

#tools-strip((
  ("Hex Keys", "1.3 · 2.0 · 2.5 · 3.0 mm", "M2.5 dog-point stop screw, M3 RS00 bolts, M4 EL05/chest bolts"),
  ("Torque Driver", "0.4 – 3.0 N·m", "Calibrated bit driver for rotor & base mounting circles"),
  ("Soldering Iron", "350 °C · fine conical", "In-line wire joint to Mill-Max 0908-1 pogo tails"),
  ("Digital Calipers", "0.01 mm resolution", "Mandatory check on pogo tip protrusion (0.60–1.10 mm)"),
  ("Multimeter", "Ω / Continuity", "Pin-to-chassis and adjacent-pin open-circuit check"),
  ("Threadlocker", "Loctite 243 (Blue)", "Rotor bolts & stop screw threads ONLY — keep away from pin"),
))

#hardware-gauge-1to1((
  ("M2.5×4 Dog-Pt", 2.5, 4.0, "pin", 1),
  ("Latch Pin Ø5×7", 5.0, 7.0, "pin", 1),
  ("Button Ø4×7.7", 4.0, 7.7, "pin", 1),
  ("M3×8 SHCS (RS00)", 3.0, 8.0, "shcs", 6),
  ("M4×10 FHCS (EL05)", 4.0, 10.0, "fhcs", 6),
  ("M4×12 SHCS (Base)", 4.0, 12.0, "shcs", 6),
))

#parts-manifest((
  ("CHUK-ARM", "Arm / Chest / Base Half (RS00, EL05, or Chest)", "7075-T6 Black Anodized", 1, "Check pocket ledges & 3 bayonet claws for burrs"),
  ("CHUK-PLT", "Universal Tool / Neck Mating Plate (Ø48 × 5)", "7075-T6 + Gold Pad PCB", 1, "Fits Lymb Mini, Pro, Max & Desk Base"),
  ("LATCH-PIN", "Slotted Axial Latch Pin (Ø5.00 +0/-0.03 × 7.0)", "17-4PH Stainless", 1, "Smooth internal 60° cam slot, zero burrs"),
  ("LATCH-BTN", "60°-Slope Release Button (Ø4.00 +0/-0.05 × 7.7)", "17-4PH (DLC on black)", 1, "Round shank begins 2.6 mm behind blade tip"),
  ("SPR-D20470", "Compression Latch Spring (Ø2.25 × 8.0, 0.25 wire)", "ASRaymond D20470", 1, "Seats inside hollow tail of LATCH-PIN"),
  ("PIN-HLDR", "Twin Pogo Insulator Carrier (3.9 × 6.9 mm)", "Printed PETG or ASA", 5, "4 crush ribs; claw side printed flat on bed"),
  ("POGO-0908", "Spring Contact Pin (2 A cont / 3 A peak)", "Mill-Max 0908-1", 10, "Arm tools use subset; Skul neck uses all 10"),
))

#pagebreak()

= Latch Subassembly

Assemble and verify the mechanical latch in the bare anodized `CHUK-ARM` housing before installing any wires or pogo holders.

#build-step(
  1,
  "Insert Spring, Latch Pin & Cam Release Button",
  time: "10 min",
  difficulty: 2,
  parts: ("CHUK-ARM ×1", "LATCH-PIN ×1", "SPR-D20470 ×1", "LATCH-BTN ×1"),
  tools: ("Tweezers", "2.5 mm hex key (push rod)"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.3, 2.5, step: 0.9)

    // Cutaway cross-section view of Chuk latch bore (super clear IKEA orthographic section!)
    // Housing block
    rect((-3.6, -1.6), (3.0, 1.5), fill: c-surface, stroke: 0.8pt + c-text)
    // Vertical pin bore
    rect((-0.55, -0.9), (0.55, 1.5), fill: c-bg, stroke: 0.6pt + c-line-hi)
    // Horizontal side button bore
    rect((0.55, -0.35), (3.0, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    // Dog-point stop screw bore from bottom/motor face
    rect((1.55, -1.6), (2.05, -0.35), fill: c-bg, stroke: 0.6pt + c-line-hi)

    // Compression spring at bottom of pin bore
    for k in range(5) {
      let y0 = -0.82 + k * 0.18
      line((-0.32, y0), (0.32, y0 + 0.09), stroke: 0.7pt + c-label)
      line((0.32, y0 + 0.09), (-0.32, y0 + 0.18), stroke: 0.7pt + c-label)
    }

    // Slotted latch pin protruding 2.0 mm above rest face (y = 1.5 -> 2.1)
    rect((-0.46, 0.1), (0.46, 2.15), fill: c-raised, stroke: 0.8pt + c-text)
    // Pin's internal 60° cam window
    line((-0.15, 0.35), (0.46, 0.35), (0.46, 0.95), (-0.15, 0.65), close: true, fill: c-bg, stroke: 0.55pt + c-info)

    // Button sliding in from right (blade first, slope down!) — ONE FLAME arrow
    line((3.5, 0.05), (5.2, 0.05), stroke: none)
    line((3.35, -0.28), (4.65, -0.28), (4.65, 0.38), (3.75, 0.38), (3.35, -0.05), close: true, fill: c-raised, stroke: 0.8pt + c-text)
    motion-arrow((5.95, 0.05), (4.85, 0.05), flame: true, label: "SLIDE IN")

    // Protrusion dimension (2.0 mm)
    dim-line((-0.46, 1.5), (-0.46, 2.15), "2.0 mm", offset: (-0.85, 0))

    callout-tag((-2.15, 2.28), "1", from: (0.0, 2.0), text-label: "Pin Ø5×7", side: "left")
    callout-tag((-1.75, -0.45), "2", from: (-0.25, -0.45), text-label: "Spring D20470", side: "left")
    callout-tag((4.2, 1.15), "3", from: (4.0, 0.38), text-label: "60° slope DOWN", side: "right")

    // Magnifying detail loupe on M2.5 dog-point stop
    detail-loupe((1.8, -1.1), (-5.55, 0.15), 1.2, title: "Dog-Point Tip", () => {
      rect((-0.35, -0.85), (0.35, -0.1), fill: c-raised, stroke: 0.65pt + c-text)
      rect((-0.18, -0.1), (0.18, 0.55), fill: c-raised, stroke: 0.65pt + c-info)
      content((0, 0.82), text(font: mono-m, size: 5.5pt, fill: c-text)[Ø1.5 × 1.35])
    })
  }),
  actions: (
    [Seat spring `SPR-D20470` into the hollow base of `LATCH-PIN` and drop both into the axial pin bore with the *cam slot facing the radial button bore*.],
    [Depress `LATCH-PIN` flush with a clean hex key so its cam window aligns with the side hole.],
    [Insert `LATCH-BTN` *blade-first with the 60° slope facing down* until the button tip engages the pin's window and holds the pin captive.],
    [Thread the `M2.5 × 4` long dog-point screw in from the motor/back face until it lightly touches the button flat, then *back out 1/2 turn*. Apply a micro-touch of Loctite `243` to the outer screw head threads only.],
  ),
  check: [Locked: pin stands `1.64–2.36 mm` (nominal `2.00 mm`) proud of face. Pressed `1.44 mm` in: pin retracts `0.49 mm` *below* face and springs back crisply in any orientation. Stop screw is recessed below back face.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-1.8, -0.5), (1.8, 0.5), fill: c-bg, stroke: 0.6pt + c-line-hi)
    line((-0.9, -0.32), (1.1, -0.32), (1.1, 0.32), (-0.2, 0.32), (-0.9, -0.12), close: true, fill: c-raised, stroke: 0.75pt + c-ok)
    content((0.1, -0.82), text(font: mono, size: s-xs, fill: c-label)[60° slope DOWN · Dry bore])
  }),
  [Insert `LATCH-BTN` blade-first, slope down, completely dry (no grease or threadlocker in bore).],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-1.8, -0.5), (1.8, 0.5), fill: c-bg, stroke: 0.6pt + c-line-hi)
    line((-0.9, 0.32), (1.1, 0.32), (1.1, -0.32), (-0.2, -0.32), (-0.9, 0.12), close: true, fill: c-raised, stroke: 0.75pt + c-fault)
    circle((0.0, 0.0), radius: 0.18, fill: c-fault)
    content((0.1, -0.82), text(font: mono, size: s-xs, fill: c-fault)[Inverted slope or Loctite in bore])
  }),
  [Never invert the button slope (drives pin UP instead of retracting) or apply Loctite near the pin.],
)

#pagebreak()

= Contact Holders & Harness Seating

#build-step(
  2,
  "Solder Mill-Max 0908-1 Pins & Press Insulator Holders Home",
  time: "15 min",
  difficulty: 3,
  parts: ("PIN-HLDR ×1..5", "POGO-0908 ×2..10", "Silicone wire + heat-shrink"),
  tools: ("Soldering iron", "Flush cutters", "Calipers", "Multimeter"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.4, step: 0.9)

    // Isometric view of Chuk disc pocket + twin pogo holder dropping onto ledge
    iso-drum((0, 0, -0.9), 2.55, 0.95, body-fill: c-surface, top-fill: c-raised, bore: 0.85)

    // Highlighted pocket at front rim
    iso-block((1.15, -0.55, -0.15), (0.65, 0.85, 0.2), top-fill: c-bg, stroke-col: c-info)

    // Floating PETG/ASA twin pin holder + 2 pogo pins above pocket
    iso-block((1.18, -0.52, 0.95), (0.58, 0.78, 0.38), top-fill: c-raised, stroke-col: c-text)
    iso-drum((1.38, -0.30, 1.33), 0.11, 0.36, body-fill: c-info, top-fill: c-text)
    iso-drum((1.38, 0.02, 1.33), 0.11, 0.36, body-fill: c-info, top-fill: c-text)

    // Insertion arrow (the page's ONE flame)
    motion-arrow(iso(1.48, -0.14, 0.88), iso(1.48, -0.14, 0.18), flame: true, label: "PRESS TO LEDGE")

    callout-tag((-3.8, 1.45), "1", from: iso(1.38, -0.30, 1.55), text-label: "Mill-Max 0908-1 (tip +0.60..1.10 mm)", side: "left")
    callout-tag((-3.8, 0.45), "2", from: iso(1.18, -0.52, 1.12), text-label: "PETG/ASA holder (4 crush ribs)", side: "left")
    callout-tag((3.6, -0.5), "3", from: iso(1.45, -0.55, -0.05), text-label: "1.6 mm min surface creepage", side: "right")
  }),
  actions: (
    [Trim each `Mill-Max 0908-1` solder tail to `1.0 mm`. Solder wire straight in-line (`≤ 1.2 mm` OD across joint) *before* touching the plastic holder, then insulate with heat-shrink or conformal varnish.],
    [Feed the two wires down through `PIN-HLDR` from above until both brass pin flanges rest flat on the holder shelf.],
    [Thread the wires through the `3.4 × 6.4 mm` floor window in `CHUK-ARM` and press `PIN-HLDR` firmly onto the `2.9 mm` pocket ledge.],
    [Route wires into the rear circular channel and strain-relief tie immediately adjacent to each pocket so wire tension cannot tilt the pin.],
  ),
  check: [Measure every pogo tip with calipers: `0.60–1.10 mm` proud of the rest face (holder top sits `0.15 mm` recessed). Multimeter reads `OPEN (> 10 MΩ)` from every pin to aluminum body and between all pin pairs.],
)

= Mounting to Actuator, Base or Chest & Mating Test

#build-step(
  3,
  "Bolt Chuk to Wrist / Base & Verify +45° Bayonet Lock",
  time: "10 min",
  difficulty: 1,
  parts: ("Assembled CHUK-ARM", "CHUK-PLT ×1", "6× M3×8 (RS00) or 6× M4 (EL05/Base)"),
  tools: ("2.5 mm or 3.0 mm hex", "Torque driver"),
  torque: "1.2 N·m (M3) / 2.9 N·m (M4)",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.3, step: 0.9)

    // Left: mounting to J7 rotor
    iso-drum((-2.8, 0, -1.3), 1.85, 0.85, body-fill: c-surface, top-fill: c-bg, bore: 0.45, bolt-circle: 1.15, bolt-count: 6)
    iso-drum((-2.8, 0, 0.15), 2.15, 0.68, body-fill: c-surface, top-fill: c-raised, bore: 0.6, bolt-circle: 1.15, bolt-count: 6)
    for a in (30deg, 150deg, 270deg) {
      let bx = -2.8 + 1.15 * calc.cos(a)
      let by = 1.15 * calc.sin(a)
      iso-fastener((bx, by, 1.35), target-3d: (bx, by, 0.83), len: 0.34, hex-tool: a == 30deg)
    }
    content((-2.8, -3.05), text(font: mono-m, size: s-xs, fill: c-label)[A · TORQUE STAR PATTERN])

    // Right: mating tool plate +45 deg twist
    iso-drum((2.8, 0, -0.7), 2.15, 0.68, body-fill: c-surface, top-fill: c-raised, bore: 0.6)
    iso-drum((2.8, 0, 0.55), 1.75, 0.38, body-fill: c-surface, top-fill: c-raised, bore: 0.5)
    turn-arrow((2.8, 1.95), (1.85, 0.58), 205deg, 335deg, col: c-ok, label: "+45° CLICK")
    content((2.8, -3.05), text(font: mono-m, size: s-xs, fill: c-ok)[B · DROP IN GAPS · TWIST +45°])
  }),
  actions: (
    [*Lymb Pro / Max (`RS00` wrist):* Clock the harness notch at `180°`, verify `1.0 mm` axial clearance to the stationary `RS00` housing, and torque `6 × M3×8` SHCS on `Ø27 mm` in a star pattern to `1.2 N·m` with Loctite `243`.],
    [*Lymb Mini (`EL05` wrist):* Seat onto the three `Ø4 mm` rotor dowel pins (`Ø17.7 mm` circle) and torque `6 × M4×10` 90° countersunk screws on `Ø24 mm` to `2.5 N·m`.],
    [*Rook Neck (`Skul`):* Mount rotated `180°` so the `3.4 mm` hex-key release pinhole faces the *rear* (`3 mm` below the neck seam); install the stop screw in the opposite hole.],
    [*Mating test (power off):* Align `CHUK-PLT`'s three lugs into the 80° claw windows, press flat against the leaf springs, and twist `+45°` until `LATCH-PIN` snaps audibly into the lock hole. Depress the side button (or `2.5 mm` hex key on Rook's rear neck pinhole) and twist `−45°` to release.],
  ),
  check: [Zero rock or axial play when locked; tool cannot rotate past `+45°` stop wall or back out without pressing release; enable pad breaks first when unlatching.],
)
