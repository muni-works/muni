// Rook Full — 1.82 m, 68 kg, 31-DoF Full-Size Humanoid Assembly & Commissioning Manual
// Grounded in full/{SIZE,BOM,WIRELESS,README}.md, full/arm/{README,PARTS,WIRES}.md,
// full/leg/README.md, full/head/README.md, electronics/nerv-pro/README.md, DECISIONS.md, and PRE_SESSION.md.

#import "lib/ikea.typ": *

// ---- Cover Art: Exploded Isometric Full-Size Humanoid Blueprint (STRICTLY ONE c-sel flame) ----
#let rook-full-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.2, 7.2, -4.4, 4.3, step: 0.9)

  // Vertical centerline datum
  line((0, -4.1), (0, 4.1), stroke: (paint: c-line-hi, thickness: 0.45pt, dash: (2.5pt, 2.5pt)))

  // Height reference bar on left (1.82 m full-size revision)
  dim-line((-5.5, -3.75), (-5.5, 3.70), "1.82 m", offset: (-0.45, 0))

  // ---- FEET WITH WIRELESS COIL POCKET, FLAT-SHEET SHINS & DUAL-RS04 KNEES ----
  for s in (-1, 1) {
    let lx = s * 1.18
    iso-block((lx - 0.56, -0.40, -3.62), (1.12, 1.65, 0.30), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    circle(iso(lx, 0.35, -3.32), radius: (0.42, 0.24), fill: none, stroke: (paint: c-info, thickness: 0.55pt, dash: (2pt, 1.5pt)))
    iso-block((lx - 0.28, -0.22, -2.95), (0.56, 0.46, 1.55), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    line(iso(lx - 0.36, 0.22, -3.30), iso(lx - 0.42, 0.22, -2.00), stroke: 0.75pt + c-text)
    line(iso(lx + 0.36, 0.22, -3.30), iso(lx + 0.42, 0.22, -2.00), stroke: 0.75pt + c-text)
    iso-drum((lx, 0.0, -1.35), 0.52, 0.42, body-fill: c-surface, top-fill: c-raised, bore: 0.16)
    iso-drum((lx, 0.0, -0.90), 0.34, 1.05, body-fill: c-surface, top-fill: c-raised, bore: 0.12)
    iso-drum((lx, 0.0, 0.20), 0.50, 0.38, body-fill: c-surface, top-fill: c-raised, bore: 0.18)
  }

  // ---- 5" PELVIS TUBE + RS03 WAIST TURN + DUAL-RS04 WAIST LEAN RODS ----
  iso-block((-1.45, -0.45, 0.55), (2.90, 0.90, 0.54), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
  iso-drum((0, 0, 1.12), 0.66, 0.34, body-fill: c-surface, top-fill: c-raised, bore: 0.22, bolt-circle: 0.46, bolt-count: 6)
  line(iso(-0.46, -0.35, 1.45), iso(-0.62, -0.35, 1.96), stroke: 1.0pt + c-text)
  line(iso(0.46, -0.35, 1.45), iso(0.62, -0.35, 1.96), stroke: 1.0pt + c-text)

  // ---- FLAT-PLATE 7075 CHEST + 12S 1.73 kWh PACK + NERV PRO ----
  iso-block((-1.25, -0.62, 1.88), (2.50, 1.24, 1.38), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, hidden: true)
  iso-block((-0.62, -0.34, 2.02), (1.24, 0.68, 0.96), top-fill: c-bg, right-fill: c-bg, left-fill: c-bg, stroke-col: c-info, stroke-w: 0.55pt)
  iso-block((-0.72, -0.48, 3.04), (1.44, 0.96, 0.14), top-fill: c-surface, stroke-col: c-text, stroke-w: 0.7pt)

  // ---- EXPLODED 7-DoF FLAT-7075 ARMS + CALM 2-DoF WRIST + CHUK ----
  for s in (-1, 1) {
    let ax = s * 2.52
    explode-line((s * 1.25, 0, 2.80), (ax - s * 0.48, 0, 2.80), col: c-line-hi)
    iso-drum((ax, 0, 2.62), 0.46, 0.34, body-fill: c-surface, top-fill: c-raised, bore: 0.14)
    iso-block((ax - 0.22, -0.20, 1.40), (0.44, 0.40, 1.18), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((ax, 0, 1.18), 0.38, 0.28, body-fill: c-surface, top-fill: c-raised)
    iso-block((ax - 0.18, -0.17, 0.12), (0.36, 0.34, 1.02), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((ax, 0, -0.16), 0.28, 0.20, body-fill: c-surface, top-fill: c-raised)
    iso-drum((ax, 0, -0.44), 0.30, 0.16, body-fill: c-surface, top-fill: c-info, bore: 0.10)
  }

  // ---- EXPLODED 180° ROTATED NECK CHUK + 160x188x216 FULL HEAD ----
  explode-line((0, 0, 3.26), (0, 0, 3.74), col: c-info)
  iso-drum((0, 0, 3.28), 0.48, 0.20, body-fill: c-surface, top-fill: c-raised, bore: 0.16)
  iso-block((-0.72, -0.66, 3.78), (1.44, 1.32, 0.90), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
  circle(iso(-0.28, -0.68, 4.24), radius: 0.10, fill: c-bg, stroke: 0.65pt + c-info)
  circle(iso(0.28, -0.68, 4.24), radius: 0.10, fill: c-bg, stroke: 0.65pt + c-info)

  // ---- STRICTLY ONE c-sel FLAME ON COVER: Dual-RS04 Waist Lean & 5-Bus Spine ----
  let f-top = iso(0, -0.60, 1.88)
  let f-bot = iso(0, -0.60, 1.48)
  line(f-top, f-bot, stroke: (paint: c-sel, thickness: 1.5pt), mark: (end: ">", fill: c-sel, size: 0.20))
  circle(iso(0, 0, 1.62), radius: (0.94, 0.50), fill: none, stroke: (paint: c-sel, thickness: 0.85pt, dash: (3pt, 2pt)))
  line((0.94, 1.62), (3.40, 1.62), stroke: (paint: c-sel, thickness: 0.65pt, dash: (2pt, 2pt)))
  content((3.52, 1.62), anchor: "west", text(font: mono-m, size: 5.8pt, fill: c-sel, tracking: 0.06em)[3-DoF WAIST · NERV PRO])

  // Clean monochrome subsystem tags (clear of right arm)
  content((3.52, 3.82), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[HEAD · 180° CHUK · IMX219-120])
  content((3.52, 2.75), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[CHEST · 12S 1.73 kWh · XT60E-F])
  content((3.52, 0.35), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[7-DoF ARMS · CALM WRIST · CHUK])
  content((3.52, -1.75), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[DUAL-RS04 KNEES · FOOT-RX COIL])
})

#show: assembly-manual.with(
  sku: "MUNI-ROOK-FULL",
  title: "Rook Full",
  subtitle: "1.82 m · 68 kg · 31-DoF Full-Size Humanoid Assembly & Commissioning Manual",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "IN DESIGN · PRE-SESSION CHECKS REQUIRED"),
  readouts: (
    ("Height", "1.82 m"),
    ("Mass", "68 kg (63–74)"),
    ("DoF / Motors", "31 DoF · 33"),
    ("Bus / Pack", "12S 1.73 kWh · 5-Bus"),
    ("Est. Build Time", "26 hrs"),
  ),
  cover-art: rook-full-cover-art,
  safety-gate: (
    [*Engineering hold notice:* `Rook Full` metal, `nerv pro`, and wireless coil bays are pre-production designs (`1.82 m` full-size revision, superseding the early `1.70 m` layout). Measure real RobStride thread depths, `M6` rod-end necks, `GE 6 FW` tilt data sheets, and `XT90(2+2)` CAN pinout before cutting or powering.],
    [*High-energy 12S pack & 160 A bus:* `1.73 kWh` (`50.4 V`, `80 A` bolted MIDI fuse, `160 A` breaker) delivers lethal fault energy. Keep the battery unplugged and external cut-off open throughout Steps 01–07; install *only* a recessed female `XT60E-F` on the live charge port.],
    [*Overhead hoist & software limits:* Hips, knees, and waist turn (`±45°`) have no metal stops—verify software torque and position limits are written and read back before enabling any joint. Keep `≥ 1.5 m` clear (`2.5 m` with payload).],
    [*Active thigh cooling & rain rule:* Keep waist and hip cover seams clear for Orion `OD6025-48HBIP68` fan airflow; switch thigh fans OFF in rain to avoid drawing water through upper seams.],
  ),
)

= Overview & Bench Preparation

Rook Full scales the Rook Mini silhouette into a full-size `1.82 m`, `~68 kg` (`63–74 kg` target) humanoid with `31` degrees of freedom driven by `33` RobStride motors (`12× RS04`, `5× RS03`, `8× RS06`, `6× RS00`, plus `2× RS05` in the neck; each knee pairs two `RS04` motors on a single axis for `240 N·m` peak). The structure relies on flat laser-cut `7075-T651` plates, milled blocks, and `6061` stock tubes—zero folded structural aluminum—paired with `61816-2RS` external hip/waist bearings and `5 × 0.2 mm` spring-steel drive flexures. Inside the chest sits a `12S` `1.73 kWh` battery (`96 × 21700` cells) and the 6-layer `nerv pro` power and 5-bus CAN board.

#tools-strip((
  ("Hex Keys & Torx", "1.3 · 2 · 2.5 · 3 · 4 · 5 mm", "2.5 mm hex key also releases rear 3.4 mm neck chuk pinhole"),
  ("Torque Drivers", "0.4 – 10 N·m (M2.5–M8)", "Calibrated bit driver for 12.9 motor bolts & 90° countersinks"),
  ("Calipers & Pin Gauge", "0.01 mm resolution", "Mandatory check on M6 rod-end neck (≤ 10 mm from ≥ 9 mm)"),
  ("Meter & Bench Supply", "Ω / Diode · Current-Limited", "Beep XT90(2+2) CAN pins, diode-check MOSFETs & chassis > 10 MΩ"),
  ("Thermal & Sealing", "Paste + Gel + Foam", "Thin paste on hip/lean faces; soft gel on pelvis/knee; 20 mm foam"),
  ("Crimping & Finishing", "XT90 / DuraClik + Sandpaper", "Shrink tube on XT90 (no Amass rear cap); sand 0.2–0.9 mm cover steps"),
))

#hardware-gauge-1to1((
  ("M3×8 FHCS", 3.0, 8.0, "fhcs", 60),
  ("M3×10 FHCS", 3.0, 10.0, "fhcs", 16),
  ("M3×12 FHCS/SHCS", 3.0, 12.0, "fhcs", 36),
  ("M3×16 Plastic", 3.0, 16.0, "shcs", 14),
  ("M4×12 FHCS", 4.0, 12.0, "fhcs", 20),
  ("M4×16 SHCS 12.9", 4.0, 16.0, "shcs", 32),
  ("M5×16 FHCS", 5.0, 16.0, "fhcs", 24),
  ("Ø4×14 Hard Pin", 4.0, 14.0, "pin", 4),
  ("Ø4×30 Hard Pin", 4.0, 30.0, "pin", 2),
))

#pagebreak()

== Parts Manifest & Actuator Schedule

Before starting Step 01, assign every motor's CAN ID on a current-limited bench supply, verify each `61816-2RS` bearing states `≥ 13.3 kN` static load, and measure your bought `M6` waist rod-end necks and `GE 6 FW` ankle bearings against their clearance limits.

#parts-manifest((
  ("FL-PELV", "5\"×1/8\" 6061 Pelvis Tube, 4× Rings, 2× Hip Arms/Brkts", "6061 / 7075 Milled", 10, "3 mm hip-arm fillet in 1.5 mm groove; glue bearing inner rings"),
  ("FL-BRG", "61816-2RS Ball Bearings (80 × 100 × 10) + Drive Sheets", "≥ 13.3 kN · 0.2 Spring Stl", 42, "7× bearings (6 hip, 1 waist); 35× 0.2 mm sheets (RS04 holes in 3s)"),
  ("FL-WAIS", "Waist Saddles, Holder, Keeper, Hub, Cross, Yoke, Rods", "7075 / 42CrMo4 / 9 mm Stl", 16, "Measure M6 rod-end neck ≤ 10 mm at ≥ 9 mm before crank install"),
  ("FL-THGH", "Thigh Heads, 3.5\" Tubes, Fork Blocks, 3.2 mm Side Plates", "7075 / 6061 Tube", 14, "Fit Orion OD6025-48HBIP68 + TPU holder from top before head"),
  ("FL-SHIN", "112 mm Knee Tubes, 4 mm Plates, Shin Blocks, 4 mm Sheets", "6061 / 7075 Flat Sheet", 16, "10× headless M2.5 per knee end; 12× inner countersunk M4 on block"),
  ("FL-ANKL", "S700MC Flat Rods (7/6 mm), Cranks, Pins, GE 6 & GE 6 FW", "S700MC / 7075 / 42CrMo4", 24, "Bend rods OUTWARD past shin sheets; verify GE 6 FW 21° tilt"),
  ("FL-FOOT", "7 mm Foot Plates, 9 mm Pads, Blocks, Cross, 14×59.2 Pin", "7075 / 42CrMo4 / TPU", 16, "112 × 9 mm foot-rx coil pocket; 6 mm ribbed TPU sole (6× M4)"),
  ("FL-CHST", "Flat Bolted Chest Frame (28 pcs) + 6× Hardened Ø4 Pins", "7075 / 6061 + Ø4 m6", 34, "Zero bent plates; 4× Ø4×14 + 2× Ø4×30 shear pins on beam"),
  ("FL-ARMS", "Flat-7075 Arms: Brackets, Plates, Elbow Box, Angles a1–a4", "7075-T651 (1.05 kg/arm)", 34, "All 90° cones; calm wrist a3/a4 + Chuk lock (4.6 mm btn hole)"),
  ("FL-HEAD", "180° Chest Chuk + 160×188×216 Head + 2× IMX219-120", "7075 / PETG / Orin Nano", 1, "Rear 3.4 mm pinhole (2.5 mm hex); 37-hole rear air duct"),
  ("FL-NERV", "nerv pro (110 × 100 × 31, 6L 1 oz) + 80 A MIDI + 4× Brake", "6L PCB + Brass M5 Spcr", 1, "3 mm thermal pad to 4 mm plate; J8 Molex DuraClik fan plug"),
  ("FL-PACK", "12S 1.73 kWh Pack (140×124×227) + Rear Female XT60E-F", "96× 21700 + XT60E-F", 1, "Bolted to 6061 rails (4× M4); external 50.4 V charger only"),
  ("FL-COVR", "Hermite-Lofted PETG/ASA Covers + Stretch Waist Sleeve", "PETG/ASA + Stretch Fab.", 1, "1.8 mm wall; ≥ 100% axial stretch sleeve; keep intake seams open"),
))

#v(0.5em)
#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #caps(fill: c-text)[Rook Full Actuator & 5-Bus CAN Schedule (31 DoF · 33 Joint Motors)]
    #v(0.4em)
    #table(
      columns: (auto, auto, 1.5fr, auto, auto),
      [*Motor*], [*Qty*], [*Joint Locations*], [*nerv pro Bus*], [*Peak / Cont. Torque*],
      [RS04], [×12], [Hips (×6), Dual-Coaxial Knees (×4), Waist Lean (×2)], [Bus 1, 2 & 5], [120 / 29–40 N·m (240 knee)],
      [RS03], [×5], [Waist Turn (×1), Shoulders J1–J2 (×4)], [Bus 3, 4 & 5], [60 / 13–20 N·m],
      [RS06], [×8], [Ankles (×4), Upper-Arm Turn & Elbows (×4)], [Bus 1–4], [36 / 8–11 N·m],
      [RS00], [×6], [Forearm Turn (×2), Calm 2-DoF Wrists (×4)], [Bus 3 & 4], [14 / 3.6–5 N·m],
      [RS05], [×2], [Full Head Neck Turn & Nod (current limit 0.9 / 1.3 A)], [Head USB-CAN], [5.5 N·m (cap 0.60 / 0.86)],
    )
  ],
)

#pagebreak()

= Pelvis, Waist Yaw & Dual-RS04 Lean Linkage

Build the `5" × 1/8"` `6061` pelvis tube, `RS03` waist yaw bearing carrier, `42CrMo4` waist cross, and dual-`RS04` `9 mm` steel lean linkage. *Measure bought M6 rod-end necks before installing cranks.*

#build-step(
  1,
  "Assemble Pelvis, Waist Yaw & Dual-RS04 Lean Rods",
  time: "2.5 hrs",
  difficulty: 3,
  parts: ("Pelvis Tube", "61816-2RS ×3", "RS03 + 2×RS04", "Cross", "9 mm Rods", "M6 Ends"),
  tools: ("2–4 mm hex", "Calipers", "Paste"),
  torque: "M2.5 8.8 keeper",
  loctite: "243 (upper rod)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.3, step: 0.9)

    // Pelvis tube + waist motor holder + 61816-2RS + stop plate + yoke + dual RS04
    iso-block((-2.35, -0.70, -1.95), (4.20, 1.40, 0.85), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((-0.25, 0, -0.92), 0.96, 0.50, body-fill: c-surface, top-fill: c-raised, bore: 0.56)
    iso-drum((-0.25, 0, -0.25), 0.90, 0.22, body-fill: c-info, top-fill: c-bg, bore: 0.66)
    iso-block((-0.95, -0.45, 0.14), (1.40, 0.90, 0.24), top-fill: c-raised, stroke-col: c-text)
    iso-block((-0.60, -0.32, 0.40), (0.70, 0.64, 0.78), top-fill: c-surface, stroke-col: c-text)
    iso-drum((-1.65, -0.18, 0.96), 0.58, 0.40, body-fill: c-surface, top-fill: c-raised, bore: 0.16)
    iso-drum((1.15, -0.18, 0.96), 0.58, 0.40, body-fill: c-surface, top-fill: c-raised, bore: 0.16)

    // Twin 9 mm steel lean rods + cranks — ONE FLAME on page!
    line(iso(-1.55, -0.70, 1.05), iso(-0.88, -0.60, 0.24), stroke: 1.35pt + c-text)
    line(iso(1.05, -0.70, 1.05), iso(0.38, -0.60, 0.24), stroke: 1.35pt + c-text)
    circle(iso(1.05, -0.70, 1.05), radius: 0.13, fill: c-bg, stroke: 0.9pt + c-sel)
    motion-arrow((1.85, 1.78), (1.60, 1.18), flame: true, label: "MEASURE NECK FIRST")

    // Magnifying detail loupe on bought M6 rod-end neck rule (cleanly positioned right!)
    detail-loupe(iso(1.05, -0.70, 1.05), (4.85, 0.10), 1.32, title: "M6 Rod-End Neck", () => {
      circle((0, 0.45), radius: 0.34, fill: c-raised, stroke: 0.75pt + c-text)
      circle((0, 0.45), radius: 0.14, fill: c-bg, stroke: 0.55pt + c-info)
      rect((-0.22, -0.45), (0.22, 0.12), fill: c-surface, stroke: 0.65pt + c-text)
      line((-0.80, 0.45), (-0.48, 0.45), stroke: 0.45pt + c-label)
      line((-0.80, -0.18), (-0.26, -0.18), stroke: 0.45pt + c-label)
      line((-0.68, 0.45), (-0.68, -0.18), stroke: 0.6pt + c-info, mark: (start: "|", end: "|", size: 0.1))
      content((0.0, -0.76), text(font: mono-m, size: 5.0pt, fill: c-ok)[≥ 9 mm to Ø10])
    })

    callout-tag((-2.85, 1.52), "1", from: iso(-1.65, -0.18, 1.25), text-label: "2× RS04 rear on 6 mm plates", side: "left")
    callout-tag((-2.85, 0.35), "2", from: iso(-0.95, -0.45, 0.25), text-label: "10 mm stop (30°/15°/±20°)", side: "left")
    callout-tag((-2.85, -1.05), "3", from: iso(-0.25, 0, -0.15), text-label: "61816-2RS + 5× 0.2 sheets", side: "left")
  }),
  actions: (
    [*Pelvis Tube & Hip-Pitch Bearings:* Apply thin thermal paste between hip-pitch `RS04` faces and turned `6061` bearing rings in the `5" × 1/8"` pelvis tube (keep bottom `40 × 24 mm` air slot open). Glue each `61816-2RS` (`≥ 13.3 kN`) inner ring to its hub and stack `5 × 0.2 mm` spring-steel drive sheets (9 inner holes in threes for `RS04`, spacer below, washer above).],
    [*Waist Yaw (`RS03`):* Mount curved saddles on pelvis tube (`0.15 mm` draw air behind fingers) and bolt motor holder carrying `RS03` + `61816-2RS`. Secure stainless bearing keeper with `8 × M2.5` class `8.8` (`33°/78°/123°/168°` each side—none in front; hub horns clear by `0.7 mm`).],
    [*Cross, Yoke & Dual `RS04` Lean Motors:* Press `4 × 10×12×10` sleeves in hub and yoke (`18.4 mm` block / `28 mm` foot on `10 mm` stop plate) and join via `42CrMo4` waist cross (`Ø10` pins). Apply paste and mount both `RS04` lean motors by their rear rings onto `6 mm` 7075 chest plates (outputs outward, plugs away from rods).],
    [*9 mm Steel Lean Rods & Cranks:* *Measure every bought M6 rod-end neck first:* diameter may reach `10 mm` *only from `≥ 9 mm` off ball center* (`10 mm` at `8 mm` hits crank!). Set `9 mm` steel rods to `111.6 mm` c-to-c: glue *upper* M6 thread (no room for nut), fit locknut on *lower* end + stepped steel washer (`17°` swivel), and bolt `62.1 mm` cranks to `RS04` outputs.],
  ),
  check: [Sweep full lean oval (`30°` fwd, `15°` back, `±20°` side; `21°+14°` corners) by hand: stop plate meets hub posts at `99–105%` with `≥ 0.8 mm` rod-to-motor and `≥ 0.15 mm` neck-to-crank air. Waist turns freely (`±45°` software limit).],
)

#safety-callout("warn", "Mandatory Pre-Crank Check on Bought M6 Rod Ends", [
  Over the full waist lean oval, a `10 mm` rod-end neck clears the crank by only `0.15 mm` (`0.60 mm` to hub). Measure your real M6 rod ends before finalizing crank machining or installation; substitute slim-neck rod ends if the neck reaches `10 mm` closer than `9 mm` from ball center.
])

#pagebreak()

= 6-DoF Legs, Flat Push-Rod Ankle & Thigh Cooling

Rook Full uses a *Pitch → Turn → Roll* hip order, dual-`RS04` coaxial knees, outward-bent flat `S700MC` ankle push-rods, a `10 mm` knee wire notch with fine-strand rolling loops, and Orion `48 V` thigh cooling fans.

#build-step(
  2,
  "Assemble 6-DoF Legs, Ankle Rods, Knee Loop & Fan",
  time: "3.5 hrs",
  difficulty: 3,
  parts: ("Hip Arm", "3.5\" Tube + Fan", "Knee Tube", "4 mm Shins", "S700MC Rods", "GE 6 FW"),
  tools: ("2–4 mm hex", "Gel/Paste", "20 mm foam"),
  torque: "6× M4 · 10× M2.5",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Left: Thigh tube cutaway with Orion OD6025-48HBIP68 fan blowing DOWN + 20 mm foam ring
    rect((-6.90, -1.85), (-3.10, 1.95), fill: c-surface, stroke: 0.65pt + c-text)
    content((-5.00, 1.68), text(font: mono-sb, size: 5.5pt, fill: c-text)[THIGH TUBE + FAN])
    rect((-5.95, -1.28), (-4.05, 1.28), fill: c-bg, stroke: 0.75pt + c-text)
    rect((-6.35, -0.32), (-5.95, 0.42), fill: c-raised, stroke: 0.5pt + c-info)
    rect((-4.05, -0.32), (-3.65, 0.42), fill: c-raised, stroke: 0.5pt + c-info)
    rect((-5.82, -0.28), (-4.18, 0.38), fill: c-raised, stroke: 0.75pt + c-info)
    content((-5.00, 0.05), text(font: mono-m, size: 4.9pt, fill: c-info)[OD6025-48V])
    motion-arrow((-5.00, 1.10), (-5.00, 0.46), flame: false)
    motion-arrow((-5.00, -0.38), (-5.00, -1.12), flame: false, label: "3 L/s")
    content((-5.00, -1.58), text(font: mono, size: 4.9pt, fill: c-label)[20 mm foam · 2× 34×9 slots])

    // Center: Dual-RS04 Knee Tube + 10 mm wire notch + Hairpin rolling loop (ONE FLAME!)
    circle((0.0, 0.15), radius: 1.42, fill: c-surface, stroke: 0.8pt + c-text)
    circle((0.0, 0.15), radius: 0.80, fill: c-bg, stroke: 0.6pt + c-line-hi)
    content((0.0, 0.15), text(font: mono-m, size: 5.3pt, fill: c-text)[2× RS04])
    arc((0.0, 0.15), start: -35deg, stop: 195deg, radius: 1.14, anchor: "origin", stroke: (paint: c-sel, thickness: 1.35pt))
    rect((-1.52, -0.78), (-1.08, -0.36), fill: c-bg, stroke: 0.75pt + c-sel)
    motion-arrow((-1.30, -0.78), (-1.30, -1.58), flame: true)
    content((-1.02, -1.48), anchor: "west", text(font: mono-m, size: 5.2pt, fill: c-sel)[10 mm NOTCH])
    content((0.0, 1.88), text(font: mono-sb, size: 5.5pt, fill: c-text)[KNEE LOOP (R ≥ 10 mm)])
    content((0.35, -1.88), text(font: mono, size: 4.9pt, fill: c-label)[0.05 mm AWG 20 · 3 mm room])

    // Right: Flat 4 mm shin sheets + outward-bent S700MC rods + GE 6 FW wide lower bearing
    rect((3.10, -1.85), (6.90, 1.95), fill: c-surface, stroke: 0.65pt + c-text)
    content((5.00, 1.68), text(font: mono-sb, size: 5.5pt, fill: c-text)[SHIN & ANKLE RODS])
    rect((4.25, -1.18), (4.48, 1.22), fill: c-raised, stroke: 0.7pt + c-text)
    rect((5.52, -1.18), (5.75, 1.22), fill: c-raised, stroke: 0.7pt + c-text)
    line((4.15, 0.90), (3.85, 0.42), (3.85, -1.08), stroke: 1.35pt + c-ok)
    line((5.85, 0.52), (6.15, 0.08), (6.15, -1.08), stroke: 1.35pt + c-ok)
    circle((3.85, -1.08), radius: 0.17, fill: c-bg, stroke: 0.8pt + c-info)
    circle((6.15, -1.08), radius: 0.17, fill: c-bg, stroke: 0.8pt + c-info)
    content((5.00, -1.55), text(font: mono-m, size: 5.0pt, fill: c-info)[GE 6 FW (6×16×9 · 21°)])
  }),
  actions: (
    [*Hip Stack (`Pitch → Turn → Roll`):* Bolt milled 7075 hip arms (`3 mm` corner fillet in `1.5 mm` groove) to hip-pitch, then mount hip-turn `RS04` above hip-roll `RS04` with `61816-2RS` bearings & `5 × 0.2 mm` drive sheets. Apply thin paste on motor faces; fit `56 × 33 mm` soft thermal gel pads front/rear on pelvis tube.],
    [*Thigh Fan & Dual-`RS04` Knee:* Press Orion `OD6025-48HBIP68` (`48 V`, `5.3 W`) in TPU holder into `3.5"` thigh tube (`z = 602–632`, blowing *down*) from above *before* thigh head. Route wires in `2 × 34×9 mm` slots, plug spare area with foam, and glue `20 mm` foam air-seal ring around tube. Mount both `RS04` knee motors in `112 mm` knee tube (`10 ×` headless `M2.5`/end into `4 mm` plates), bolt `3.2 mm` side plates (`6` flush screws/side), and lay `90 × 160 mm` gel over knee tube top.],
    [*Shin & Outward Flat Rods:* Bolt shin block to knee tube (`12 ×` inner `90°` countersunk M4) and fit flat `4 mm` 7075 shin sheets + lower `96 mm` box. Mount `2 × RS06` ankle motors (`6` of `8` screws) with `19 mm` cranks. Press `GE 6` above and *`GE 6 FW` (`6 × 16 × 9`, `21°` tilt)* below in `7 mm` (`259 mm`) & `6 mm` (`169 mm`) `S700MC` flat rods (upper rod lower eye `1°` milled), bent *outward* outside sheets.],
    [*Knee Notch & Rolling Loop:* Feed `2 ×` parallel `AWG 20` fine-strand (`0.05 mm`, `≤ 1.5 mm` OD) pairs + CAN flat through the `10 mm` low-front knee-tube notch (`3 mm` side room) into the `r = 35–63 mm` hairpin loop (`10–13 mm` bend radius).],
  ),
  check: [Knee sweeps `0–110°` with `≥ 2 mm` metal-to-cover air and `≥ 10 mm` wire bend radius. Outward flat ankle rods clear shin sheets (`≥ 0.68 mm`) and screw heads (`≥ 3.4 mm`) across the coupled range.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.25, -0.45), (2.25, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    rect((-1.25, -0.38), (-1.08, 0.38), fill: c-raised, stroke: 0.6pt + c-text)
    rect((-0.42, -0.38), (-0.25, 0.38), fill: c-raised, stroke: 0.6pt + c-text)
    line((-1.32, 0.34), (-1.62, 0.05), (-1.62, -0.36), stroke: 1.3pt + c-ok)
    line((-0.18, 0.34), (0.12, 0.05), (0.12, -0.36), stroke: 1.3pt + c-ok)
    content((0.35, 0.08), anchor: "west", text(font: mono-m, size: 5.3pt, fill: c-ok)[OUTWARD BEND])
    content((0.35, -0.22), anchor: "west", text(font: mono, size: 4.8pt, fill: c-label)[GE 6 FW at foot])
  }),
  [Bend flat `S700MC` rods *outward* past `4 mm` shin sheets and use wide `GE 6 FW` (`21°`) at the foot.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.25, -0.45), (2.25, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    rect((-1.25, -0.38), (-1.08, 0.38), fill: c-raised, stroke: 0.6pt + c-text)
    rect((-0.42, -0.38), (-0.25, 0.38), fill: c-raised, stroke: 0.6pt + c-text)
    line((-1.32, 0.34), (-0.95, 0.05), (-0.95, -0.36), stroke: 1.3pt + c-fault)
    line((-0.18, 0.34), (-0.55, 0.05), (-0.55, -0.36), stroke: 1.3pt + c-fault)
    content((0.15, 0.08), anchor: "west", text(font: mono-m, size: 5.3pt, fill: c-fault)[INWARD CLASH])
    content((0.15, -0.22), anchor: "west", text(font: mono, size: 4.8pt, fill: c-fault)[GE 6 jams at 13°])
  }),
  [Never bend rods inward toward shin sheets or substitute standard `GE 6` (`13°` jam) in the `20.7°` lower eyes.],
)

#pagebreak()

= Foot Plate, `foot-rx` Wireless Coil & Soft Ankle Sleeve

Assemble each `1.40 kg` structural foot around the `112 × 9 mm` wireless charging coil pocket, route the dedicated DC coil lead up the front of the ankle, and finish with the ribbed `6 mm` TPU sole and squarer soft ankle sleeve.

#build-step(
  3,
  "Assemble Foot Plate, foot-rx Coil, TPU Sole & Sleeve",
  time: "1.5 hrs",
  difficulty: 2,
  parts: ("7 mm Foot Plate", "9 mm Pads", "Blocks + Cross", "foot-rx (112×8)", "TPU Sole & Sleeve"),
  tools: ("2.5–4 mm hex", "Multimeter"),
  torque: "M8 pins · 6× M4 sole",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Left: Orthographic side cutaway of foot + 112x9 mm wireless coil bay
    rect((-6.95, -1.88), (1.35, 1.98), fill: c-surface, stroke: 0.65pt + c-text)
    content((-2.80, 1.72), text(font: mono-sb, size: 5.6pt, fill: c-text)[FOOT SECTION · 112 × 9 mm WIRELESS COIL BAY])
    rect((-6.25, -0.25), (0.85, 0.12), fill: c-raised, stroke: 0.75pt + c-text)
    rect((-6.25, -0.82), (-4.60, -0.25), fill: c-raised, stroke: 0.75pt + c-text)
    rect((-0.55, -0.82), (0.85, -0.25), fill: c-raised, stroke: 0.75pt + c-text)
    // 112x9 coil stack: Al shield (1) + Ferrite UP (3) + Wire (2.5) + Cover (1.5)
    rect((-4.40, -0.35), (-0.75, -0.25), fill: c-edge, stroke: none)
    rect((-4.40, -0.56), (-0.75, -0.35), fill: c-label, stroke: 0.45pt + c-text)
    rect((-4.40, -0.76), (-0.75, -0.56), fill: c-sel, stroke: 0.5pt + c-sel)
    // 6 mm ribbed TPU sole below (3 mm skin under coil)
    rect((-6.25, -1.20), (0.85, -0.82), fill: c-bg, stroke: 0.7pt + c-info)
    // Blocks + ankle cross above foot plate
    rect((-4.50, 0.12), (-3.20, 0.85), fill: c-surface, stroke: 0.7pt + c-text)
    rect((-2.25, 0.12), (-0.95, 0.85), fill: c-surface, stroke: 0.7pt + c-text)
    circle((-2.72, 0.65), radius: 0.22, fill: c-raised, stroke: 0.7pt + c-info)
    line((-1.45, -0.25), (-1.45, 0.90), (-0.30, 1.25), stroke: 1.0pt + c-info)
    // ONE FLAME arrow cleanly positioned below sole
    motion-arrow((-2.60, -1.72), (-2.60, -0.86), flame: true)
    content((-2.35, -1.55), anchor: "west", text(font: mono-m, size: 5.2pt, fill: c-sel)[ZERO LOAD ON COIL])
    dim-line((-4.40, -0.82), (-0.75, -0.82), "112 mm", offset: (0, 2.22))

    // Right: Orthographic front/side profile of squarer soft TPU ankle sleeve & 2-pc shoe
    rect((1.65, -1.88), (6.95, 1.98), fill: c-surface, stroke: 0.65pt + c-text)
    content((4.30, 1.72), text(font: mono-sb, size: 5.6pt, fill: c-text)[SOFT ANKLE SLEEVE & SHOE])
    // Shin shell lower groove
    rect((3.35, 0.55), (5.25, 1.32), fill: c-raised, stroke: 0.75pt + c-text)
    content((4.30, 0.94), text(font: mono, size: 5.0pt, fill: c-text)[SHIN SHELL])
    // Squarer printed TPU soft sleeve (32 cm³) with bead in groove
    rect((3.45, -0.42), (5.15, 0.55), fill: c-bg, stroke: 0.8pt + c-info)
    content((4.30, 0.06), text(font: mono-m, size: 5.0pt, fill: c-info)[TPU SLEEVE\ (32 cm³)])
    // 2-piece shoe + 6 mm ribbed TPU sole
    rect((2.75, -1.18), (5.85, -0.48), fill: c-raised, stroke: 0.75pt + c-text)
    content((4.30, -0.83), text(font: mono, size: 5.0pt, fill: c-text)[2-PC SHOE · 2× M3])
    rect((2.75, -1.48), (5.85, -1.18), fill: c-bg, stroke: 0.65pt + c-info)
    content((4.30, -1.70), text(font: mono, size: 4.8pt, fill: c-label)[1.6 mm vent gap · 6× M4 TPU sole])
  }),
  actions: (
    [*Ankle Cross & Foot Frame:* Press flanged sleeves (`14/16 × 17` cross, `12/14 × 15/12` blocks). Bolt front/rear 7075 blocks and `9 mm` heel/toe pads onto `7 mm` foot plate (`275 × 123 mm` shoe). Capture `42CrMo4` cross inside shin sheets with `14 × 59.2 mm` hardened pin. Glue `42CrMo4` `M8` rod pins (`8°` down) into rear block and mate `GE 6 FW` rods.],
    [*`foot-rx` Wireless Coil Bay (`112 × 9 mm`):* Seat the `8 mm` flat `foot-rx` coil (`Ø110 mm`: `2.5 mm` wire → `3 mm` ferrite facing UP → `1 mm` aluminum top shield → `1.5 mm` cover) between heel and toe pads. *Keep all steel screws `≥ 15 mm` outside coil edge*, and verify heel/toe pads carry 100% of floor weight so zero load bears on brittle ferrite.],
    [*Dedicated Coil DC Cable:* Route the two rectified DC wires (`≤ 7 A` / `300 W` per foot) up through the `Ø9 mm` plate hole, over front block, and up shin front with `~32 mm` sideways flex slack inside `20 × 70 mm` front sleeve space, straight to battery BMS charge input—never back-feed through `nerv pro` leg ports.],
    [*Squarer Ankle Sleeve, Shoe & TPU Sole:* Pull squarer TPU ankle sleeve (`32 cm³`) over ankle and seat upper bead in shin shell lower groove (`1.6 mm` vent gap to shoe for fan exhaust). Fit rear shoe (`6°` nose-up so heel lips catch under heel pad), slide front shoe (`+10 mm` fwd then back; `2 × M3` at `x = 20, y = ±43.5`), and bolt ribbed `6 mm` TPU sole (`3 mm` coil skin) with `6 × M4` from below.],
  ),
  check: [Foot sweeps `30°` up / `26°` down / `±20°` roll with zero metal clash (`≥ 0.16 mm` rear block to shin box). Coil sits recessed behind `3 mm` TPU sole skin (`9–11 mm` total pad gap) with zero weight on ferrite.],
)

#safety-callout("info", "Wireless Pad Standing Alignment Note", [
  For dual-foot standing charging (`~300 W` per foot, `~45 min` recovery per `30 min` walk), feet stand flat `260 mm` center-to-center within `±10 mm` of the floor-pad coils with knees nearly straight (`7°`). Keep steel hardware `≥ 15 mm` clear of the `Ø110 mm` coil zone to prevent eddy-current heating.
])

#pagebreak()

= Chest Frame, `nerv pro`, 12S Pack & Rear `XT60E-F` Socket

Assemble the flat-plate `7075` chest frame (zero bent parts) with all `6` hardened shear pins, bolt the `12S 1.73 kWh` pack to its side rails, mount `nerv pro` with its thermal pad and bolted `80 A` MIDI fuse, and fit the rear female `XT60E-F` charge socket at `z = 1537 mm`.

#build-step(
  4,
  "Bolt Chest Frame, Fit 12S Pack, nerv pro & XT60E-F",
  time: "2.5 hrs",
  difficulty: 3,
  parts: ("Chest Frame (28)", "6× Ø4 Pins", "12S Pack", "nerv pro + 80 A", "XT60E-F"),
  tools: ("2.5–4 mm hex", "Pin punch", "3 mm pad"),
  torque: "M4/M5 clamp",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Exploded isometric flat-plate chest frame (scaled cleanly inside [-7.2, 7.2])
    iso-block((-1.75, -0.88, -1.75), (3.10, 1.76, 0.22), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-block((-1.65, 0.68, -1.50), (2.90, 0.16, 2.30), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-block((-1.65, -0.86, -1.50), (2.90, 0.16, 2.30), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-block((-1.98, -0.54, 0.05), (0.26, 1.08, 0.95), top-fill: c-raised, stroke-col: c-text)
    iso-block((1.34, -0.54, 0.05), (0.26, 1.08, 0.95), top-fill: c-raised, stroke-col: c-text)

    // 12S 1.73 kWh pack inside chest
    iso-block((-1.08, -0.42, -1.25), (1.88, 0.88, 1.75), top-fill: c-bg, right-fill: c-surface, left-fill: c-bg, stroke-col: c-info, stroke-w: 0.8pt)
    content(iso(-0.14, -0.45, -0.35), text(font: mono-m, size: 5.2pt, fill: c-info)[12S · 1.73 kWh])

    // nerv pro + 3 mm pad + 4 mm 6061 plate on top
    iso-block((-1.25, -0.62, 0.72), (2.25, 1.24, 0.24), top-fill: c-surface, stroke-col: c-text)
    iso-block((-1.28, -0.64, 1.12), (2.30, 1.28, 0.14), top-fill: c-raised, stroke-col: c-info)

    // Rear female XT60E-F socket at z = 1537 on 2 mm bent bracket (ONE FLAME!)
    iso-block((-0.55, 1.05, 1.06), (0.78, 0.32, 0.34), top-fill: c-bg, stroke-col: c-sel, stroke-w: 0.95pt)
    motion-arrow(iso(-0.16, 1.90, 1.24), iso(-0.16, 1.40, 1.24), flame: true, label: "XT60E-F · z=1537")

    callout-tag((-2.85, 1.42), "1", from: iso(-1.25, -0.62, 1.18), text-label: "4 mm plate + 3 mm pad + nerv pro", side: "left")
    callout-tag((-2.85, 0.30), "2", from: iso(-1.98, -0.54, 0.50), text-label: "6 mm shldr (M5) + 4× brake", side: "left")
    callout-tag((-2.85, -1.05), "3", from: iso(-1.55, -0.88, -1.64), text-label: "6× Ø4 hard pins (4×14, 2×30)", side: "left")
    callout-tag((2.65, -0.95), "4", from: iso(0.80, -0.42, -0.65), text-label: "4× M4 side rails (no strap)", side: "right")
  }),
  actions: (
    [*Pinned Beam & Flat Chest Frame:* Place yoke between `6 mm` lean-motor plates, bolt both `RS04` motors inside the `18 mm` gap, then install beam, crossbars, and *all six hardened `Ø4 m6` pins* (`4 × Ø4×14` crossbar ends, `2 × Ø4×30` through beam & lean plates—screws clamp only). Bolt `3 mm` floor (`4 × M5`), `3 mm` front/rear sheets, `6 mm` shoulder plates (`M5`), and brake resistor plates (`2`/side).],
    [*12S `1.73 kWh` Pack & Rails:* Lay `1 mm` insulation on floor, seat `140 × 124 × 227 mm` pack (services forward after front sheet), and bolt to `10 × 12` `6061` rails (`4 × M4`, no strap). Exit leads at *rear corners* (`2 mm` center air).],
    [*`nerv pro`, Bolted MIDI Fuse & Fan Plug:* Hand-bolt `80 A / 58 V` MIDI fuse (`JDT 0498080.J`, `30 mm`) over `4.5 mm` brass/copper M5 spacers (`≤ 10 mm` OD). Mount `nerv pro` (plugs down, MOSFETs up) via `3 mm` thermal pad to `4 mm` `6061` plate (`4` flat braces). Use *heat-shrink* on `XT90` leads (`11 mm` bend room). Plug thigh fans into `J8` Molex DuraClik `502351-0200` (`+48 V` nearer brake plug).],
    [*Rear Female `XT60E-F` (`z = 1537 mm`):* Bolt `2 mm` holder to `nerv pro` plate (check `25 mm` hole pitch on real plug) and fit recessed *female* `XT60E-F` behind `26 × 16 mm` snap cap. Wire directly to battery BMS charge input—never join charging minus to `nerv pro` `GND`.],
  ),
  check: [All `6` hardened `Ø4` pins seated; `nerv pro` MOSFETs compress `3 mm` thermal pad evenly; battery has `≥ 1.0 mm` air all round; rear `XT60E-F` is recessed female and isolated from `nerv pro` `GND`.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.25, -0.45), (2.25, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    rect((-1.80, -0.26), (-0.90, 0.26), fill: c-raised, stroke: 0.75pt + c-ok)
    circle((-1.52, 0.0), radius: 0.10, fill: c-bg, stroke: 0.6pt + c-ok)
    circle((-1.18, 0.0), radius: 0.10, fill: c-bg, stroke: 0.6pt + c-ok)
    content((-0.65, 0.10), anchor: "west", text(font: mono-m, size: 5.4pt, fill: c-ok)[FEMALE XT60E-F])
    content((-0.65, -0.22), anchor: "west", text(font: mono, size: 4.9pt, fill: c-label)[Recessed sockets · z=1537])
  }),
  [Mount recessed *female* `XT60E-F` on live battery side behind snap cap; external 50.4 V charger carries male mate.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.25, -0.45), (2.25, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    rect((-1.80, -0.26), (-1.20, 0.26), fill: c-raised, stroke: 0.75pt + c-fault)
    line((-1.20, 0.11), (-0.75, 0.11), stroke: 1.7pt + c-fault)
    line((-1.20, -0.11), (-0.75, -0.11), stroke: 1.7pt + c-fault)
    content((-0.55, 0.10), anchor: "west", text(font: mono-m, size: 5.4pt, fill: c-fault)[BARE MALE PINS])
    content((-0.55, -0.22), anchor: "west", text(font: mono, size: 4.9pt, fill: c-fault)[Dead-short arc hazard!])
  }),
  [Never mount bare male pins on live pack/robot side or tie charging minus to `nerv pro` `GND`.],
)

#pagebreak()

= 7-DoF Flat-7075-Plate Arms & Calm 2-DoF Wrist

Assemble both `7`-DoF arms (`1.05 kg` 7075 metal each, zero folded aluminum, all true `90°` cones), routing twin `AWG 20` fine-strand power pairs and CAN through `≥ 9 mm` shoulder and wrist hairpin loops to the `chuk` end-effector lock.

#build-step(
  5,
  "Assemble 7-DoF Flat-Plate Arms, Wrist & Wire Loops",
  time: "3.0 hrs",
  difficulty: 3,
  parts: ("Shldr Brkt", "6/4 mm Elbow", "Angles a1–a4", "2×RS03+2×RS06+3×RS00", "Chuk"),
  tools: ("2–4 mm hex", "Torque driver", "AWG 20"),
  torque: "Rear M3 ≤ 1.5 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Left panel: Shoulder Loops A & B (21 mm collar gap, >= 9 mm inside bend radius!)
    rect((-6.95, -1.88), (-2.05, 1.98), fill: c-surface, stroke: 0.65pt + c-text)
    content((-4.50, 1.70), text(font: mono-sb, size: 5.5pt, fill: c-text)[SHOULDER LOOPS A & B])
    circle((-4.50, 0.02), radius: 1.14, fill: c-bg, stroke: 0.7pt + c-line-hi)
    circle((-4.50, 0.02), radius: 0.62, fill: c-surface, stroke: 0.75pt + c-text)
    content((-4.50, 0.02), text(font: mono-m, size: 5.1pt, fill: c-text)[RS03 J1])
    // Loop A (ONE FLAME on page!)
    arc((-4.50, 0.02), start: 18deg, stop: 158deg, radius: 0.90, anchor: "origin", stroke: (paint: c-sel, thickness: 1.4pt))
    arc((-4.50, 0.02), start: 205deg, stop: 335deg, radius: 0.90, anchor: "origin", stroke: (paint: c-info, thickness: 1.2pt))
    content((-4.50, 1.38), text(font: mono-m, size: 4.9pt, fill: c-sel)[LOOP A · R ≥ 9 mm (PWR+CAN)])
    content((-4.50, -1.34), text(font: mono, size: 4.9pt, fill: c-info)[LOOP B · R ≥ 9 mm (PWR 2)])
    content((-4.50, -1.66), text(font: mono, size: 4.8pt, fill: c-label)[21 mm collar gap · 160 mm ea])

    // Right panel: Clean horizontal orthographic elevation of Flat-7075 Elbow Box & Calm 2-DoF Wrist
    rect((-1.75, -1.88), (6.95, 1.98), fill: c-surface, stroke: 0.65pt + c-text)
    content((2.60, 1.70), text(font: mono-sb, size: 5.5pt, fill: c-text)[FLAT-7075 ELBOW BOX & CALM 2-DoF WRIST])

    // 6/4 mm flat elbow plates + 24 mm lower block + RS06 elbow
    rect((-1.35, -0.58), (0.35, 0.58), fill: c-raised, stroke: 0.75pt + c-text)
    content((-0.50, 0.0), text(font: mono, size: 4.9pt, fill: c-text)[6/4 mm\ ELBOW\ RS06])
    line((0.35, 0.0), (0.72, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    // Forearm a1 -> a2 (plug notch 120°)
    rect((0.72, -0.45), (2.25, 0.45), fill: c-surface, stroke: 0.7pt + c-text)
    content((1.48, 0.0), text(font: mono, size: 4.9pt, fill: c-text)[a1–a2\ RS00])
    line((2.25, 0.0), (2.62, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    // Calm wrist a3 rounded knuckle + 11 mm palm loop behind rear cheek
    rect((2.62, -0.42), (4.15, 0.42), fill: c-raised, stroke: 0.75pt + c-info)
    content((3.38, 0.0), text(font: mono, size: 4.9pt, fill: c-info)[a3 KNKL\ 2×RS00])
    line((4.15, 0.0), (4.52, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    // a4 + Chuk lock (4.6 mm inner release hole)
    rect((4.52, -0.40), (5.55, 0.40), fill: c-surface, stroke: 0.7pt + c-text)
    content((5.04, 0.0), text(font: mono, size: 4.9pt, fill: c-text)[a4])
    rect((5.72, -0.48), (6.52, 0.48), fill: c-raised, stroke: 0.75pt + c-info)
    content((6.12, 0.0), text(font: mono-m, size: 4.8pt, fill: c-info)[CHUK])

    callout-tag((-1.25, -1.35), "1", from: (-0.50, -0.58), text-label: "24 mm blk (4× M5) · no folds", side: "right")
    callout-tag((1.85, 1.15), "2", from: (3.38, 0.42), text-label: "11 mm palm loop · 66 mm free", side: "right")
    callout-tag((6.55, -1.35), "3", from: (6.12, -0.48), text-label: "4.6 mm inner btn", side: "left")
  }),
  actions: (
    [*Shoulder & Upper Arm (`RS03` ×2 + `RS06`):* Bolt milled 7075 shoulder bracket to `J1` `RS03` (`12°` in to `145°` out; hangs `7°` outward). Press `20×23` bush into rear leg, bolt stepped front/rear arm plates (`18/20 mm` stock, rounded bend) around `J2` `RS03` + turned 7075 pin, and mount `8 mm` motor ring (`2 × M5`/plate) with `RS06` upper-arm turn (`±150°`).],
    [*Flat-Plate Elbow Box (`RS06`):* Bolt flat `6 mm` outer leg & `4 mm` rear plate (mirrored L/R countersinks) to `8 mm` upper (`2 × M4`/side) and `24 mm` lower block (`4 × M5`/side—*zero folded sheet*). Mount elbow `RS06` (`-20°` to `+130°`).],
    [*Forearm & Calm 2-DoF Wrist (`RS00` ×3 + `chuk`):* Assemble milled `a1`–`a4` (same parts L/R, turned `180°`). Clock first wrist plug `120°` up-rear in `a2` notch, palm plug `125°` up-inward; torque rear `4 × M3` (`3.5 mm` deep) `≤ 1.5 N·m`. Fit forearm shell before `a3`, middle before `a4`, end before `chuk` (`6 × M3` into `a4`, `527 mm` below shoulder; `4.6 mm` inner pinhole releases standard `chuk` end-effectors / `gryp`).],
    [*`≥ 9 mm` Wire Loops:* Lay `2 × AWG 20` fine-strand pairs (`≤ 1.5 mm` OD) + `≤ 1.8 mm` CAN as *Loops A & B* (`160 mm`, `≥ 9 mm` power / `8 mm` CAN radius) in the `21 mm` collar gap, flat through `2.1 mm` rear-leg gap & `3 mm` elbow slot. At wrist, exit `3.1 mm` knuckle slot (`17 mm` bend, `±30°`), anchor on `a3` rear (`20.6` above / `19.6` inward / `58°` out), and run `66 mm` free (`11 mm` bend, `±70°`) behind rear cheek.],
  ),
  check: [Full clean travel with zero wire rub: shoulder `12°` in to `145°` up, turn `±150°`, elbow `120°`, wrist `±30°` roll / `±70°` palm. Verify a `4 mm` pin enters the `4.6 mm` inner wrist hole `4.5 mm` deep to release `chuk`.],
)

#safety-callout("info", "Wrist Payload Rating & Wire Stranding", [
  With `3 kg` held level, the first wrist `RS00` needs `~7 N·m` (peak `14`, cont. `3.6–5 N·m`)—treat `3 kg` level holds as short-duration moves only. Use fine-strand (`0.05 mm`) robot wire rated for `6×` OD dynamic bending across every moving arm loop.
])

#pagebreak()

= Rear `3.4 mm` Pinhole Neck Lock (`180°` `chuk`) & Full Head

Rotate the chest `chuk` coupling `180°` on its turned `6061` neck riser so a `2.5 mm` hex key inserted through the rear `3.4 mm` pinhole releases the enlarged `160 × 188 × 216 mm` full head.

#build-step(
  6,
  "Install 180° Chest Chuk, Neck Riser & Full Head",
  time: "1.5 hrs",
  difficulty: 2,
  parts: ("6061 Riser (Ø62×31.5)", "180° Chuk", "Head + Duct", "2× IMX219-120", "2× RS05"),
  tools: ("2–3 mm hex", "Calipers", "Meter"),
  torque: "6× M4 · M3×16",
  loctite: "243 (riser)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Left: Side cutaway of 180°-rotated Chuk + rear 3.4 mm hex-key release pinhole
    rect((-6.90, -1.88), (-0.45, 1.98), fill: c-surface, stroke: 0.65pt + c-text)
    content((-3.68, 1.70), text(font: mono-sb, size: 5.5pt, fill: c-text)[180° ROTATED CHUK · REAR PINHOLE])
    rect((-5.95, -1.48), (-1.55, -1.18), fill: c-raised, stroke: 0.7pt + c-text)
    rect((-4.85, -1.18), (-2.65, -0.32), fill: c-surface, stroke: 0.75pt + c-text)
    rect((-5.05, -0.32), (-2.45, 0.25), fill: c-raised, stroke: 0.8pt + c-text)
    // Rear chest collar wall on right with 3.4 mm pinhole 3 mm below neck seam
    rect((-1.70, -1.18), (-1.40, 0.42), fill: c-surface, stroke: 0.7pt + c-info)
    rect((-1.70, -0.14), (-1.40, 0.12), fill: c-bg, stroke: 0.6pt + c-sel)
    // 2.5 mm hex key entering rear pinhole from right (ONE FLAME on page!)
    line((-0.55, -0.01), (-2.45, -0.01), stroke: (paint: c-sel, thickness: 1.5pt), mark: (end: ">", fill: c-sel, size: 0.18))
    content((-3.75, 1.05), text(font: mono-m, size: 5.2pt, fill: c-sel)[2.5 mm HEX → 3.4 mm REAR PINHOLE])
    content((-3.75, 0.68), text(font: mono, size: 4.9pt, fill: c-label)[3 mm below seam · stop screw opposite])
    content((-3.75, -0.75), text(font: mono, size: 5.0pt, fill: c-text)[6061 Riser Ø62×31.5])

    // Right: Full Head (160x188x216 mm) with 37-hole rear air duct & dual IMX219-120 cameras
    rect((-0.15, -1.88), (6.90, 1.98), fill: c-surface, stroke: 0.65pt + c-text)
    content((3.38, 1.70), text(font: mono-sb, size: 5.5pt, fill: c-text)[FULL HEAD · 37-HOLE DUCT & IMX219-120])
    rect((0.55, -1.12), (3.45, 1.22), fill: c-bg, stroke: 0.75pt + c-text)
    rect((3.45, -1.12), (6.25, 1.22), fill: c-bg, stroke: 0.75pt + c-text)
    line((3.45, 1.12), (3.85, 1.12), stroke: 1.1pt + c-info)
    line((3.45, -1.02), (3.85, -1.02), stroke: 1.1pt + c-info)
    rect((0.85, 0.14), (1.45, 0.75), fill: c-raised, stroke: 0.7pt + c-info)
    content((1.15, -0.14), text(font: mono, size: 4.8pt, fill: c-info)[IMX219])
    rect((2.35, -0.42), (4.45, -0.08), fill: c-raised, stroke: 0.65pt + c-text)
    content((3.40, -0.25), text(font: mono, size: 4.8pt, fill: c-text)[ORIN · 15 W])
    line((5.65, -1.30), (5.65, 0.34), (3.55, 0.34), (3.55, -0.04), stroke: (paint: c-ok, thickness: 1.0pt, dash: (2pt, 1.5pt)), mark: (end: ">", fill: c-ok, size: 0.14))
    content((4.95, 0.65), text(font: mono, size: 4.9pt, fill: c-ok)[37 HOLES (4.4 cm²)])
    content((3.38, -1.55), text(font: mono, size: 5.0pt, fill: c-label)[16.8 V / 2 A Orin · 48 V RS05 (1.3 / 0.9 A)])
  }),
  actions: (
    [*Neck Riser & `180°` Rotated `chuk`:* Bolt turned `6061` neck riser (`Ø62 × 31.5 mm`) onto `nerv pro`'s `4 mm` plate (`24–36 Hz` stiffness). Mount `arm-chest-lathe` `chuk` (`6 × M4` on `Ø24 mm`) *rotated `180°`* so the release button aligns with the rear `3.4 mm` pinhole (`3 mm` below neck seam). Fit stop screw in opposite hole and tie cable coil moving end on opposite side.],
    [*Internal Neck & Full Head (`160 × 188 × 216 mm`):* Assemble 2-DoF `RS05` neck, tray, arms, Jetson Orin Nano, speaker, and mics as on Rook Mini (no head battery—`68 × 64 × 44 mm` crown bay stays free), using Rook Full's enlarged one-piece printed neck cover.],
    [*Dual `IMX219-120` Cameras & Air-Duct Shell:* Fit each `IMX219-120` (`120°` FOV) into its *black* eye mount with *plug facing down* (`2 × 2.0×6` plastic screws + outer pin), then mount behind eyes (`2 × 2.0×6`). Bolt rear brackets under neck arms (`M3×16`), fit front shell (`2 × M3×16`), and slide rear shell (with integral `37`-hole duct) straight forward over the `6 mm` internal anti-step lip until crown hook clicks (`2 × M3×8`).],
    [*Head Power & Thermal Limit:* Lock head onto chest `chuk` (`+45°`, pack out). On power-up, verify `nerv pro`'s `LM5013` supplies `16.8 V / 2 A` to Orin, start Orin in *`15 W` mode* (`39–47 °C` at nod motor vs `50 °C` cap), and write/read back `0x7018` limits (`1.3 A` nod / `0.9 A` turn) over Head USB-CAN.],
  ),
  check: [`2.5 mm` hex key through rear `3.4 mm` pinhole releases `chuk` cleanly for `−45°` lift. Verify `≥ 1.8 mm` shell-to-neck air at `20°` down nod and `≥ 1.0 mm` duct-to-Orin clearance.],
)

#safety-callout("warn", "Head Opening & Short-Circuit Rule", [
  Always unplug the battery before removing the head. To open the head for service, remove the two rear `M3×8` bracket screws and pull the rear half straight back at the crown. After any dead short on the `48 V` neck motor line, replace the `chuk` plus pogo pin and inspect its mating pad.
])

#pagebreak()

= Smooth Hermite-Lofted M3 Covers & Stretch Waist Sleeve

Fit the `1.8 mm` wall Hermite-lofted PETG/ASA covers in strict bottom-to-top sequence, leaving waist and hip seams unobstructed as intake vents for the Orion thigh cooling fans.

#build-step(
  7,
  "Fit Hermite-Lofted M3 Covers & Stretch Waist Sleeve",
  time: "2.0 hrs",
  difficulty: 2,
  parts: ("Torso/Pelvis/Hip (1.4 kg)", "Leg/Arm Shells", "Stretch Waist Sleeve", "M3 Plastic"),
  tools: ("2–2.5 mm hex", "400–800 grit", "Cable tie"),
  torque: "M3 snug · M4×16 hip",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Left panel: Orthographic torso cover order (Pelvis -> Waist Ring + Stretch Sleeve + Collar -> Chest)
    rect((-6.95, -1.88), (0.65, 1.98), fill: c-surface, stroke: 0.65pt + c-text)
    content((-3.15, 1.70), text(font: mono-sb, size: 5.5pt, fill: c-text)[TORSO & WAIST SLEEVE ORDER])
    // Chest front/rear snap shells
    rect((-4.45, 0.35), (-2.05, 1.38), fill: c-raised, stroke: 0.75pt + c-text)
    content((-3.25, 0.86), text(font: mono-m, size: 5.1pt, fill: c-text)[6 · CHEST\ (SNAPS + 2×M3)])
    // Monochrome stretch fabric waist sleeve (ONE FLAME!)
    rect((-4.15, -0.58), (-2.35, 0.25), fill: c-bg, stroke: 0.9pt + c-sel)
    content((-3.25, -0.16), text(font: mono-m, size: 4.9pt, fill: c-sel)[2 · FABRIC\ SLEEVE])
    motion-arrow((-1.25, -0.16), (-2.30, -0.16), flame: true, label: "≥100%")
    // Pelvis front/rear shells
    rect((-4.60, -1.52), (-1.90, -0.68), fill: c-raised, stroke: 0.75pt + c-text)
    content((-3.25, -1.10), text(font: mono-m, size: 5.1pt, fill: c-text)[1 · PELVIS (2×M3)])
    // Airflow intake arrows at waist & hip seams
    line((-5.55, -0.52), (-4.25, -0.52), stroke: 0.85pt + c-ok, mark: (end: ">", fill: c-ok, size: 0.14))
    line((-5.55, -1.10), (-4.68, -1.10), stroke: 0.85pt + c-ok, mark: (end: ">", fill: c-ok, size: 0.14))
    content((-6.25, -0.80), text(font: mono, size: 4.9pt, fill: c-ok)[AIR IN \ 2–3 mm])

    // Right panel: Hermite-lofted inner-lid shell cross section (zero outer screws!)
    rect((0.95, -1.88), (6.95, 1.98), fill: c-surface, stroke: 0.65pt + c-text)
    content((3.95, 1.70), text(font: mono-sb, size: 5.5pt, fill: c-text)[M3 INNER-LID SHELL DISCIPLINE])
    arc((4.05, 0.05), start: -80deg, stop: 80deg, radius: 1.18, anchor: "origin", stroke: 1.4pt + c-text)
    arc((4.05, 0.05), start: 100deg, stop: 260deg, radius: 1.18, anchor: "origin", stroke: 1.1pt + c-info)
    line((1.95, 0.05), (2.80, 0.05), stroke: 0.9pt + c-info, mark: (end: ">", fill: c-info, size: 0.14))
    content((1.95, 0.42), anchor: "west", text(font: mono, size: 4.9pt, fill: c-info)[M3 INNER])
    content((5.45, 0.05), anchor: "west", text(font: mono, size: 4.9pt, fill: c-label)[CLEAN \ OUTER])
    content((3.95, -1.55), text(font: mono, size: 4.9pt, fill: c-label)[Sand 0.2–0.9 mm knuckle steps · 1.8 mm wall])
  }),
  actions: (
    [*Pre-Finish Soft Knuckle Edges:* Lightly sand the seven `0.2–0.9 mm` stepped transition rings on printed thigh, shin, and wrist knuckles (especially the innermost `0.9 mm` step) so every Hermite-lofted curve reads smoothly.],
    [*Pelvis, Waist Ring & Stretch Fabric Sleeve:* With legs off, seat pelvis front/rear shells on tube ribs & hooks (`2 × M3×10` below). Cable-tie lower waist ring (`1.0 mm` side walls for leg wires) to waist cage, tuck lower hem cord of monochrome stretch-fabric sleeve (`≥ 100%` axial stretch; `95–103 mm` standing, `65–145 mm` full lean+turn) in ring groove, and clamp upper hem cord inside 2-half collar (`2 × M3×10`).],
    [*Hips, Legs & Arms:* Bolt hip carriers to turn motor rear (`4 × M4×16`; cable exits front/rear) and snap hip caps/inners (`0.7–0.8 mm` lower edge). On legs: shin shell *before* knee side plates, shin lid (`7 mm` low then up, `M3×16`), thigh shell (`6 mm` fwd then back) & lid (`5 mm` high then down, `M3×16` hidden under hip). On arms: snap shells & fit inner M3 lids (`3 × M3×16`, `3 × M3×12`, `3 × M3×10`; shoulder halves last).],
    [*Chest Snap Shells & Flush Charge Cap:* Snap chest front/rear shells (`4` snap tongues/side + `2 × M3×12` under neck edge, `1.6 mm` min air), then press flush `26 × 16 mm` fingernail-notch cap over rear `XT60E-F`.],
  ),
  check: [Zero exterior screw heads visible from front, rear, or outer profile. Waist & hip intake seams (`2–3 mm`) and ankle exhaust gap (`1.6 mm`) stay unobstructed for Orion fan airflow.],
)

#safety-callout("info", "Thermal Airflow & Rain Operation", [
  Orion `OD6025-48HBIP68` thigh fans draw cool air in through the `2–3 mm` waist and hip seams, down the thigh tubes, past the dual-`RS04` knees, and out the knee/ankle seams (holding all motor housings `≤ 72 °C` in `30 °C` ambient during `30 min walk / 45 min charge` cycles). Always command fans OFF in rain to prevent water ingress at upper seams.
])

#pagebreak()

= Commissioning: 5-Bus CAN Table, Short Gate & Calibration

*Never power `nerv pro` until the `XT90(2+2)` CAN pinout is beeped out, every MOSFET and chassis isolation check passes, and the robot hangs securely under its overhead support.*

#build-step(
  8,
  "Verify 5-Bus CAN, Short Gate, 10 s Off & Calibration",
  time: "1.0 hr",
  difficulty: 3,
  parts: ("Rook Full", "50.4 V Charger", "Floor Pad", "Bench Supply"),
  tools: ("Multimeter", "USB-C Host", "Overhead Hoist"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -1.85, 1.85, step: 0.9)

    // Panel A: nerv pro 5-Bus Topology + XT90(2+2) CAN Beep Check
    rect((-6.95, -1.72), (-1.45, 1.72), fill: c-surface, stroke: 0.65pt + c-info)
    content((-4.20, 1.46), text(font: mono-sb, size: 5.7pt, fill: c-info)[A · NERV PRO 5-BUS CAN (200 Hz)])
    content((-4.20, 1.00), text(font: mono, size: 5.0pt, fill: c-text)[Bus 1 · R Leg (7)  XT90(2+2) · 42%])
    content((-4.20, 0.65), text(font: mono, size: 5.0pt, fill: c-text)[Bus 2 · L Leg (7)  XT90(2+2) · 42%])
    content((-4.20, 0.30), text(font: mono, size: 5.0pt, fill: c-text)[Bus 3 · R Arm (7)  XT30(2+2) · 62%])
    content((-4.20, -0.05), text(font: mono, size: 5.0pt, fill: c-text)[Bus 4 · L Arm (7)  XT30(2+2) · 62%])
    content((-4.20, -0.40), text(font: mono, size: 5.0pt, fill: c-text)[Bus 5 · Waist (3)  XT30(2+2) · 30%])
    content((-4.20, -0.74), text(font: mono, size: 4.9pt, fill: c-label)[Head USB-CAN: 2× Neck RS05])
    rect((-6.58, -1.52), (-1.82, -0.98), fill: c-bg, stroke: 0.6pt + c-warn)
    content((-4.20, -1.25), text(font: mono-m, size: 5.0pt, fill: c-warn)[BEEP XT90(2+2) CAN_H/L FIRST!])

    // Panel B: Multimeter Short Gate + 10 s Proof-Off (ONE FLAME!)
    rect((-1.15, -1.72), (2.75, 1.72), fill: c-surface, stroke: 0.85pt + c-sel)
    content((0.80, 1.46), text(font: mono-sb, size: 5.7pt, fill: c-sel)[B · SHORT GATE & 10 s OFF])
    rect((-0.82, 0.22), (2.42, 1.12), fill: c-bg, stroke: 0.5pt + c-line-hi)
    content((0.80, 0.88), text(font: mono-m, size: 5.0pt, fill: c-text)[All nets to 7075: > 10 MΩ])
    content((0.80, 0.60), text(font: mono, size: 4.9pt, fill: c-ok)[Diode check 19× IPT015N10N5])
    content((0.80, 0.34), text(font: mono, size: 4.8pt, fill: c-label)[LM5013 locks out ≤ 5 Ω (83%)])
    rect((-0.82, -1.50), (2.42, -0.06), fill: c-bg, stroke: 0.7pt + c-sel)
    content((0.80, -0.36), text(font: mono-sb, size: 5.7pt, fill: c-sel)[10 s PROOF-OFF RULE])
    content((0.80, -0.70), text(font: mono, size: 4.9pt, fill: c-text)[E-stop IN · Pack unplugged])
    content((0.80, -0.98), text(font: mono, size: 4.9pt, fill: c-label)[LEDs dark + 10 s → VBUS < 0.5 V])
    content((0.80, -1.26), text(font: mono, size: 4.8pt, fill: c-label)[Measure F6 (0.5 A) fan inrush])

    // Panel C: Standing Calibration & Pad Charge Pose
    rect((3.05, -1.72), (6.95, 1.72), fill: c-surface, stroke: 0.65pt + c-ok)
    content((5.00, 1.46), text(font: mono-sb, size: 5.7pt, fill: c-ok)[C · STANDING & PAD POSE])
    rect((3.35, 0.22), (6.65, 1.12), fill: c-bg, stroke: 0.5pt + c-line-hi)
    content((5.00, 0.88), text(font: mono-m, size: 5.0pt, fill: c-text)[Caps: 80 A tot · 40 A/0.45 s])
    content((5.00, 0.60), text(font: mono, size: 4.9pt, fill: c-label)[Leg trip: 45.6 A/0.65 s · 139 A])
    content((5.00, 0.34), text(font: mono, size: 4.8pt, fill: c-ok)[Walk 0.4 m/s (38° knee)])
    rect((3.35, -1.50), (6.65, -0.06), fill: c-bg, stroke: 0.5pt + c-ok)
    content((5.00, -0.34), text(font: mono-m, size: 5.0pt, fill: c-ok)[WIRELESS PAD CHARGE POSE])
    content((5.00, -0.66), text(font: mono, size: 4.9pt, fill: c-text)[Knees 7° · 260 mm spacing])
    content((5.00, -0.96), text(font: mono, size: 4.9pt, fill: c-label)[Coil offset ≤ 10 mm · 135 W idle])
    content((5.00, -1.26), text(font: mono, size: 4.8pt, fill: c-label)[Ankle: 30°/0° · ±15°/±20° map])
  }),
  actions: (
    [*Pre-Plug Pinout & Short Gate:* Pack unplugged, *beep out `CAN_H`/`CAN_L` on real `XT90(2+2)` leg plugs* and verify `+`/`−` polarity (`+` is right viewed from above, opening away). Confirm `> 10 MΩ` net-to-7075, diode-check `IPT015N10N5` polarity/breaker/branch MOSFETs, and verify `80 A` MIDI fuse over brass/copper spacers.],
    [*First Power-On & 10 s Proof-Off:* Power `nerv pro` on a current-limited bench supply with no motors first. Verify `LM5013` soft-precharge reaches `≥ 83%` (refusing `≤ 5 Ω`), `16.8 V` head feed, `U43 GPIO0` fan switch (measure startup current for `F6` `0.5 A` fuse), and E-stop + cut-off. Before every cover/head swap, E-stop IN, unplug pack, wait LEDs dark `+ 10 s` (`VBUS < 0.5 V`).],
    [*5-Bus CAN Discovery & Current Caps:* Confirm 200 Hz discovery of all `33` motors across `5` buses + Head USB-CAN. Write/read back waist yaw `±45°`, hip/knee software bounds (no metal stops!), `80 A` total cap, and per-leg `40 A / 0.45 s` & `50 A / 0.3 s` caps (blocks single-leg `> 65°` squats from tripping `45.6 A`).],
    [*Standing Calibration & Pad Alignment:* Level feet and store software ankle zeros (fixed-length flat rods); load coupled ankle map (`30°` up / `0°` roll, `25°` / `10°`, `±15°` / `20°`, `25°` down / `10°`). Verify `7°`-knee standing charge pose (`260 mm` foot spacing, `≤ 10 mm` coil offset, `~135 W` idle vs `~600 W` dual-foot pad).],
  ),
  check: [All 33 motors healthy across 5 CAN buses + Head USB-CAN; `LM5013` precharge & hardware E-stop verified; ankle coupled limits & per-leg `40 A / 50 A` caps active; thigh fans stop with E-stop.],
)

#v(0.2em)
#wide-spread(
  frame(inset: 7pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #caps(fill: c-text)[Rook Full 5-Bus CAN ID Allocation & Protection Summary]
    #v(0.25em)
    #table(
      columns: (auto, 1.4fr, auto, auto, auto),
      [*Bus*], [*Connected Actuators*], [*Connector*], [*Slow / Fast Trip*], [*200 Hz Load*],
      [Bus 1], [Right Leg: 3× Hip RS04, 2× Knee RS04, 2× Ankle RS06], [XT90PW(2+2)], [45.6 A (0.65 s) / 139 A], [42 %],
      [Bus 2], [Left Leg: 3× Hip RS04, 2× Knee RS04, 2× Ankle RS06], [XT90PW(2+2)], [45.6 A (0.65 s) / 139 A], [42 %],
      [Bus 3], [Right Arm: 2× RS03, 2× RS06, 3× RS00 (+ end-effector)], [XT30PW(2+2)], [17.9 A (0.35 s) / 52 A], [62–67 %],
      [Bus 4], [Left Arm: 2× RS03, 2× RS06, 3× RS00 (+ end-effector)], [XT30PW(2+2)], [17.9 A (0.35 s) / 52 A], [62–67 %],
      [Bus 5], [Waist: 1× Turn RS03, 2× Lean RS04], [XT30PW(2+2)], [17.9 A (0.35 s) / 52 A], [30 %],
      [USB-CAN], [Full Head Neck: 2× RS05 (power via R-Arm / 16.8 V Orin)], [Head Adapter], [0x7018: 1.3 A / 0.9 A], [Dedicated],
    )
  ],
)
