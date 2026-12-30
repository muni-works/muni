// Rook Mini — 1.09 m, 27 kg, 25+2 DoF Humanoid Assembly & Commissioning Manual
// Grounded in mini/PARTS.md, mini/body/{ASSEMBLY,CHEST,PELVIS,LEG,SHOP-TABLE}.md,
// mini/arm/build/MINI-ASSEMBLY.md, mini/head/ASSEMBLY.md, electronics/nerv/{SPEC,STATUS}.md,
// mini/KNEE-ZERO.md, and PRE_SESSION.md.

#import "lib/ikea.typ": *

// ---- Cover Art: Exploded Isometric Humanoid Blueprint (STRICTLY ONE c-sel flame) ----
#let rook-mini-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.2, 7.2, -4.4, 4.3, step: 0.9)

  // Subtle vertical centerline datum
  line((0, -4.1), (0, 4.1), stroke: (paint: c-line-hi, thickness: 0.45pt, dash: (2.5pt, 2.5pt)))

  // Height reference dimension bar on left (1.09 m)
  dim-line((-5.5, -3.7), (-5.5, 3.65), "1.09 m", offset: (-0.45, 0))

  // ---- FEET & ANKLES ----
  for s in (-1, 1) {
    let lx = s * 1.15
    iso-block((lx - 0.55, -0.35, -3.55), (1.1, 1.55, 0.28), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((lx, 0.0, -2.85), 0.34, 0.26, body-fill: c-surface, top-fill: c-raised)
    line(iso(lx - 0.16, 0.38, -3.25), iso(lx - 0.16, 0.38, -2.05), stroke: 0.7pt + c-label)
    line(iso(lx + 0.16, 0.38, -3.25), iso(lx + 0.16, 0.38, -2.05), stroke: 0.7pt + c-label)
    iso-block((lx - 0.28, -0.22, -2.65), (0.56, 0.48, 1.35), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((lx, 0.0, -1.25), 0.44, 0.34, body-fill: c-surface, top-fill: c-raised, bore: 0.14)
    iso-block((lx - 0.30, -0.24, -0.88), (0.60, 0.50, 1.15), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((lx, 0.0, 0.30), 0.44, 0.32, body-fill: c-surface, top-fill: c-raised, bore: 0.14)
  }

  // ---- PELVIS HALVES & WAIST CAGE ----
  iso-block((-1.25, -0.45, 0.60), (2.50, 0.90, 0.58), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
  iso-drum((0, 0, 1.20), 0.68, 0.36, body-fill: c-surface, top-fill: c-raised, bore: 0.22, bolt-circle: 0.46, bolt-count: 6)

  // ---- EXPLODED CHEST FRAME + NERV + 48V PACK ----
  iso-block((-1.15, -0.58, 1.85), (2.30, 1.16, 1.28), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, hidden: true)
  iso-block((-0.55, -0.28, 2.02), (1.10, 0.56, 0.92), top-fill: c-bg, right-fill: c-bg, left-fill: c-bg, stroke-col: c-info, stroke-w: 0.55pt)
  iso-block((-0.62, -0.66, 2.15), (1.24, 0.10, 0.72), top-fill: c-surface, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text, stroke-w: 0.65pt)

  // ---- EXPLODED 5-DoF ARMS + GRYP HANDS ----
  for s in (-1, 1) {
    let ax = s * 2.45
    explode-line((s * 1.15, 0, 2.75), (ax - s * 0.45, 0, 2.75), col: c-line-hi)
    iso-drum((ax, 0, 2.58), 0.42, 0.32, body-fill: c-surface, top-fill: c-raised, bore: 0.12)
    iso-block((ax - 0.22, -0.20, 1.48), (0.44, 0.40, 1.05), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((ax, 0, 1.25), 0.34, 0.26, body-fill: c-surface, top-fill: c-raised)
    iso-block((ax - 0.18, -0.17, 0.32), (0.36, 0.34, 0.88), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((ax, 0, 0.08), 0.28, 0.20, body-fill: c-surface, top-fill: c-raised)
    iso-block((ax - 0.22, -0.08, -0.45), (0.12, 0.18, 0.45), top-fill: c-raised, stroke-col: c-text)
    iso-block((ax + 0.10, -0.08, -0.45), (0.12, 0.18, 0.45), top-fill: c-raised, stroke-col: c-text)
  }

  // ---- EXPLODED SKUL HEAD + 2-DoF NECK CHUK ----
  explode-line((0, 0, 3.15), (0, 0, 3.68), col: c-info)
  iso-drum((0, 0, 3.18), 0.46, 0.20, body-fill: c-surface, top-fill: c-raised, bore: 0.16)
  iso-block((-0.68, -0.62, 3.72), (1.36, 1.24, 0.86), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
  circle(iso(-0.24, -0.64, 4.18), radius: 0.09, fill: c-bg, stroke: 0.65pt + c-info)
  circle(iso(0.24, -0.64, 4.18), radius: 0.09, fill: c-bg, stroke: 0.65pt + c-info)

  // ---- STRICTLY ONE c-sel FLAME ON COVER: Waist-to-Chest Spine Drop Vector ----
  let f-top = iso(0, -0.55, 1.82)
  let f-bot = iso(0, -0.55, 1.48)
  line(f-top, f-bot, stroke: (paint: c-sel, thickness: 1.5pt), mark: (end: ">", fill: c-sel, size: 0.20))
  circle(iso(0, 0, 1.56), radius: (0.86, 0.48), fill: none, stroke: (paint: c-sel, thickness: 0.85pt, dash: (3pt, 2pt)))
  line((0.86, 1.56), (3.40, 1.56), stroke: (paint: c-sel, thickness: 0.65pt, dash: (2pt, 2pt)))
  content((3.52, 1.56), anchor: "west", text(font: mono-m, size: 5.8pt, fill: c-sel, tracking: 0.06em)[WAIST HUB · 48 V SPINE])

  // Clean monochrome engineering subsystem callouts (clear of right arm)
  content((3.52, 3.75), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[SKUL · 2× RS05 · ORIN NANO])
  content((3.52, 2.70), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[CHEST · NERV 4-BUS · 12S PACK])
  content((3.52, 0.35), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[5-DoF LYMB MINI + GRYP])
  content((3.52, -1.65), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[6-DoF LEGS · 8× RS06 · 4× RS00])
})

#show: assembly-manual.with(
  sku: "MUNI-ROOK-MINI",
  title: "Rook Mini",
  subtitle: "1.09 m · 27 kg · 25+2 DoF Humanoid Assembly & Commissioning Manual",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "IN DESIGN · PRE-SESSION CHECKS REQUIRED"),
  readouts: (
    ("Height", "1.09 m"),
    ("Mass", "27 kg"),
    ("DoF / Motors", "25+2 DoF · 27"),
    ("Bus / Pack", "48 V 12S · 4-Bus"),
    ("Est. Build Time", "16 hrs"),
  ),
  cover-art: rook-mini-cover-art,
  safety-gate: (
    [*Engineering hold notice:* `Rook Mini` metal and electronics are pre-production designs. Measure every real RobStride motor's thread depth and rotor alloy (`RS06` disc) and verify exported STEP tolerances before machining or ordering.],
    [*Overhead hoist & two-person rule:* Never enable leg motors without a rated hoist (`≤ 50 mm` slack gauge, `≤ 10 mm` stretch), a `1.5 m` clear floor (`2.5 m` with payload), one operator at the latching E-stop/winch, and one at the external `58 V DC` battery cut-off.],
    [*Soft stop bars & motor threads:* Never swap `16 mm` and color-banded `14 mm` `3003-H14` stop bars. Thread every motor screw down to its head by hand first—if it bottoms early, stop immediately.],
    [*Zero power during build:* Keep the battery unplugged and external cut-off open throughout Steps 01–07. Always fit a non-conductive cap over empty neck or wrist `chuk` contacts.],
  ),
)

= Overview & Bench Preparation

Rook Mini is Municipal Robotics' compact humanoid platform: `1.09 m` tall, `27 kg` complete with covers and 48 V 12S pack, actuated by `27` RobStride quasi-direct-drive motors across `25` body/neck degrees of freedom plus two `gryp` parallel grippers (`8× RS06`, `5× RS02`, `8× RS00`, `4× EL05`, `2× RS05`). All primary structure is milled or sheet-cut `7075-T651` aluminum clad in white or black 3D-printed ASA shells. An NVIDIA Jetson Orin Nano Super dev kit and stereo cameras live inside the detachable `skul` head; a single `90 × 75 mm` `nerv` board in the chest handles 48 V hot-swap protection, hardware E-stop, regen braking, and four 1 Mbit/s CAN buses.

#tools-strip((
  ("Hex Keys & Drivers", "1.5 · 2 · 2.5 · 3 · 4 · 10 mm", "Short-leg 3 mm key for waist cage; 10 mm key for J2 bearing pin"),
  ("Torque Driver", "0.2 – 25 N·m", "0.2–2.9 N·m calibrated bit driver + 25 N·m torque wrench"),
  ("Gauges & Calipers", "0.01 mm + 40/50 mm bar", "Motor depth check, bar stickout (9 / 11 mm), hoist slack gauge"),
  ("Meter & Lab Supply", "Ω/Diode + 15 V / 0.5 A", "Mandatory Q1 two-reading check & J11–J14 MOSFET diode test"),
  ("Wiring & Sealing", "Crimper + 350 °C Iron", "XT30(2+2) crimps, 2.5 mm cable ties, neutral-cure silicone"),
  ("Consumables", "Loctite 243 + Paint Pen", "Blue medium threadlocker, torque witness marks, thin glass tape"),
))

#hardware-gauge-1to1((
  ("M3×8 FHCS", 3.0, 8.0, "fhcs", 38),
  ("M3×10 FHCS 12.9", 3.0, 10.0, "fhcs", 16),
  ("M3×12 FHCS", 3.0, 12.0, "fhcs", 18),
  ("M3×16 FHCS", 3.0, 16.0, "fhcs", 16),
  ("M4×12 SHCS", 4.0, 12.0, "shcs", 16),
  ("M4×16 SHCS 12.9", 4.0, 16.0, "shcs", 56),
  ("M5×16 Low-Hd", 5.0, 16.0, "shcs", 8),
  ("Ø4×14 Dowel Pin", 4.0, 14.0, "pin", 31),
  ("Ø5.5×16 Stop Bar", 5.5, 16.0, "pin", 10),
))

#pagebreak()

== Parts Manifest & Actuator Schedule

Before starting Step 01, assign every RobStride motor its unique CAN ID on a current-limited bench supply and verify one smooth rotation unloaded. Cut the `3003-H14` aluminum stop bars square to length (`+0 / -0.1 mm`) and paint a colored identification band on the free end of every `14 mm` bar.

#parts-manifest((
  ("MN-PELV", "Pelvis Halves (×2) & Waist Cage + Outer Ring", "7075-T651 Milled", 3, "Verify 3 mm post-to-flange radius on cage"),
  ("MN-BEAR", "Waist Crossed-Roller Bearing (70 × 86 × 8)", "IKO CRBS708", 1, "Seats in 86 H7 cage bore & 70 f6 hub"),
  ("MN-LEGS", "Hip Arms, Upper/Lower Thighs, Shins, Feet (L/R)", "7075-T651 Milled", 10, "Shop paint-pen '7075' mark on hip arms"),
  ("MN-ANKL", "Ankle Cranks, Crosses, 8 mm Rods & 42CrMo4 Pins", "7075 / 42CrMo4", 16, "8× M6 GAR 6 UK rod ends + igus GFM-0810"),
  ("MN-STOP", "Sacrificial Stop Bars (16 mm & color-banded 14 mm)", "3003-H14 Round", 26, "10× Ø5.5×16, 8× Ø5.5×14, 8× Ø4×16 + spares"),
  ("MN-CHST", "Front/Rear Uprights, Deck, Hub, Angles, Neck Brkt", "7075 / 6061 / 5052", 9, "Deburr front upper wire window ~2 mm radius"),
  ("MN-ARMS", "Shoulder Plates, Parts 2–5, J1 Block, J2 Pin, Arcs", "7075 / 42CrMo4 / 3003", 28, "Check L/R marks on Part 5 & J4 stop rings"),
  ("MN-CHUK", "Chuk Couplings (2× EL05 Wrist + 1× Chest Neck)", "7075 + 17-4PH", 3, "Verify pogo tips 0.60–1.10 mm & > 10 MΩ"),
  ("MN-GRYP", "Gryp Mini Parallel Grippers + Cut M3×9.0 FHCS", "6061 / 5052 / PA12", 2, "M3×10 cut to 9.0 mm; 6× M4 cut to 41.4 mm"),
  ("MN-SKUL", "Skul Head Shell, Neck Tray/Arms, Orin Nano, Cams", "ASA + 7075 + 4S Pack", 1, "2× RPi v2 cams, amp, speaker, USB-CAN"),
  ("MN-NERV", "Nerv Power Board (90 × 75 mm) + 2× TE HCF80 4.7 Ω", "8L PCB + 48→16.8 V", 1, "Pass STATUS.md diode check before pack"),
  ("MN-BATT", "48 V 12S Pack (≤ 145 × 120 × 40 mm) + Weipu Socket", "12S BMS + SP1312/S2", 1, "Separate external 58 V DC battery cut-off"),
  ("MN-SHLL", "Printed ASA Covers (White/Black) + TPU Ankle Socks", "ASA 1.94 kg / TPU", 1, "Includes sneaker shoes & 4× leg cable clips"),
))

#v(0.6em)
#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #caps(fill: c-text)[RobStride Actuator Distribution & Initial Software Limits (0x700B)]
    #v(0.45em)
    #table(
      columns: (auto, auto, 1.5fr, auto, auto),
      [*Motor*], [*Qty*], [*Joint Locations*], [*Nerv Bus*], [*Initial Torque Limit*],
      [RS06], [×8], [Hip pitch, roll, yaw & knee (×4 per leg)], [J11 (R) · J12 (L)], [26 N·m (hip/knee)],
      [RS02], [×5], [Waist yaw (×1); Arm J1 & J2 shoulders (×2 per arm)], [J13 (R) · J14 (L+W)], [8.5 N·m (waist)],
      [RS00], [×8], [Ankles (×2 per leg); Arm J3 & J4 elbows (×2 per arm)], [J11–J14], [Per limb profile],
      [EL05], [×4], [Wrist roll J7 (×2); Gryp mini grippers (×2)], [J13 (R) · J14 (L)], [2.5 N·m (J7 & hand)],
      [RS05], [×2], [Skul neck turn & nod (48 V hold until fused)], [Head USB-CAN], [0.5 N·m (bench only)],
    )
  ],
)

#pagebreak()

= Pelvis & Waist Yaw Subassembly

Assemble the pelvis halves, hip-pitch actuators, waist cage, and crossed-roller bearing on a clean bench before installing the chest frame.

#build-step(
  1,
  "Join Pelvis Halves, Seat Waist Cage & Torque Waist Hub",
  time: "45 min",
  difficulty: 2,
  parts: ("Pelvis Half ×2", "Waist Cage", "CRBS708", "Hub", "2× RS06", "RS02"),
  tools: ("2–3 mm hex", "Torque driver"),
  torque: "1.2 / 2.0 N·m",
  loctite: "243 (ring)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.3, step: 0.9)

    // Left/Right Pelvis Halves + RS06 hip-pitch motors
    iso-block((-2.7, -0.75, -1.6), (1.8, 1.5, 1.15), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-block((0.6, -0.75, -1.6), (1.8, 1.5, 1.15), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((-1.8, 0.0, -1.15), 0.60, 0.45, body-fill: c-bg, top-fill: c-surface, bolt-circle: 0.40, bolt-count: 6)
    iso-drum((1.5, 0.0, -1.15), 0.60, 0.45, body-fill: c-bg, top-fill: c-surface, bolt-circle: 0.40, bolt-count: 6)

    // Waist cage + RS02 below + IKO CRBS708 + Hub above
    iso-drum((-0.15, 0.0, -0.10), 1.25, 0.55, body-fill: c-surface, top-fill: c-raised, bore: 0.78, bolt-circle: 1.00, bolt-count: 8)
    iso-drum((-0.15, 0.0, -0.78), 0.78, 0.38, body-fill: c-bg, top-fill: c-surface, bore: 0.24)
    iso-drum((-0.15, 0.0, 0.85), 1.10, 0.24, body-fill: c-info, top-fill: c-bg, bore: 0.82)
    iso-drum((-0.15, 0.0, 1.50), 0.92, 0.38, body-fill: c-surface, top-fill: c-raised, bore: 0.30, bolt-circle: 0.64, bolt-count: 6)
    explode-line((-0.15, 0.0, 1.48), (-0.15, 0.0, 0.45), col: c-info)

    // ONE FLAME arrow on this page
    motion-arrow((1.05, 1.98), (1.05, 1.20), flame: true, label: "HUB · 2 N·m DRY")
    iso-fastener((-0.78, -0.40, 2.02), target-3d: (-0.78, -0.40, 1.88), len: 0.25, hex-tool: true)

    callout-tag((-2.65, 1.62), "1", from: iso(-0.15, 0.0, 1.68), text-label: "Hub + 6× M4×14 + 3× Ø4", side: "left")
    callout-tag((-2.65, 0.68), "2", from: iso(-0.15, 0.0, 0.98), text-label: "IKO CRBS708 + rings", side: "left")
    callout-tag((-2.65, -0.28), "3", from: iso(-0.15, 0.0, 0.15), text-label: "Cage + RS02 (9× M3×12)", side: "left")
    callout-tag((2.55, -1.10), "4", from: iso(1.5, 0.0, -0.95), text-label: "RS06 · 2 lowest empty", side: "right")
  }),
  actions: (
    [Slide one hip-pitch `RS06` into each `pelvis-half` from the centerline (lugs in channels). Secure from outside with `6 × M3×10` 12.9 FHCS at `1.2 N·m` with Loctite `243` and paint marks. *Leave the two lowest ring holes empty on purpose.*],
    [Join left and right `pelvis-half` tongues at `225°` and `315°` using `4 × M4×6` FHCS.],
    [Mount waist `RS02` into `waist-cage` from below (`9 × M3×12` FHCS from above). Seat `waist-cage` onto pelvis halves over `4 × Ø4` dowel pins and torque `8 × M4×16` 12.9 SHCS using the short leg of a `3 mm` hex key.],
    [Bench-stack outer ring → `IKO CRBS708` (`70×86×8`) → inner ring onto the waist hub (`10 × M3×8` FHCS). Drop hub into cage over `3 × Ø4` pins, torque `6 × M4×14` 12.9 to `2.0 N·m` *dry* crosswise, then fit outer ring (`12 × M2.5×8` FHCS, turning hub to reach under stop noses).],
  ),
  check: [Waist hub rotates smoothly `±45°` to crisp metal-on-metal cage stops with zero radial rock. All 6 paint marks on each hip-pitch ring align; cage plug notches face front and rear.],
)

#safety-callout("warn", "Cage Fillet & Waist Cover Order", [
  Verify the milled `3 mm` radius where every post meets the `9 mm` waist-cage flange—a sharp corner drops the structural margin below `1.5`. Confirm the pelvis bore matches your measured `RS06` pilot (`52.04 mm` nominal), and route both legs' flat cable strips around the cage *before* snapping the `45 g` ASA waist cover down from above.
])

#pagebreak()

= 6-DoF Legs ×2 (Thigh, Shin, Ankle & Stop Bars)

Build left and right legs identically (mirrored) on the bench before hanging them onto the pelvis hip-pitch outputs.

#build-step(
  2,
  "Assemble 6-DoF Legs, Crank 1 & Soft Stop Bars",
  time: "2.5 hrs",
  difficulty: 3,
  parts: ("Hip Arm", "Thighs", "Shin", "Foot", "4× RS06 + 2× RS00/leg", "GAR 6 UK", "Bars"),
  tools: ("2–3 mm hex", "Calipers"),
  torque: "Dry-fit motor bolts",
  loctite: "243 (M6/pins)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Panel A (Left): Orthographic leg stack (Hip arm -> Upper/Lower thigh -> Knee -> Shin)
    rect((-6.95, -1.85), (-2.65, 1.95), fill: c-surface, stroke: 0.6pt + c-text)
    content((-4.80, 1.68), text(font: mono-sb, size: 5.5pt, fill: c-text)[A · LEG STACK (4× RS06)])
    rect((-5.55, 0.90), (-4.05, 1.40), fill: c-raised, stroke: 0.7pt + c-text)
    circle((-4.80, 0.55), radius: 0.30, fill: c-bg, stroke: 0.65pt + c-info)
    rect((-5.35, -0.35), (-4.25, 0.25), fill: c-raised, stroke: 0.7pt + c-text)
    circle((-4.80, -0.68), radius: 0.30, fill: c-bg, stroke: 0.65pt + c-info)
    rect((-5.22, -1.55), (-4.38, -0.98), fill: c-raised, stroke: 0.7pt + c-text)
    content((-4.80, 1.15), text(font: mono, size: 4.9pt, fill: c-text)[HIP + 2×16])
    content((-4.80, -0.05), text(font: mono, size: 4.9pt, fill: c-text)[THIGH])
    content((-4.80, -1.28), text(font: mono, size: 4.9pt, fill: c-text)[SHIN])
    content((-3.55, -0.68), text(font: mono, size: 4.8pt, fill: c-info)[PLUG UP])

    // Panel B (Center): Bench-mount Crank 1 onto upper RS00 FIRST (ONE FLAME!)
    rect((-2.35, -1.85), (2.25, 1.95), fill: c-surface, stroke: 0.6pt + c-text)
    content((-0.05, 1.68), text(font: mono-sb, size: 5.5pt, fill: c-text)[B · CRANK 1 ON BENCH FIRST])
    iso-drum((-0.25, 0.0, -0.70), 0.72, 0.45, body-fill: c-bg, top-fill: c-raised, bore: 0.22, bolt-circle: 0.48, bolt-count: 6)
    iso-block((-0.60, -0.18, 0.40), (1.12, 0.36, 0.20), top-fill: c-raised, stroke-col: c-text)
    explode-line((-0.25, 0.0, 0.36), (-0.25, 0.0, -0.25), col: c-info)
    motion-arrow((0.88, 0.70), (0.88, -0.05), flame: true, label: "6× M3×8")
    content((-0.05, -1.52), text(font: mono, size: 5.0pt, fill: c-label)[Shin metal blocks these screws later!])

    // Panel C (Right): Ankle cross, igus bushings & GAR 6 UK rods
    rect((2.55, -1.85), (6.95, 1.95), fill: c-surface, stroke: 0.6pt + c-text)
    content((4.75, 1.68), text(font: mono-sb, size: 5.5pt, fill: c-text)[C · ANKLE & GAR 6 UK])
    rect((3.35, -1.25), (6.15, -0.88), fill: c-raised, stroke: 0.75pt + c-text)
    rect((4.20, -0.78), (5.30, -0.35), fill: c-surface, stroke: 0.65pt + c-info)
    line((3.90, -0.56), (5.60, -0.56), stroke: 1.2pt + c-text)
    line((4.15, -0.88), (4.15, 1.15), stroke: 1.1pt + c-text)
    line((5.35, -0.88), (5.35, 0.65), stroke: 1.1pt + c-text)
    circle((4.15, -0.88), radius: 0.12, fill: c-bg, stroke: 0.7pt + c-info)
    circle((5.35, -0.88), radius: 0.12, fill: c-bg, stroke: 0.7pt + c-info)
    content((4.75, 1.32), text(font: mono, size: 4.9pt, fill: c-info)[146.1 / 85.5 mm])
    content((4.75, -1.55), text(font: mono, size: 4.9pt, fill: c-label)[2× 14 mm bars + igus GFM-0810])
  }),
  actions: (
    [*Thigh:* Insert hip-turn `RS06` from outside (`2 mm` low, then up; plug front-outer `45°`; `8 × M3×14` FHCS) and knee `RS06` (plug UP; `8 × M3×14`). Bolt upper thigh to hip-turn (`3 × Ø4` pins, `6 × M4×16` 12.9 *now*—roll motor covers them). Fit hip-roll `RS06` into hip arm (`8 × M3×16` FHCS), seat `2 × 16 mm` bars, and bolt to upper thigh (`6 × M4×16` 12.9).],
    [*Shin & Crank 1:* Seat `3003-H14` bars (`16 mm` knee rear & `2×` under bridge; color-banded `14 mm` knee front & nose; `3 × Ø2` spring pins). *Bench-mount Crank 1 onto upper `RS00`* (`3 × Ø3` pins, `6 × M3×8` FHCS) before shin install. Mount upper (`3 × M3×14` 12.9) and lower (`4 × M3×14`) `RS00`, add Crank 2, and bolt shin to knee (`3 × Ø4` pins, `6 × M4×16` 12.9).],
    [*Ankle & Foot:* Press `igus GFM-0810` bushings (flanges toward cross), fit `2 × 14 mm` bars in foot, and capture cross with `Ø8` pins (`36/28/24 mm`, `3 × M3` set screws). Glue `M8` rod pins in foot, set `GAR 6 UK` rods (`146.1` / `85.5 mm`) with foot level (`M6×12`; cut Crank 2 screw to `11 mm`), and glue `5 mm` rubber sole.],
    [*Hang on Pelvis:* Wind `494 mm` flat hip cable coil (`< 45 mm` OD) into pelvis ring, fit `0.6 mm` ASA plate (`2 × M2×5`), seat `4 × Ø4×16` bars per half, tuck cable in hip-arm notch, and bolt leg (`3 × Ø4` pins, `6 × M4×16` 12.9).],
  ),
  check: [Verify stop-bar stickout with calipers: `11.0 mm` proud for `16 mm` bars, `9.0 mm` proud for color-banded `14 mm` bars. Ankle sweeps `41°` up / `25°` down / `±17°` roll with zero rod clash.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.45), (2.2, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    rect((-1.85, -0.45), (-1.25, 0.15), fill: c-raised, stroke: 0.65pt + c-text)
    rect((-1.77, -0.30), (-1.33, 0.35), fill: c-surface, stroke: 0.65pt + c-ok)
    rect((-1.77, 0.20), (-1.33, 0.35), fill: c-info, stroke: none)
    content((-1.05, 0.10), anchor: "west", text(font: mono-m, size: 5.5pt, fill: c-ok)[14 mm BAND · 9 mm PROUD])
    content((-1.05, -0.22), anchor: "west", text(font: mono, size: 5.0pt, fill: c-label)[Ankle side & knee front/nose])
  }),
  [Fit color-banded `14 mm` bars into ankle side and knee front/nose pockets (`9 mm` proud).],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.45), (2.2, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    rect((-1.85, -0.45), (-1.25, 0.15), fill: c-raised, stroke: 0.65pt + c-text)
    rect((-1.77, -0.30), (-1.33, 0.56), fill: c-surface, stroke: 0.75pt + c-fault)
    content((-1.05, 0.10), anchor: "west", text(font: mono-m, size: 5.5pt, fill: c-fault)[16 mm IN ANKLE · HITS 11°])
    content((-1.05, -0.22), anchor: "west", text(font: mono, size: 5.0pt, fill: c-fault)[Premature stop while walking])
  }),
  [Never put a `16 mm` bar in an ankle side pocket—it strikes `6°` early during walking.],
)

#pagebreak()

= Chest Frame, `nerv` Board & 48 V Battery Bay

Assemble the 7075 chest frame on the bench, bolt the deck to the waist hub *before* installing internal electronics or the battery, and verify all high-voltage isolation barriers.

#build-step(
  3,
  "Build 7075 Chest Frame, Mount nerv & Fit 48 V Battery Bay",
  time: "1.5 hrs",
  difficulty: 2,
  parts: ("Uprights", "Deck", "Angles", "Neck Brkt", "Handle", "nerv", "2× HCF80", "Weipu"),
  tools: ("2–4 mm hex", "Deburr tool"),
  torque: "Fuse ≤ 1.2 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.3, step: 0.9)

    // Chest Deck + Rear/Front 7075 uprights + Neck bracket & hoist handle
    iso-block((-1.95, -0.90, -1.65), (3.10, 1.80, 0.26), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-block((-1.85, 0.62, -1.38), (2.90, 0.24, 2.35), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-block((-1.85, -0.86, -1.38), (2.90, 0.26, 2.35), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-block((-1.55, -0.74, 1.00), (2.30, 1.48, 0.20), top-fill: c-raised, stroke-col: c-text)
    iso-block((-0.78, 0.30, 1.20), (0.80, 0.28, 0.38), top-fill: c-surface, stroke-col: c-info)

    // Nerv 90x75 PCB on 8 mm front spacers
    iso-block((-1.15, -1.30, -0.68), (1.70, 0.14, 1.32), top-fill: c-bg, right-fill: c-surface, left-fill: c-bg, stroke-col: c-info, stroke-w: 0.85pt)
    content(iso(-0.30, -1.34, -0.02), text(font: mono-m, size: 5.5pt, fill: c-info)[nerv])

    // Two TE HCF80 4.7 Ω brake resistors on rear upright
    iso-block((-1.35, 0.90, 0.08), (0.95, 0.18, 0.65), top-fill: c-raised, stroke-col: c-label)
    iso-block((-0.25, 0.90, 0.08), (0.95, 0.18, 0.65), top-fill: c-raised, stroke-col: c-label)

    // 48V 12S Battery sliding in from side (ONE FLAME arrow on page!)
    iso-block((3.25, -0.45, -1.45), (1.35, 0.85, 1.55), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
    content(iso(3.92, -0.48, -0.68), text(font: mono-m, size: 5.1pt, fill: c-text)[48 V 12S])
    motion-arrow(iso(3.15, 0.0, -0.55), iso(1.55, 0.0, -0.55), flame: true, label: "SIDE-LOAD")

    callout-tag((-2.85, 1.48), "1", from: iso(-0.78, 0.30, 1.40), text-label: "Neck brkt + hoist handle", side: "left")
    callout-tag((-2.85, 0.35), "2", from: iso(-1.15, -1.30, 0.15), text-label: "nerv on 8 mm spacers", side: "left")
    callout-tag((-2.85, -1.10), "3", from: iso(-1.65, -0.90, -1.52), text-label: "8× M4 deck-to-hub FIRST", side: "left")
    callout-tag((1.05, 2.08), "4", from: iso(0.55, 0.90, 0.45), text-label: "2× HCF80 4.7 Ω + Weipu", side: "right")
  }),
  actions: (
    [Hand-round the front upright's upper wire window edges (`z = 270–308 mm`) to `~2 mm` radius so shoulder cables never chafe. Assemble deck, `4 × 6061` angles (`16 × M4`, nuts inside), front/rear 7075 uprights, neck bracket (`M5×18` front), and 7075 hoist handle (`M5×30` rear).],
    [*Bolt the chest frame onto the waist hub from above* (`8 × M4`) *before* mounting `nerv` or inserting the battery—both cover those fastener heads.],
    [Mount the `48 → 16.8 V` head buck and Schurter `0031.1622` fuse (`2 × M3×8`; nut `≤ 1.2 N·m`) behind the front upright, and `nerv` (`90 × 75 mm`) on `8 mm` front spacers (`5 mm` rear clearance). Bolt `2 × TE HCF80` (`4.7 Ω`) brake resistors flat on the rear upright's upper half.],
    [Install the Weipu `SP1312/S2` rear charge socket on `cnc-socket-bracket` with the `1 mm` bent plastic `cnc-socket-shield` (`2 × M3×16` + `6 mm` spacers) separating heat-shrunk solder tabs from the `48 V` pack (`≤ 145 × 120 × 40 mm`). Leave pack out until Step 07 covers are fitted.],
  ),
  check: [Zero sharp fastener tips enter the `150 × 125 × 45 mm` battery bay. `cnc-socket-shield` keeps `5.5 mm` behind Weipu tabs and `2.5 mm` ahead of pack. Deck-to-hub M4 screws torqued and marked.],
)

#safety-callout("danger", "Charging Path & Battery Removal Protocol", [
  Wire Weipu `SP1312/S2` through the Schurter fuse *directly to the 12S pack's BMS charge port*—never back-feed through the `XT60` discharge lead, and never tie charging minus to `nerv` `GND`. Charge *only* with the external battery cut-off OPEN. To remove the pack for service, rest the raised arm (`J1` straight out sideways, `±5°` of hanging plane) on a fixed strap or stand before undoing battery straps.
])

#pagebreak()

= 5-DoF Arms ×2 & `gryp` Mini Grippers

Build the right and left `Lymb Mini` 5-DoF arms and bolt the `EL05` `chuk` quick-release couplings and `gryp` mini parallel grippers onto each wrist.

#build-step(
  4,
  "Assemble 5-DoF Arms, J2 Soft Stops & gryp Hands",
  time: "2.5 hrs",
  difficulty: 3,
  parts: ("Shldr Plate", "Parts 2–5", "2×RS02 + 2×RS00 + EL05", "J2 Pin", "Chuk", "Gryp"),
  tools: ("2–3 & 10 mm hex", "Torque wrench"),
  torque: "2.9 / 25 / 1.5 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Clean horizontal exploded orthographic elevation of 5-DoF arm + Chuk + Gryp
    // Shoulder plate + J1 RS02
    rect((-6.85, -0.85), (-6.42, 0.85), fill: c-raised, stroke: 0.75pt + c-text)
    circle((-5.75, 0.0), radius: 0.52, fill: c-surface, stroke: 0.75pt + c-text)
    content((-5.75, 0.0), text(font: mono-m, size: 5.2pt, fill: c-text)[J1\ RS02])
    line((-6.42, 0.0), (-6.27, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    // Part 2 clevis + J2 RS02 + M16x1 bearing pin (ONE FLAME!)
    rect((-4.85, -0.68), (-3.45, 0.68), fill: c-raised, stroke: 0.75pt + c-text)
    circle((-4.15, 0.0), radius: 0.45, fill: c-bg, stroke: 0.7pt + c-info)
    content((-4.15, 0.0), text(font: mono, size: 5.0pt, fill: c-info)[J2])
    motion-arrow((-4.15, 1.55), (-4.15, 0.74), flame: true, label: "M16×1 · 25 N·m")
    line((-5.23, 0.0), (-4.85, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    // Part 3 cup + J3 RS00 + Part 4 + J4 RS00
    rect((-2.95, -0.52), (-1.75, 0.52), fill: c-surface, stroke: 0.7pt + c-text)
    content((-2.35, 0.0), text(font: mono, size: 5.0pt, fill: c-text)[P3 · J3\ RS00])
    line((-3.45, 0.0), (-2.95, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    rect((-1.25, -0.48), (-0.05, 0.48), fill: c-raised, stroke: 0.7pt + c-text)
    content((-0.65, 0.0), text(font: mono, size: 5.0pt, fill: c-text)[P4 · J4\ RS00])
    line((-1.75, 0.0), (-1.25, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    // Handed Part 5 + J7 EL05 + Spacer + Chuk EL05 + Gryp parallel jaws
    rect((0.45, -0.46), (2.15, 0.46), fill: c-surface, stroke: 0.7pt + c-text)
    content((1.30, 0.0), text(font: mono, size: 4.9pt, fill: c-text)[P5 (L/R) \ J7 EL05])
    line((-0.05, 0.0), (0.45, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    rect((2.65, -0.48), (3.35, 0.48), fill: c-raised, stroke: 0.75pt + c-info)
    content((3.00, 0.0), text(font: mono, size: 4.8pt, fill: c-info)[CHUK])
    line((2.15, 0.0), (2.65, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    // Gryp body + twin parallel jaws
    rect((3.95, -0.42), (5.35, 0.42), fill: c-surface, stroke: 0.75pt + c-text)
    content((4.65, 0.0), text(font: mono-m, size: 5.2pt, fill: c-text)[GRYP])
    rect((5.35, 0.16), (6.45, 0.36), fill: c-raised, stroke: 0.65pt + c-text)
    rect((5.35, -0.36), (6.45, -0.16), fill: c-raised, stroke: 0.65pt + c-text)
    line((3.35, 0.0), (3.95, 0.0), stroke: (paint: c-line-hi, dash: (2pt, 1.5pt)))

    callout-tag((-6.60, -1.52), "1", from: (-6.60, -0.85), text-label: "Shldr 2.9 N·m + paint", side: "right")
    callout-tag((-1.75, 1.48), "2", from: (-3.45, 0.55), text-label: "J2 soft 3003-O arcs + lid", side: "right")
    callout-tag((0.85, -1.52), "3", from: (0.85, -0.42), text-label: "Check L/R P5 & J4 stop", side: "right")
    callout-tag((6.45, 1.48), "4", from: (4.65, 0.42), text-label: "M4 cut 41.4 · M3 cut 9.0", side: "left")
  }),
  actions: (
    [*Shoulder & J1:* Tape all wire-touching edges. Bolt `J1` `RS02` behind shoulder plate (`9 × M3×12` FHCS). Pin `42CrMo4` J1 stop block (`2 × Ø4×10`) and bolt plate + block onto chest uprights *oil-free* with Loctite `243` (`1.5 → 2.9 N·m`, paint-mark all 8 heads). Coil `585 mm` bare wires on plate, feed Part 2 slot, and bolt Part 2 (`3 × Ø4`, `6 × M4×20`; rotate left `J1` `60°` first).],
    [*Upper Arm & J2 Pin:* Press cut `7 mm` `20×23` bush into Part 2 rear cheek and `4 × Ø3` pins into cup. Mount `J3` `RS00` in cup (`6 × M3×10`), `J2` `RS02` on front plate (`7 × M3×12`), and join (`2 × M3×12`, `2 × M3×8` posts). Slide into Part 2, fit rear plate, start `J2`'s `6 × M4×12` loosely, torque `M16×1` pin (`10 mm` hex, Loctite `243`, `25 N·m` + paint mark), then tighten `J2`. Seat `2 × 3003-O` J2 arcs under lid and coil `310 mm` wire through pin.],
    [*Elbow, Forearm & J7:* Bolt Part 4 onto `J3` (`6 × M3×18`), mount `J4` `RS00` (`4 × M3×8`), and fit *handed* J4 stop ring (`2 × Ø3`, `5 × M3×6`) + `2 × 3003-O` elbow pieces. Mount `EL05` `J7` onto *handed* Part 5 (`4 × M3×16`), add clip/saddle, and torque Part 5 onto `J4` (`6 × M3×12`, Loctite `243`, `0.8 → 1.5 N·m`).],
    [*Wrist `chuk` & `gryp` Mini:* Wrap `420 mm` wire round `J7` spacer (same direction both arms), solder to `chuk` `EL05` pins, and mount with `6 × M4` cut to `41.4 mm`. Bolt `gryp` mini plate using `8 × M3×10` FHCS *cut to `9.0 mm`* (full `10 mm` hits motor). Keep hands off until Step 07.],
  ),
  check: [Full smooth manual travel with zero wire tension: `J1` `-80°/+185°`, `J2` `-12.5°/-190.5°`, `J3` `±137°`, `J4` `+6°/+113°`. Handed Part 5 & J4 stop rings match L/R marks.],
)

#safety-callout("info", "Shoulder Hit Counter & J4/J7 Power Hold", [
  Replace all eight shoulder-plate M4 screws after `300` J1 hard-stop hits, any hard fall, or any shifted paint mark. Per `DECISIONS.md`, `J4`, `J7`, and `gryp` stay unpowered from `nerv`'s arm ports until thin-wire overcurrent protection is finalized (test only on a current-limited bench supply).
])

#pagebreak()

= 2-DoF Neck & `skul` Head (`chuk` Coupling)

Assemble the `skul` head and 2-DoF `RS05` neck on the bench, seal the chest neck wire slot against water ingress, and verify the `+45°` bayonet lock with power disconnected.

#build-step(
  5,
  "Assemble 2-DoF Skul Neck, Orin Nano & Chest Chuk",
  time: "1.5 hrs",
  difficulty: 2,
  parts: ("Chest Chuk", "Neck Tray", "2× RS05", "Orin Nano", "2× Cams", "4S Pack"),
  tools: ("1.5–2.5 mm hex", "Silicone", "Meter"),
  torque: "0.6 / 0.2 / 0.8 N·m",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.3, step: 0.9)

    // Bottom: Chest Neck Plate + arm-chest-lathe Chuk + sealed wire slot
    iso-block((-1.70, -0.95, -2.05), (3.40, 1.90, 0.22), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-drum((0, 0, -1.80), 0.98, 0.32, body-fill: c-surface, top-fill: c-raised, bore: 0.30, bolt-circle: 0.68, bolt-count: 6)

    // Middle: Neck plate + RS05 turn + tray + RS05 nod + L/R arms
    iso-drum((0, 0, -0.78), 0.80, 0.18, body-fill: c-surface, top-fill: c-raised, bore: 0.22)
    iso-drum((0, 0, -0.58), 0.58, 0.38, body-fill: c-bg, top-fill: c-surface)
    iso-block((-0.72, -0.50, -0.15), (1.44, 1.00, 0.28), top-fill: c-raised, stroke-col: c-text)
    iso-drum((0, 0, 0.15), 0.52, 0.34, body-fill: c-surface, top-fill: c-raised)
    iso-block((-0.96, -0.32, 0.22), (0.22, 0.70, 0.84), top-fill: c-raised, stroke-col: c-text)
    iso-block((0.74, -0.32, 0.22), (0.22, 0.70, 0.84), top-fill: c-raised, stroke-col: c-text)

    // Top: Jetson Orin Nano + Exploded Front/Rear Skul Shells
    iso-block((-0.86, -0.52, 1.12), (1.72, 1.04, 0.20), top-fill: c-info, right-fill: c-surface, left-fill: c-bg)
    iso-block((-1.02, -1.98, 0.65), (2.04, 0.60, 1.32), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    iso-block((-1.02, 1.38, 0.65), (2.04, 0.60, 1.32), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg)
    circle(iso(-0.38, -2.02, 1.28), radius: 0.11, fill: c-bg, stroke: 0.7pt + c-info)
    circle(iso(0.38, -2.02, 1.28), radius: 0.11, fill: c-bg, stroke: 0.7pt + c-info)

    explode-line((0, 0, -0.80), (0, 0, -1.46), col: c-info)
    explode-line((0, -1.35, 1.26), (0, -0.55, 1.26), col: c-line-hi)
    explode-line((0, 1.35, 1.26), (0, 0.55, 1.26), col: c-line-hi)

    // ONE FLAME ON PAGE: +45 deg bayonet lock arc at neck Chuk
    arc((0, -1.08), start: 210deg, stop: 330deg, radius: (1.45, 0.54), anchor: "origin", stroke: (paint: c-sel, thickness: 1.35pt), mark: (end: ">", fill: c-sel, size: 0.18))
    content((2.35, -1.35), anchor: "west", text(font: mono-m, size: 5.8pt, fill: c-sel)[+45° LOCK · PACK OUT])

    callout-tag((-2.85, 1.52), "1", from: iso(-0.86, -0.52, 1.25), text-label: "Orin (4× M2.5×8 springs)", side: "left")
    callout-tag((-2.85, 0.35), "2", from: iso(-0.96, -0.32, 0.65), text-label: "2× RS05 · shim ≤ 0.05", side: "left")
    callout-tag((-2.85, -1.48), "3", from: iso(-0.80, -0.50, -1.92), text-label: "Neutral silicone seal", side: "left")
    callout-tag((2.65, 1.52), "4", from: iso(0.85, 1.65, 1.40), text-label: "Split 4S pack (200 mm)", side: "right")
  }),
  actions: (
    [*Chest `chuk` & Water Seal:* Feed 7 neck wires (`90°` GND ×2, `270°` `16.8 V` ×2, `150°` outer GND, `330°` USB `D-` inside / `D+` outside; `210°` empty) through the flat neck plate slot. Bolt `arm-chest-lathe` `chuk` (short button, `6 × M4` on `Ø24 mm`), check `> 10 MΩ`, and seal slot from below with *neutral-cure silicone* flush to `-0.5 mm` (never acid-cure or proud).],
    [*2-DoF Neck:* Bolt `chuk` plate onto turn `RS05` (`4 × M3×12` FHCS + low M3 stop). Fit right-arm pin to tray from inside (`M4×8` FHCS) before nod motor. Mount tray in neck cover (`6 × M4×8`, `0.6 N·m`; `2 × M3×4` seat screws, `0.2 N·m`—*never longer*). Fit nod `RS05`, torque left (`0.4 → 0.8 N·m`), shim right gap `≤ 0.05 mm`, and bolt L/R arms (`4 × M4×8`, steel sleeves + `12×14` bush).],
    [*Head Electronics & Split 4S Pack:* Mount Jetson Orin Nano on `4 × M2.5×8` posts (`3.2 mm` spring height). Fit `2 × RPi v2` cams (plugs UP), speaker (silicone), Adafruit `3006` amp, `2 × 3421` mics, and USB-CAN in front shell (`8 × 2.0×6`). Glue front 4S battery holder, mount front shell (`2 × M3×16`), coil `~200 mm` wire in `2.5` flat turns on left USB block, plug battery *last*, and snap rear shell straight forward (`2 × M3×20`).],
    [*Bayonet Lock:* Solder the 5 neck-ring wires (`2× GND`, `16.8 V`, `USB D-/D+`), seat gold ring `0–0.2 mm` under rest face, verify `±70°` yaw / `20°` down / `19°` back by hand, then drop `skul` into chest `chuk` (`+45°` lock, pack unplugged).],
  ),
  check: [Neck sweeps `±70°` yaw and `+20°/-19°` nod with zero rubbing or taut wires. Neutral silicone seals slot cleanly below rest face. Head locks solidly with zero rock.],
)

#safety-callout("warn", "Live 16.8 V Neck Contacts & Head Handling Rule", [
  Contact `270°` carries `16.8 V` whenever the chest pack is connected—even with all motor ports off—and the head's 4S pack keeps `16.8 V` live on its own ring with no diode in line. Always unplug the pack before mating or removing `skul`, cap an empty neck immediately, and *never lift Rook Mini by the head*.
])

#pagebreak()

= 4-Bus CAN & Power Harness Routing

Wire all 27 actuators across `nerv`'s four `XT30(2+2)` ports plus the head USB-CAN adapter, keeping every joint loop flat and strain-relieved before fitting covers.

#build-step(
  6,
  "Terminate 4-Bus CAN & Power Harness, Hip Coils & Clips",
  time: "2.0 hrs",
  difficulty: 3,
  parts: ("nerv J1–J14", "27× XT30(2+2)-F", "16/20/26 AWG", "4× Clips/leg"),
  tools: ("Crimper", "Multimeter", "2.5 mm ties"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.2, step: 0.9)

    // Center block: nerv 90x75 board (widened slightly so all text sits comfortably inside)
    rect((-2.25, -1.15), (2.25, 1.15), fill: c-surface, stroke: 0.9pt + c-text)
    content((0, 0.82), text(font: mono-sb, size: 6.8pt, fill: c-text)[nerv · 90 × 75 mm])
    content((0, 0.40), text(font: mono, size: 5.3pt, fill: c-label)[STM32H723 · 4× 1 Mbit/s CAN])
    content((0, -0.04), text(font: mono, size: 5.1pt, fill: c-info)[J1 XT60 ← 58 V Cut-Off ← 12S Pack])
    content((0, -0.44), text(font: mono, size: 5.1pt, fill: c-label)[J2 48→16.8 V · J3 USB-C → Orin])
    content((0, -0.84), text(font: mono, size: 5.1pt, fill: c-label)[F3 Brake → 2× TE HCF80 4.7 Ω])

    // Left ports: J14 & J12
    line((-2.25, 0.58), (-3.45, 0.58), stroke: 1.0pt + c-info)
    rect((-7.05, 0.10), (-3.45, 1.06), fill: c-bg, stroke: 0.65pt + c-info)
    content((-5.25, 0.76), text(font: mono-m, size: 5.5pt, fill: c-text)[J14 · L ARM + WAIST])
    content((-5.25, 0.36), text(font: mono, size: 5.0pt, fill: c-label)[7 Motors · 12.5 A / 30 A])

    line((-2.25, -0.58), (-3.45, -0.58), stroke: 1.0pt + c-info)
    rect((-7.05, -1.06), (-3.45, -0.10), fill: c-bg, stroke: 0.65pt + c-info)
    content((-5.25, -0.40), text(font: mono-m, size: 5.5pt, fill: c-text)[J12 · LEFT LEG])
    content((-5.25, -0.80), text(font: mono, size: 5.0pt, fill: c-label)[4×RS06+2×RS00 · 17.9/52 A])

    // Right ports: J13 & J11
    line((2.25, 0.58), (3.45, 0.58), stroke: 1.0pt + c-info)
    rect((3.45, 0.10), (7.05, 1.06), fill: c-bg, stroke: 0.65pt + c-info)
    content((5.25, 0.76), text(font: mono-m, size: 5.5pt, fill: c-text)[J13 · R ARM (+GRYP)])
    content((5.25, 0.36), text(font: mono, size: 5.0pt, fill: c-label)[6 Motors · 12.5 A / 30 A])

    line((2.25, -0.58), (3.45, -0.58), stroke: 1.0pt + c-info)
    rect((3.45, -1.06), (7.05, -0.10), fill: c-bg, stroke: 0.65pt + c-info)
    content((5.25, -0.40), text(font: mono-m, size: 5.5pt, fill: c-text)[J11 · RIGHT LEG])
    content((5.25, -0.80), text(font: mono, size: 5.0pt, fill: c-label)[4×RS06+2×RS00 · 17.9/52 A])

    // Top: Head USB-CAN note
    line((0, 1.15), (0, 1.56), stroke: 0.8pt + c-label)
    rect((-3.15, 1.56), (3.15, 2.08), fill: c-bg, stroke: 0.55pt + c-line-hi)
    content((0, 1.82), text(font: mono, size: 5.3pt, fill: c-text)[SKUL HEAD · USB-C (J3) + 16.8 V (J2) · 2× RS05 ON HEAD USB-CAN])

    // Bottom: ONE FLAME ON PAGE — Hardware STOP_NC fail-safe E-stop loop (J4)
    line((0, -1.15), (0, -1.58), stroke: (paint: c-sel, thickness: 1.4pt), mark: (end: ">", fill: c-sel, size: 0.16))
    rect((-3.35, -2.10), (3.35, -1.58), fill: c-bg, stroke: 0.9pt + c-sel)
    content((0, -1.84), text(font: mono-m, size: 5.5pt, fill: c-sel)[J4 HARDWARE STOP_NC · LATCHING E-STOP (OPEN = TRIP)])
  }),
  actions: (
    [*Beep every harness first:* Check every newly crimped `XT30(2+2)-F` pin against every other pin (`Pin 1: +48 V`, `Pin 2: GND`, `Pin 3: CAN_L`, `Pin 4: CAN_H`) and chassis (`> 10 MΩ`). Slide all `4` ASA clips onto bare leg wires *before* crimping.],
    [*Leg Cables (`J11` / `J12`):* Tape `0.8 m` `M22759/32-16` & `26 AWG` ETFE flat every `40 mm` (`4.4 × 1.8 mm`; marks at `130` & `+494 mm`). From hip-arm notch, route to roll motor upper plug where `16 AWG` silicone leg bus starts. Anchor clips on roll motor (top, `2.5 mm` tie), thigh ring (`M2.5×6`), knee (`40°` fwd, leave `85 mm`), and upper ankle (`35°` rear).],
    [*Arm & Waist Cables (`J13` / `J14`):* Route `16/20 AWG` ETFE + `26 AWG` CAN through shoulder coil (`585 mm`), J2 pin coil (`310 mm`), and J7 spacer wrap (`420 mm`). Daisy-chain waist `RS02` on `J14`. Keep neck `RS05` 48 V off `J13` until fused.],
    [*E-Stop & USB (`J3` / `J4`):* Plug latching E-stop (`STOP_NC`, closed = RUN, open = instant hardware trip) into `J4` with slack loop clear of floor; route `J3` USB-C up through neck slot to Jetson Orin Nano.],
  ),
  check: [Every joint swept stop-to-stop by hand with zero pinch, pull, or exposed wire. All 4 port plugs seated flush; continuity confirmed on `STOP_NC` only when E-stop is twisted out.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.45), (2.2, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    for k in range(4) {
      let x = -1.85 + k * 0.30
      circle((x, 0.0), radius: 0.11, fill: c-surface, stroke: 0.65pt + c-ok)
    }
    content((-0.65, 0.10), anchor: "west", text(font: mono-m, size: 5.5pt, fill: c-ok)[FLAT 4-WIRE STRIP])
    content((-0.65, -0.22), anchor: "west", text(font: mono, size: 5.0pt, fill: c-label)[6.8 × 2.2 mm · 1.2 mm air])
  }),
  [Lay power and CAN wires flat side-by-side inside the 4 ASA clips; cap any empty `chuk` port.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.45), (2.2, 0.45), fill: c-bg, stroke: 0.6pt + c-line-hi)
    circle((-1.55, 0.11), radius: 0.12, fill: c-surface, stroke: 0.7pt + c-fault)
    circle((-1.32, -0.09), radius: 0.12, fill: c-surface, stroke: 0.7pt + c-fault)
    circle((-1.78, -0.09), radius: 0.12, fill: c-surface, stroke: 0.7pt + c-fault)
    circle((-1.55, -0.20), radius: 0.12, fill: c-surface, stroke: 0.7pt + c-fault)
    content((-0.95, 0.10), anchor: "west", text(font: mono-m, size: 5.5pt, fill: c-fault)[ROUND BUNDLE PINCH])
    content((-0.95, -0.22), anchor: "west", text(font: mono, size: 5.0pt, fill: c-fault)[Chafes cover / trips 52 A])
  }),
  [Never twist leg wires into a round bundle behind the knee or leave open `16.8 V` neck contacts bare.],
)

#pagebreak()

= M3 & M2.5 Printed Shells (White or Black ASA)

Install the `1.8 mm` wall ASA shells, TPU `95A` ankle sleeves, and two-piece sneakers in strict sequence so no shell blocks a subsequent fastener or seam.

#build-step(
  7,
  "Install ASA Body Shells, TPU Ankle Sleeves & Hatch",
  time: "1.5 hrs",
  difficulty: 1,
  parts: ("ASA Shells (1.94 kg)", "2× TPU Socks", "2× Sneakers", "M3/M2.5 FHCS"),
  tools: ("1.5–2.0 mm hex", "Spudger"),
  torque: "Snug (plastic/metal)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.2, step: 0.9)

    // Panel A (Left): Leg shell install sequence (1..9)
    rect((-6.95, -1.85), (-2.55, 1.95), fill: c-surface, stroke: 0.6pt + c-text)
    content((-4.75, 1.68), text(font: mono-sb, size: 5.5pt, fill: c-text)[A · LEG SHELL ORDER (1–9)])
    rect((-6.55, 0.92), (-2.95, 1.38), fill: c-raised, stroke: 0.65pt + c-text)
    content((-4.75, 1.15), text(font: mono, size: 4.9pt, fill: c-text)[1–2 · HIP & HIP ARM])
    rect((-6.55, 0.28), (-2.95, 0.78), fill: c-raised, stroke: 0.65pt + c-text)
    content((-4.75, 0.53), text(font: mono, size: 4.9pt, fill: c-text)[3 · UPPER THIGH (M2.5×14)])
    rect((-6.55, -0.45), (-2.95, 0.14), fill: c-bg, stroke: 0.65pt + c-info)
    content((-4.75, -0.15), text(font: mono, size: 4.9pt, fill: c-info)[5–8 · CALF & LOWER THIGH])
    rect((-6.55, -1.00), (-2.95, -0.58), fill: c-raised, stroke: 0.65pt + c-info)
    content((-4.75, -0.79), text(font: mono, size: 4.8pt, fill: c-info)[4 · TPU 95A ANKLE SOCK])
    rect((-6.55, -1.62), (-2.95, -1.14), fill: c-raised, stroke: 0.65pt + c-text)
    content((-4.75, -1.38), text(font: mono, size: 4.9pt, fill: c-text)[9 · SNEAKER (2× M2.5×12)])

    // Panel B (Center): Rear calf cable-tuck detail (ONE FLAME!)
    rect((-2.25, -1.85), (2.25, 1.95), fill: c-surface, stroke: 0.6pt + c-text)
    content((0.0, 1.68), text(font: mono-sb, size: 5.5pt, fill: c-text)[B · CALF REAR CABLE TUCK])
    circle((-0.45, 0.05), radius: 0.72, fill: c-raised, stroke: 0.75pt + c-text)
    content((-0.45, 0.05), text(font: mono, size: 5.0pt, fill: c-text)[KNEE\ RS06])
    // Cable pressed against motor while rear calf shell slides in
    arc((-0.45, 0.05), start: -55deg, stop: 55deg, radius: 0.85, anchor: "origin", stroke: 1.3pt + c-info)
    rect((1.05, -0.95), (1.75, 1.05), fill: c-bg, stroke: 0.75pt + c-text)
    motion-arrow((1.00, 0.05), (0.48, 0.05), flame: true, label: "TUCK")
    content((0.0, -1.48), text(font: mono, size: 4.9pt, fill: c-label)[Release cable into inner ring notch])

    // Panel C (Right): Chest shells + side battery hatch (10..12)
    rect((2.55, -1.85), (6.95, 1.95), fill: c-surface, stroke: 0.6pt + c-text)
    content((4.75, 1.68), text(font: mono-sb, size: 5.5pt, fill: c-text)[C · CHEST & HATCH (10–12)])
    rect((3.35, -0.75), (5.55, 1.05), fill: c-raised, stroke: 0.75pt + c-text)
    content((4.45, 0.35), text(font: mono-m, size: 5.2pt, fill: c-text)[10 · CHEST])
    content((4.45, -0.05), text(font: mono, size: 4.9pt, fill: c-label)[4× M3×10 below])
    content((4.45, -0.45), text(font: mono, size: 4.9pt, fill: c-info)[r = 38.5 collar])
    rect((5.95, -0.45), (6.45, 0.85), fill: c-bg, stroke: 0.75pt + c-info)
    line((5.55, 0.20), (5.95, 0.20), stroke: (paint: c-info, dash: (2pt, 1.5pt)))
    content((6.20, -0.80), text(font: mono, size: 4.8pt, fill: c-info)[12·HATCH])
    content((4.75, -1.52), text(font: mono, size: 4.9pt, fill: c-label)[11 · Arm shells → 13 · Hands/Head last])
  }),
  actions: (
    [*Hips & Upper Thigh:* Fit hip front/rear shells straight on (`2 × M3×8` FHCS each from below; swing leg forward for front). Fit hip-arm outer then inner (`leg ≥ 20°` out; `M2.5×16` rear, `2 × M2.5×8` front). Fit upper thigh rear then front (`2 × M2.5×14` inner leg).],
    [*Ankle Sleeve, Calf, Lower Thigh & Shoe:* Pull `TPU 95A` ankle sleeve over foot and seat bead in calf groove (loose in shoe). Press leg cable against knee motor while fitting *calf rear* (`3 × M2.5×8`), then release into inner ring notch. Fit *lower thigh rear* (`1 × M2.5×8`) → *calf front* (`3 × M2.5×8`) → *lower thigh front* (knee `≥ 90°`, `2 × M2.5×8`). Toes down: fit sneaker rear from behind, front from above (`+5 mm` fwd then back; `2 × M2.5×12` from below).],
    [*Chest & Arms:* Fit chest strip behind handle, rear half, then front half (`4 × M3×10` from below). On each arm, fit in order: *shoulder* front/rear snaps → *upper arm* shell & lid (`J2 ≤ -135°`, `2 × M2.5×10`) → *elbow* shell, lid & cap (straight, `1 × M2.5×10`) → *forearm* shell (`113°`) & lid (`6°`, `1 × M2.5×10`).],
    [*Battery, Hands & Head Last:* With arm lifted and braced, insert `48 V 12S` pack, strap down, and close side hatch (`2 × M2.5×6` FHCS). Attach `gryp` hands and `skul` head *last*, with battery cut-off open and pack unplugged.],
  ),
  check: [Neck collar rim (`r = 38.5 mm`) holds `~1.0 mm` radial clearance around `skul` foot (`r = 37.5 mm`) with zero rub. Every leg and arm seam clears over full manual travel.],
)

#safety-callout("info", "Shell Material & Finish Reference", [
  Print body/limb/head covers in white or black ASA (`~1.94 kg` net; `1.8 mm` wall), ankle sleeves and gripper pads in TPU `95A` (`26 g`), and `gryp` mini jaws/shells in PA12 (`74 g`). Confirm zero loose fasteners before beginning Step 08 commissioning.
])

#pagebreak()

= Commissioning: `PRE_SESSION`, Proof-Off & Joint Zeroing

*No motor receives power until every meter reading, hoist gauge check, and software limit below passes.* Print one copy of `PRE_SESSION.md` per session and record all values with two operators present.

#build-step(
  8,
  "Execute Q1 & Port Checks, 10 s Proof-Off & Knee Zeroing",
  time: "45 min",
  difficulty: 3,
  parts: ("Rook Mini", "40/50 mm Gauge", "XT60 Test Lead", "15 V / 0.5 A Supply"),
  tools: ("Multimeter", "1 m Straightedge", "USB-C Host"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -1.9, 1.9, step: 0.9)

    // Panel A: Q1 Two-Reading Gate
    rect((-6.95, -1.75), (-2.45, 1.75), fill: c-surface, stroke: 0.65pt + c-info)
    content((-4.7, 1.48), text(font: mono-sb, size: 5.8pt, fill: c-info)[A · Q1 TWO-READING GATE])
    content((-4.7, 1.08), text(font: mono, size: 5.0pt, fill: c-label)[Pack out ≥10 min · J2 UNPLUGGED])
    rect((-6.60, 0.18), (-2.80, 0.84), fill: c-bg, stroke: 0.5pt + c-line-hi)
    content((-4.7, 0.62), text(font: mono-m, size: 5.1pt, fill: c-text)[1. Diode (no supply): A→B 0.3–0.7 V])
    content((-4.7, 0.34), text(font: mono, size: 4.9pt, fill: c-label)[Reverse B→A: OPEN or > 1.5 V (30 s)])
    rect((-6.60, -0.78), (-2.80, -0.06), fill: c-bg, stroke: 0.5pt + c-line-hi)
    content((-4.7, -0.30), text(font: mono-m, size: 5.1pt, fill: c-text)[2. 15 V / 0.5 A on J1: B–GND ≈ 15 V])
    content((-4.7, -0.58), text(font: mono, size: 4.9pt, fill: c-ok)[A–B (5 s): < 0.05 V PASS · >0.3 FAIL])
    content((-4.7, -1.30), text(font: mono, size: 5.0pt, fill: c-label)[A = Test Lead (+) · B = Upper F2])

    // Panel B: J11-J14 Port MOSFET Check + 10 s Proof-Off (ONE FLAME!)
    rect((-2.15, -1.75), (2.25, 1.75), fill: c-surface, stroke: 0.85pt + c-sel)
    content((0.05, 1.48), text(font: mono-sb, size: 5.8pt, fill: c-sel)[B · PORTS & 10 s PROOF-OFF])
    rect((-1.82, 0.22), (1.92, 1.15), fill: c-bg, stroke: 0.5pt + c-line-hi)
    content((0.05, 0.90), text(font: mono-m, size: 5.1pt, fill: c-text)[Diode C (RS11–14) ↔ D (Plug +):])
    content((0.05, 0.62), text(font: mono, size: 4.9pt, fill: c-ok)[BOTH directions > 1.5 V / OPEN])
    content((0.05, 0.36), text(font: mono, size: 4.8pt, fill: c-fault)[< 1.5 V = Q1x/Q2x SHORT → OUT])
    rect((-1.82, -1.48), (1.92, -0.05), fill: c-bg, stroke: 0.7pt + c-sel)
    content((0.05, -0.36), text(font: mono-sb, size: 5.8pt, fill: c-sel)[10 s BREAKER PROOF-OFF])
    content((0.05, -0.72), text(font: mono, size: 5.0pt, fill: c-text)[E-stop pressed · Pack unplugged])
    content((0.05, -1.00), text(font: mono, size: 5.0pt, fill: c-label)[LEDs dark + 10 s → VBUS < 0.5 V])
    content((0.05, -1.28), text(font: mono, size: 4.9pt, fill: c-label)[Mandatory before head/hand swap])

    // Panel C: Hoist Gauge & 5 N·m Knee Stop Zero
    rect((2.55, -1.75), (6.95, 1.75), fill: c-surface, stroke: 0.65pt + c-ok)
    content((4.75, 1.48), text(font: mono-sb, size: 5.8pt, fill: c-ok)[C · HOIST & KNEE ZERO])
    rect((3.25, 0.50), (4.50, 0.92), fill: c-bg, stroke: 0.6pt + c-ok)
    content((3.88, 0.71), text(font: mono-m, size: 5.0pt, fill: c-ok)[40 FITS])
    rect((4.85, 0.50), (6.20, 0.92), fill: c-bg, stroke: 0.6pt + c-fault)
    content((5.52, 0.71), text(font: mono-m, size: 5.0pt, fill: c-fault)[50 NO FIT])
    content((4.75, 0.16), text(font: mono, size: 5.0pt, fill: c-label)[Slack ≤ 50 mm · Stretch ≤ 10 mm])
    rect((2.88, -1.48), (6.62, -0.18), fill: c-bg, stroke: 0.5pt + c-line-hi)
    content((4.75, -0.45), text(font: mono-m, size: 5.1pt, fill: c-text)[Knee Touch: 5 N·m · 5 °/s (×3)])
    content((4.75, -0.76), text(font: mono, size: 4.9pt, fill: c-label)[Stop ≈ 110.5° (±1.5°) · L–R ≤ 1.0°])
    content((4.75, -1.06), text(font: mono, size: 4.9pt, fill: c-ok)[Store mid − 3.5° (cap ≤ 107.0°)])
    content((4.75, -1.32), text(font: mono, size: 4.8pt, fill: c-label)[Feet off floor · 1.5 m clear zone])
  }),
  actions: (
    [*`Q1` Two-Reading Check:* E-stop in, pack out `≥ 10 min`, `nerv` `J2` *unplugged*, `A`/`B < 5 V`. *Reading 1* (diode, no supply): `+A/-B = 0.3–0.7 V`; `+B/-A = OPEN / > 1.5 V` (`30 s`). *Reading 2* (`15 V / 0.5 A` on `J1`): `B–GND ≈ 15 V`, then `A–B` (`5 s`) `< 0.05 V` (`> 0.3 V` = board out). Remove supply before pack.],
    [*Port MOSFETs & 10 s Proof-Off:* All motor/brake/computer plugs out, `VBUS48 < 0.5 V`. Diode-check `J11`–`J14` shunt `RS11–14` (`C`) ↔ plug `+` (`D`): *both* polarities `> 1.5 V / OPEN`. Before any head/hand swap, press E-stop, open cut-off, wait LEDs dark *plus `10 s`*, confirm `VBUS48 < 0.5 V`.],
    [*Hoist & Cut-Off Proof:* Confirm `1 m` straightedge `≤ 2 mm` / `≤ 1°` floor, hoist passes `40 mm` / fails `50 mm` slack gauge, stretch `≤ 10 mm`, and `1.5 m` clear (`2.5 m` payload). Close cut-off (`≥ 44 V`), cycle E-stop, write & read back `0x700B` limits (`26 N·m` hip/knee, `8.5 N·m` waist, `2.5 N·m` J7/hand), then proof-test both cut-off and E-stop under light load.],
    [*Knee Stop Zeroing:* Hang robot on hoist (feet clear, arms down). Set knee limit `5 N·m` and `5 °/s`. Lift thigh `~90°`, bend until stalled `0.5 s` (`< 0.1°`) three times (`-10°` between). Verify spread `≤ 0.2°`, within `±1.5°` of `110.5°`, `|L−R| ≤ 1.0°`. Store `middle − 3.5°` (`≤ 107.0°`) and restore limits.],
  ),
  check: [All `Q1` and `J11`–`J14` readings logged, cut-off & E-stop cut torque instantly, `44 V` warn / `42 V` stop and `15 A` avg / `28 A` peak active, and both knee limits stored `≤ 107°`.],
)

#v(0.25em)
#wide-spread(
  frame(inset: 7pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #caps(fill: c-text)[Session Sign-Off & Standing Safety Envelope]
    #v(0.3em)
    #table(
      columns: (1.15fr, 1.05fr, 1.3fr),
      [*Parameter*], [*Pass Limit*], [*Action on Violation*],
      [Supply Voltage / Current Cap], [Start `≥ 44 V` · Stop `42 V` · `15 A` avg / `28 A` peak], [Arms lower automatically; hoist up before off],
      [Arm Elevation Limit], [`≤ 60°` outward · never overhead · empty hand], [Hard stop or drop `> 60°` = full post-fall audit],
      [Board Thermal / Leg RMS], [Warn `50 °C` / `12 A` · Hard off `60 °C` / `15 A`], [Hang on hoist; inspect `Q1` if `60 °C` tripped],
      [After-Session Shutdown], [Arms down → hoist up → motors off → open cut-off], [Log walked minutes & crack-check interval],
    )
  ],
)
