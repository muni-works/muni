// Frog — 12-DoF Hopping Quadruped Assembly Manual (Mini, Pro & Max)
// Grounded in frog/FROG.md, frog/REDESIGN-r8.md, frog/fab/*/mechanical.csv & shop/data/products/frog-*.yaml

#import "lib/ikea.typ": *

#let frog-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.5, 7.5, -4.0, 4.0, step: 1.0)

  // Isometric blueprint of Frog quadruped chassis + 4 coaxial-hip 3-DoF legs
  // Central aluminum spine & belly bay (Hart battery + Nerv deck)
  iso-block((-2.3, -1.05, 0.45), (4.6, 2.1, 0.92), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text, hidden: true)
  // Upper shell spine accent line + Skul head mount boss at front (+x)
  iso-block((1.65, -0.68, 1.37), (0.95, 1.36, 0.28), top-fill: c-surface, stroke-col: c-label)
  iso-drum((2.15, 0.0, 1.65), 0.48, 0.32, body-fill: c-surface, top-fill: c-raised, bore: 0.16, bolt-circle: 0.32, bolt-count: 4)

  // 4 corner ab/ad drums + coaxial hip/knee legs (all knees pointing BACKWARD toward -x!)
  let legs = (
    (1.75, -1.35, "FL"),
    (1.75, 1.35, "FR"),
    (-1.75, -1.35, "RL"),
    (-1.75, 1.35, "RR"),
  )
  for (lx, ly, tag) in legs {
    let side = if ly < 0 { -1 } else { 1 }
    let hip = iso(lx, ly, 0.72)
    let knee = iso(lx - 0.88, ly + side * 0.35, -0.78)
    let foot = iso(lx - 0.05, ly + side * 0.35, -2.25)

    // Ab/ad drum in body corner
    iso-drum((lx, ly * 0.78, 0.38), 0.42, 0.62, body-fill: c-surface, top-fill: c-raised, bore: 0.12)
    // Coaxial hip/knee actuator drum
    circle(hip, radius: 0.34, fill: c-raised, stroke: 0.75pt + c-text)
    circle(hip, radius: 0.12, fill: c-bg, stroke: 0.5pt + c-line-hi)

    // Thigh box + internal 4-bar pushrod dashed line
    line(hip, knee, stroke: 3.4pt + c-surface)
    line(hip, knee, stroke: 0.85pt + c-text)
    line((hip.at(0) + 0.10, hip.at(1) - 0.08), (knee.at(0) + 0.10, knee.at(1) - 0.08), stroke: (paint: c-info, thickness: 0.55pt, dash: (2pt, 1.8pt)))

    // Knee pivot + shin + TPU paw
    circle(knee, radius: 0.16, fill: c-surface, stroke: 0.7pt + c-text)
    line(knee, foot, stroke: 2.2pt + c-surface)
    line(knee, foot, stroke: 0.85pt + c-text)
    circle(foot, radius: 0.17, fill: c-raised, stroke: 0.75pt + c-text)
  }

  // Ground plane register datum under paws
  let g1 = iso(-2.6, -2.0, -2.42)
  let g2 = iso(2.6, -2.0, -2.42)
  let g3 = iso(2.6, 2.0, -2.42)
  let g4 = iso(-2.6, 2.0, -2.42)
  line(g1, g2, g3, g4, close: true, stroke: (paint: c-line-hi, thickness: 0.5pt, dash: (3pt, 2.5pt)))

  // ONE FLAME ON COVER: synchronized 4-knee hop extension datum
  line((4.15, -1.65), (4.15, 0.85), stroke: (paint: c-sel, thickness: 1.4pt), mark: (end: ">", fill: c-sel, size: 0.22))
  line((3.95, -1.65), (4.35, -1.65), stroke: 0.8pt + c-sel)
  content((4.45, -0.40), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[HOP EXTENSION \ 4× COAXIAL KNEE])
})

#show: assembly-manual.with(
  sku: "MUNI-FROG",
  title: "Frog",
  subtitle: "12-DoF Hopping Quadruped · Mini, Pro & Max Reference Assembly Manual",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "IN DESIGN · UNBUILT MODEL · VERIFY STEP BOLT PATTERNS BEFORE CUTTING"),
  readouts: (
    ("Lineup", "Mini · Pro · Max"),
    ("Actuators", "12× RobStride RS"),
    ("Mass (Model)", "12.0 / 17.5 / 31.3 kg"),
    ("Hop (Model)", "15 / 20 / 15 cm"),
    ("Build Time", "~12 – 18 h"),
  ),
  cover-art: frog-cover-art,
  safety-gate: (
    [*Engineering status — unbuilt design:* Every mass, payload, and hop figure in this manual is a CAD/simulation model output. Nothing has been cut, built, or bench-tested. Verify `RS03`/`RS06` stator bolt circles directly against vendor STEP files before ordering 5052 plates.],
    [*48 V / 12S high-energy bus:* Keep the `Hart` battery brick unplugged and the wireless ELRS e-stop latch tested *open* until the pre-power resistance check (`> 10 kΩ` bus-to-chassis) passes.],
    [*Pinch & four-bar toggle hazard:* The coaxial knee pushrod exerts high scissor force inside the thigh box. Install TPU 95A hard-stop bumpers *before* powering any joint, and perform all zeroing on a suspended cradle with paws 100 mm clear of the bench.],
  ),
)

= Overview & Variant Matrix

Frog is a 12-DoF research quadruped scaled across three variants — *Mini*, *Pro*, and *Max* — sharing one folded/plate 5052-H32 aluminum spine, one `Nerv` CAN-FD limb-controller architecture, one `Hart` 12S battery family, and a forward `Skul` / `Nogn` head mount.

All three variants use coaxial hip and knee actuators mounted on the hip axis so leg inertia stays close to the body. Each knee is driven through an internal four-bar linkage (crank, RH/LH turnbuckle pushrod inside the thigh box, and shin lobe) with *all four knees pointing backward*.

#wide-spread(
  frame(inset: 10pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      caps(fill: c-text)[Frog Lineup — Size, Actuator & Linkage Matrix (All Figures Model Outputs)],
      caps(fill: c-warn)[Unbuilt · Modelled],
    )
    #v(0.55em)
    #table(
      columns: (1.55fr, 1fr, 1fr, 1fr),
      [*Parameter*], [*Frog Mini*], [*Frog Pro*], [*Frog Max*],
      [Actuators (ab/ad, hip, knee)], [`12× RS02`], [`4× RS03` + `8× RS06`], [`12× RS04`],
      [Thigh = Shin Length], [`150 mm`], [`200 mm`], [`300 mm`],
      [Standing Footprint (`L × W`)], [`597 × 364 mm`], [`752 × 423 mm`], [`1082 × 493 mm`],
      [Back / Head Height (model)], [`330 / 513 mm`], [`419 / 602 mm`], [`619 / 801 mm`],
      [Mass w/ Battery & Head (model)], [`12.0 kg`], [`17.5 kg`], [`31.3 kg`],
      [Trot Payload (model, 1.25×)], [`0.7 kg`], [`7.0 kg`], [`2.0 kg`],
      [Hop Height (model, rounded down)], [`15 cm`], [`20 cm`], [`15 cm`],
      [Knee Four-Bar Ratio (stance)], [`1.18 : 1`], [`1.78 : 1`], [`1.18 : 1`],
      [Pushrod Pin-to-Pin / Rod End], [`148.1 mm` · `M6`], [`189.8 mm` · `M8`], [`296.1 mm` · `M10`],
      [Knee Hard-Stop Interior Range], [`40° – 138°`], [`36° – 112°`], [`40° – 138°`],
      [Battery Brick (`12S` P50B)], [`Hart Pro 216 Wh`], [`Hart Pro 216 Wh`], [`Hart Max 432 Wh`],
    )
  ],
)

#tools-strip((
  ("Hex Keys", "2.0 · 2.5 · 3.0 · 4.0 · 5.0 mm", "M3 Nerv/shell, M4 spine/motors, M5 yokes, shoulder bolts"),
  ("Torque Driver", "0.8 – 6.0 N·m", "Calibrated cross-pattern torquing of all 12 motor flanges"),
  ("Digital Calipers", "0.01 mm · ≥ 200 mm", "Mandatory turnbuckle pin-to-pin length calibration"),
  ("Open-End Wrenches", "10 · 13 · 17 mm", "Jam-nut lock on M6 / M8 / M10 RH+LH rod ends"),
  ("Soldering Iron + Tip", "Heat-set M3 insert tip", "Melt 4× M3 brass inserts into top shell skin bosses"),
  ("Multimeter + Loctite", "Ω Continuity · 243 Blue", "Bus isolation check before battery; 243 on motor bolts"),
))

#hardware-gauge-1to1((
  ("M3×8 SHCS (Nerv)", 3.0, 8.0, "shcs", 12),
  ("M4×12 SHCS (Spine)", 4.0, 12.0, "shcs", 48),
  ("M5×14 SHCS (Yoke)", 5.0, 14.0, "shcs", 32),
  ("Ø8 Shoulder (Pro)", 8.0, 26.0, "pin", 12),
  ("M3×10 PEM Standoff", 3.0, 10.0, "standoff", 4),
  ("M3 Heat-Set Insert", 3.0, 5.7, "insert", 4),
))

#parts-manifest((
  ("FROG-SPN", "Central Body Spine (Top Deck, Belly, Walls, 8× Angles)", "5052-H32 · 3.2 mm", 1, "Deburr all cable pass-through slots before assembly"),
  ("FROG-ACT", "RobStride Quasi-Direct-Drive Actuators (Variant-Specific)", "RS02 / RS03+06 / RS04", 12, "Verify zero index & bolt circle vs STEP before mounting"),
  ("FROG-LEG", "Thigh Boxes, Shins, Knee Cranks, Hubs & Spacers (×4)", "5052-H32 + 6061-T6", 4, "Pair into 2× Left + 2× Right mirror sets before loctite"),
  ("FROG-ROD", "Turnbuckle Pushrods + PTFE Rod Ends (4× RH + 4× LH)", "6061-T6 + POSA6/8/10", 4, "Match RH/LH threads; set exact pin-to-pin length"),
  ("FROG-PAW", "Compliant Foot Pads + Knee Hard-Stop Bumpers", "TPU 95A (Printed)", 4, "4× foot pads + 8× thigh hard-stop bumpers"),
  ("MUNI-NRV", "Nerv Spinal-Cord Controller + Thermal Gap Pad + IMU", "85×56 mm HAT + 3 mm pad", 1, "Mounts on aft wall PEM standoffs; +X forward"),
  ("MUNI-HRT", "Hart Pro (216 Wh) or Hart Max (432 Wh) 12S Brick", "12S P50B Pack", 1, "Keep disconnected until Step 04 isolation pass"),
  ("MUNI-SKL", "Skul / Nogn Compute Head Carrier + Printed Shell Set", "PETG / ASA Lofted", 1, "Headless builds cap the neck mount with blank plate"),
))

#wide-spread(
  safety-callout("warn", "Pre-Cut Fabrication & Geometry Verification (Unbuilt Reference)", [
    Before ordering waterjet `5052-H32` plates or printing shells, verify `RS03` and `RS06` stator/rotor bolt patterns directly against vendor STEP files (the spec book and early CAD envelopes disagree). Confirm `Pro`'s four-bar hard stop blocks travel below its `118°` toggle angle, and keep firmware `ab/ad` limits active whenever the thigh swings fully aft.
  ]),
)

#pagebreak()

= Body Spine & Power-Compute Core

Assemble the central 5052-H32 aluminum spine first so it serves as a rigid fixture for the `Hart` battery bay, `Nerv` power/CAN spine, and forward `Nogn`/`Skul` carrier.

#build-step(
  1,
  "Assemble Central Aluminum Body Spine, Hart Bay & Nerv / Nogn Core",
  time: "2.5 h",
  difficulty: 2,
  parts: ("FROG-SPN", "8× Angles", "MUNI-NRV", "4× PEM M3×10", "3 mm Pad"),
  tools: ("2.5/3.0 mm hex", "Torque driver"),
  torque: "1.2 / 2.8 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.5, 2.7, step: 0.9)

    // Exploded isometric view of central spine: belly -> Hart bay -> Nerv + top deck -> Nogn/Skul neck
    // Belly plate (bottom)
    iso-block((-2.3, -1.0, -1.65), (4.6, 2.0, 0.22), top-fill: c-surface, right-fill: c-bg, left-fill: c-bg, stroke-col: c-text)
    // Fore & aft bulkheads
    iso-block((-2.3, -1.0, -1.43), (0.24, 2.0, 1.05), top-fill: c-raised, stroke-col: c-text)
    iso-block((2.06, -1.0, -1.43), (0.24, 2.0, 1.05), top-fill: c-raised, stroke-col: c-text)

    // Hart battery brick dropping into center CG cradle
    iso-block((-1.15, -0.62, -0.78), (2.25, 1.24, 0.72), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-info)

    // Nerv spinal-cord board hovering above aft deck (85x56 HAT pattern)
    iso-block((-2.05, -0.65, 0.65), (1.55, 1.15, 0.14), top-fill: c-raised, stroke-col: c-text)
    for (sx, sy) in ((-1.9, -0.5), (-0.65, -0.5), (-1.9, 0.35), (-0.65, 0.35)) {
      explode-line((sx, sy, 0.65), (sx, sy, -0.35))
    }

    // Top deck plate floating above
    iso-block((-2.3, -1.0, 1.38), (4.6, 2.0, 0.20), top-fill: c-surface, stroke-col: c-text)
    // Forward Nogn / Skul carrier neck flange
    iso-drum((1.95, 0.0, 1.75), 0.52, 0.28, body-fill: c-surface, top-fill: c-raised, bore: 0.16, bolt-circle: 0.36, bolt-count: 4)

    // ONE FLAME ON PAGE: primary top-deck drop / assembly vector cleanly in open upper-left space
    motion-arrow((-0.65, 2.48), (-0.65, 1.72), flame: true, label: "SEAT DECK")

    // Callouts placed cleanly outside geometry with zero overlap
    callout-tag((-4.45, 2.05), "1", from: iso(-1.4, 0.9, 1.48), text-label: "5052 Top Deck", side: "left")
    callout-tag((-4.45, 1.10), "2", from: iso(-1.6, 0.4, 0.72), text-label: "Nerv (85×56 HAT)", side: "left")
    callout-tag((-4.45, -0.15), "3", from: iso(-0.4, 0.6, -0.45), text-label: "Hart 12S Bay (CG)", side: "left")
    callout-tag((-4.45, -1.35), "5", from: iso(-1.7, 0.8, -1.55), text-label: "Belly + 8× Angles", side: "left")
    callout-tag((4.05, 2.05), "4", from: iso(2.05, -0.3, 1.92), text-label: "Nogn / Skul Mount", side: "right")

    // Detail loupe on Nerv standoff + thermal gap pad
    detail-loupe(iso(-1.9, -0.5, 0.12), (5.45, -0.15), 1.05, title: "Nerv Thermal Stack", () => {
      rect((-0.65, -0.55), (0.65, -0.32), fill: c-surface, stroke: 0.6pt + c-text)
      rect((-0.45, -0.32), (0.45, -0.02), fill: c-info, stroke: 0.5pt + c-info)
      rect((-0.65, -0.02), (0.65, 0.22), fill: c-raised, stroke: 0.6pt + c-text)
      line((-0.52, -0.32), (-0.52, 0.42), stroke: 1.0pt + c-text)
      line((0.52, -0.32), (0.52, 0.42), stroke: 1.0pt + c-text)
      content((0, 0.62), text(font: mono-m, size: 5.5pt, fill: c-text)[3 mm GAP PAD])
    })
  }),
  actions: (
    [Join the `5052-H32` belly plate, fore/aft walls, and `8×` body angle brackets (`15×15×3 mm`) finger-tight with `M4×12` SHCS. Check diagonal squareness (`≤ 0.4 mm` difference) before torquing to `2.8 N·m`.],
    [Press `4×` `PEM SO-M3×10` standoffs into the aft adapter plate on the `85×56 mm` HAT pattern (`3.5 mm` corner insets) and place the `30×15×3 mm` silicone thermal gap pad under the `Nerv` power stage.],
    [Mount `Nerv` (key slot top-edge) and the chassis IMU (`+X` arrow pointing toward the front `Skul` mount) with `M3×8` SHCS to `1.2 N·m`.],
    [Dry-fit the `Hart Pro` (`216 Wh`) or `Hart Max` (`432 Wh`, upright on Max) brick into the central retention cradle to confirm strap clearance, then *remove the battery* for the remainder of mechanical assembly.],
    [Fasten the forward neck angle brackets (`4× 15×10×3 mm`) and `Nogn`/`Skul` carrier plate to the top deck; leave top deck bolts lightly snug until the four ab/ad corner yokes are bolted in Step 02.],
  ),
  check: [Spine rests flat on a surface plate with zero rock; `Hart` brick slides smoothly with `≥ 2 mm` clearance to all bolt heads; `Nerv` thermal pad compresses `~15–20%` with zero PCB bow.],
)

#pagebreak()

= Symmetric 3-DoF Leg Subassemblies (×4)

Build *two Left* (`FL`, `RL`) and *two Right* (`FR`, `RR`) leg modules as mirror-symmetric pairs. Every variant places the hip and knee actuators coaxially on the hip axis and routes the knee four-bar pushrod cleanly inside the thigh box.

#build-step(
  2,
  "Build 4× Coaxial 3-DoF Legs, Four-Bar Pushrod & ≥ 9 mm Cable Loop",
  time: "5.5 h",
  difficulty: 3,
  parts: ("12× RS Motors", "4× Leg Sets", "4× Pushrods", "8× Rod Ends", "8× TPU Stops"),
  tools: ("3–5 mm hex", "Calipers", "Wrenches"),
  torque: "2.8 / 5.5 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.3, step: 0.9)

    // Side orthographic assembly view of one Left leg (knee pointing BACKWARD to left!)
    // Ab/ad yoke + hip coaxial drum at top-right
    rect((0.6, 0.55), (2.6, 1.80), fill: c-surface, stroke: 0.8pt + c-text)
    circle((1.60, 1.18), radius: 0.58, fill: c-raised, stroke: 0.85pt + c-text)
    circle((1.60, 1.18), radius: 0.26, fill: c-bg, stroke: 0.6pt + c-info)

    // Knee crank on coaxial inner shaft (pointing aft-down)
    let crank-pin = (1.10, 0.64)
    line((1.60, 1.18), crank-pin, stroke: 3.0pt + c-raised)
    line((1.60, 1.18), crank-pin, stroke: 0.75pt + c-text)
    circle(crank-pin, radius: 0.10, fill: c-bg, stroke: 0.65pt + c-text)

    // Thigh box (hip -> backward knee)
    let knee-c = (-1.55, -0.38)
    line((1.38, 1.48), (-1.78, -0.08), (-1.32, -0.68), (1.82, 0.88), close: true, fill: c-surface, stroke: 0.8pt + c-text)

    // Internal 4-bar pushrod (crank-pin -> shin lobe pin)
    let lobe-pin = (-2.12, -0.88)
    line(crank-pin, lobe-pin, stroke: 2.2pt + c-bg)
    line(crank-pin, lobe-pin, stroke: 0.95pt + c-info)
    circle(lobe-pin, radius: 0.10, fill: c-bg, stroke: 0.65pt + c-info)

    // Knee pivot + shin pointing forward-down + ankle
    circle(knee-c, radius: 0.22, fill: c-raised, stroke: 0.85pt + c-text)
    let paw-c = (0.32, -1.95)
    line(knee-c, lobe-pin, stroke: 2.6pt + c-raised)
    line(knee-c, paw-c, stroke: 3.2pt + c-surface)
    line(knee-c, paw-c, stroke: 0.85pt + c-text)
    circle(paw-c, radius: 0.20, fill: c-raised, stroke: 0.75pt + c-text)

    // TPU hard-stop bumpers inside thigh throat
    rect((-1.25, -0.58), (-1.02, -0.38), fill: c-warn, stroke: none)

    // >= 9 mm minimum bend-radius cable service loop around hip drum (ONE FLAME on page!)
    bezier((2.25, 1.32), (2.70, 0.22), (3.08, 1.25), (3.15, 0.50), stroke: (paint: c-sel, thickness: 1.5pt))
    bezier((2.70, 0.22), (1.88, 0.52), (2.35, -0.02), (2.05, 0.25), stroke: (paint: c-sel, thickness: 1.5pt))
    content((3.32, 0.78), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel)[R ≥ 9 mm LOOP])

    // Direction cue: FRONT (+X) right, KNEE AFT (-X) left
    motion-arrow((4.15, 1.88), (5.75, 1.88), label: "+X FRONT")

    // Callouts
    callout-tag((-4.45, 1.68), "1", from: (1.60, 1.68), text-label: "Coaxial Hip + Knee Drum", side: "left")
    callout-tag((-4.45, 0.68), "2", from: (-0.50, 0.02), text-label: "RH/LH Turnbuckle Rod", side: "left")
    callout-tag((-4.45, -0.38), "3", from: (-1.55, -0.38), text-label: "Ø8 Axle + PTFE Bushings", side: "left")
    callout-tag((-4.45, -1.38), "4", from: (-1.14, -0.48), text-label: "TPU 95A Hard Stops", side: "left")

    // Detail loupe on RH/LH turnbuckle rod end & pin-to-pin calibration
    detail-loupe((0.12, 0.20), (5.25, -0.78), 1.18, title: "Turnbuckle Pin-Pin", () => {
      line((-0.82, 0.05), (0.82, 0.05), stroke: 1.8pt + c-info)
      circle((-0.82, 0.05), radius: 0.16, fill: c-bg, stroke: 0.7pt + c-text)
      circle((0.82, 0.05), radius: 0.16, fill: c-bg, stroke: 0.7pt + c-text)
      rect((-0.48, -0.09), (0.48, 0.19), fill: c-raised, stroke: 0.6pt + c-text)
      content((-0.52, 0.42), text(font: mono-m, size: 5.5pt, fill: c-ok)[RH])
      content((0.52, 0.42), text(font: mono-m, size: 5.5pt, fill: c-info)[LH])
      content((0, -0.45), text(font: mono-m, size: 5.0pt, fill: c-text)[148 / 190 / 296])
      content((0, -0.78), text(font: mono, size: 4.8pt, fill: c-label)[MM PIN–PIN])
    })
  }),
  actions: (
    [Mount `4×` ab/ad motors (`RS02`/`RS03`/`RS04`, fore-aft) into the corner yokes (`16×` angles) and bolt the `6061` knee-crank hub (`Ø32`/`Ø44`) onto each inboard knee rotor using all 3 factory dowels + Loctite `243`.],
    [Thread one *RH* and one *LH* PTFE rod end (`POSA6`/`8`/`10`) into each pushrod; calibrate pin-to-pin center distance to *`148.1 mm` (Mini)*, *`189.8 mm` (Pro)*, or *`296.1 mm` (Max)* and lock jam nuts.],
    [Press `2×` flanged PTFE knee bushings into each shin stack, install the `ISO 7379` knee axle + pushrod shoulder pins + nylocs, and seat `2×` TPU 95A hard-stop bumpers (`36°–112°` Pro; `40°–138°` Mini/Max).],
    [Dress hip/knee leads into a strain-relieved *`R ≥ 9 mm` loop* around the ab/ad yoke so `±35°` hip swing and `±15°` ab/ad never load the connector housings.],
  ),
  check: [Hand-swing every leg into both TPU stops: zero bind, pushrod stays `≥ 1.5 mm` clear of thigh walls, and all 4 knees point *backward*.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    // Left vs Right mirrored pair (both knees aft, R >= 9 mm loop)
    rect((-2.6, -0.15), (-1.4, 0.45), fill: c-surface, stroke: 0.7pt + c-ok)
    line((-2.0, 0.15), (-2.55, -0.55), (-1.95, -1.15), stroke: 1.3pt + c-ok)
    rect((1.4, -0.15), (2.6, 0.45), fill: c-surface, stroke: 0.7pt + c-ok)
    line((2.0, 0.15), (1.45, -0.55), (2.05, -1.15), stroke: 1.3pt + c-ok)
    line((0, -1.15), (0, 0.65), stroke: (paint: c-line-hi, thickness: 0.5pt, dash: "dashed"))
    content((-2.0, 0.72), text(font: mono-m, size: 5.5pt, fill: c-ok)[LEFT · KNEE AFT])
    content((2.0, 0.72), text(font: mono-m, size: 5.5pt, fill: c-ok)[RIGHT · MIRRORED])
  }),
  [Mirror Left (`FL`/`RL`) and Right (`FR`/`RR`) thigh stacks so *all 4 knees point backward* and hip cable loops hold `R ≥ 9 mm` slack.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    // One leg pointing wrong way / taut cable
    rect((-2.6, -0.15), (-1.4, 0.45), fill: c-surface, stroke: 0.7pt + c-label)
    line((-2.0, 0.15), (-2.55, -0.55), (-1.95, -1.15), stroke: 1.3pt + c-label)
    rect((1.4, -0.15), (2.6, 0.45), fill: c-surface, stroke: 0.7pt + c-fault)
    line((2.0, 0.15), (2.55, -0.55), (1.95, -1.15), stroke: 1.3pt + c-fault)
    line((2.6, 0.2), (2.55, -0.55), stroke: 1.1pt + c-fault)
    content((0.0, 0.72), text(font: mono-m, size: 5.5pt, fill: c-fault)[INVERTED KNEE / TAUT WIRE])
  }),
  [Never assemble 4 identical handed legs (inverted forward knee) or pull actuator leads tight across the hip pivot.],
)

#pagebreak()

= Foot Pads & 4-Port CAN-FD Star Harness

Install the compliant TPU 95A foot pads and wire the four limb branches in a star topology from the central `Nerv` controller.

#build-step(
  3,
  "Seat Compliant TPU 95A Foot Pads & Wire 4-Port CAN-FD Star Harness",
  time: "2.0 h",
  difficulty: 2,
  parts: ("4× FROG-PAW (TPU 95A)", "4× Limb XT30(2+2) Harnesses", "ELRS E-Stop RX", "4× 120 Ω Terminators"),
  tools: ("2.5 mm hex", "Flush cutters", "Multimeter"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.3, 2.4, step: 0.9)

    // Top-down electrical star harness schematic inside chassis footprint
    // Central Nerv hub
    rect((-1.35, -0.65), (1.35, 0.65), fill: c-raised, stroke: 0.9pt + c-text)
    content((0, 0.18), text(font: mono-sb, size: 7pt, fill: c-text)[NERV CORE])
    content((0, -0.25), text(font: mono, size: 5.5pt, fill: c-info)[4× CAN-FD · 48 V])

    // 4 limb branches (FL, FR, RL, RR)
    let branches = (
      (4.3, 1.45, "FL · CAN1", "ID 1 → 2 → 3"),
      (4.3, -1.45, "FR · CAN2", "ID 4 → 5 → 6"),
      (-4.3, 1.45, "RL · CAN3", "ID 7 → 8 → 9"),
      (-4.3, -1.45, "RR · CAN4", "ID 10 → 11 → 12"),
    )
    for (bx, by, lbl, ids) in branches {
      let sx = if bx > 0 { 1.35 } else { -1.35 }
      let sy = if by > 0 { 0.35 } else { -0.35 }
      let mx = if bx > 0 { 2.35 } else { -2.35 }
      line((sx, sy), (mx, by), (bx - (if bx > 0 { 1.45 } else { -1.45 }), by), stroke: 1.1pt + c-info)
      rect((bx - 1.45, by - 0.52), (bx + 1.45, by + 0.52), fill: c-surface, stroke: 0.75pt + c-text)
      content((bx, by + 0.16), text(font: mono-sb, size: 6pt, fill: c-text)[#lbl])
      content((bx, by - 0.22), text(font: mono, size: 5.5pt, fill: c-label)[#ids · 120 Ω])
    }

    // Hart battery feed + ELRS e-stop latch (ONE FLAME on page!)
    rect((-1.15, -2.05), (1.15, -1.35), fill: c-surface, stroke: 0.8pt + c-sel)
    content((0, -1.70), text(font: mono-sb, size: 6pt, fill: c-sel)[HART 12S + E-STOP])
    line((0, -1.35), (0, -0.65), stroke: 1.4pt + c-sel, mark: (end: ">", fill: c-sel, size: 0.18))

    // Forward head link (Skul / Nogn)
    rect((-1.65, 1.45), (1.65, 2.08), fill: c-surface, stroke: 0.7pt + c-label)
    content((0, 1.76), text(font: mono-m, size: 6pt, fill: c-text)[SKUL / NOGN (USB + 5 V)])
    line((0, 0.65), (0, 1.45), stroke: 0.8pt + c-label)
  }),
  actions: (
    [Press each compliant `TPU 95A` foot pad (`FROG-PAW`) firmly over the lower shin boss and secure its retaining cross-pin (`M4` nyloc). Verify the rounded tread sits concentric with the shin centerline.],
    [Route four independent `XT30(2+2)` combined `48 V + CAN-FD` branches from `Nerv` ports `CAN1–CAN4` to `FL`, `FR`, `RL`, and `RR`. Each branch daisy-chains *Ab/Ad → Hip → Knee* (3 motors per bus).],
    [Enable the `120 Ω` bus termination *only* on the distal knee motor of each branch (`ID 3, 6, 9, 12`); leave intermediate motors unterminated so each bus measures `~60 Ω` (`CAN_H` to `CAN_L`) with power off.],
    [Wire the `ELRS` wireless e-stop receiver (and optional top-deck `22 mm` NC mushroom e-stop on Mini/Max) into `Nerv`'s hardware stop-latch header and connect the forward `Skul`/`Nogn` harness.],
  ),
  check: [Multimeter checks (battery *unplugged*): `55–65 Ω` between `CAN_H` and `CAN_L` on all 4 limb ports; `> 10 kΩ` from `+48 V` to `GND` and from every rail to the 5052 aluminum spine.],
)

#pagebreak()

= Shells, Suspended Zeroing & Stand Test

Fit the printed shells and commission Frog on a suspended test stand before placing its paws on the floor.

#build-step(
  4,
  "Install Printed Shells & Run Suspended-Cradle Zeroing & Stand Test",
  time: "1.5 h",
  difficulty: 2,
  parts: ("Lofted Shells", "4× Leg Covers", "4× M3 Inserts", "MUNI-HRT Brick"),
  tools: ("2.0 mm hex", "Test cradle", "Laptop"),
  torque: "0.8 N·m (M3)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.2, 2.3, step: 0.9)

    // Side view of Frog resting on suspended bench cradle (paws 100 mm above bench!)
    // Bench datum line
    line((-6.6, -1.85), (6.6, -1.85), stroke: 0.9pt + c-text)
    content((-5.5, -2.06), text(font: mono, size: 5.5pt, fill: c-label)[BENCH SURFACE])

    // Central wooden/aluminum test cradle pedestal
    rect((-1.25, -1.85), (1.25, 0.05), fill: c-surface, stroke: 0.75pt + c-line-hi)
    content((0, -0.90), text(font: mono-m, size: 5.8pt, fill: c-label)[SUSPENDED \ TEST CRADLE])

    // Frog body + shells resting on cradle
    rect((-2.65, 0.05), (2.65, 1.25), fill: c-raised, stroke: 0.9pt + c-text)
    // Top lofted shell arc
    bezier((-2.65, 1.25), (2.65, 1.25), (-1.5, 1.65), (1.5, 1.65), stroke: 0.9pt + c-text)
    // Skul head at right
    rect((2.65, 0.85), (3.65, 1.85), fill: c-surface, stroke: 0.8pt + c-text)
    content((0, 0.65), text(font: mono-sb, size: 6.5pt, fill: c-text)[FROG · SHELLS FITTED])

    // Hanging front & rear legs clear of bench
    for lx in (-2.0, 2.0) {
      let hip = (lx, 0.55)
      let knee = (lx - 0.85, -0.35)
      let paw = (lx - 0.15, -1.18)
      line(hip, knee, stroke: 2.2pt + c-text)
      line(knee, paw, stroke: 1.8pt + c-text)
      circle(hip, radius: 0.22, fill: c-bg, stroke: 0.7pt + c-text)
      circle(knee, radius: 0.12, fill: c-bg, stroke: 0.7pt + c-text)
      circle(paw, radius: 0.14, fill: c-raised, stroke: 0.7pt + c-ok)
    }

    // 100 mm clearance dimension + ONE FLAME highlight on page!
    line((1.85, -1.18), (3.45, -1.18), stroke: 0.45pt + c-line-hi)
    line((3.25, -1.18), (3.25, -1.85), stroke: 0.65pt + c-ok, mark: (start: "|", end: "|", size: 0.12))
    content((3.52, -1.52), anchor: "west", text(font: mono-m, size: 6pt, fill: c-ok)[≥ 100 mm CLEAR])
    motion-arrow((-4.85, 0.45), (-3.55, 0.45), flame: true, label: "E-STOP ARMED")
  }),
  actions: (
    [Melt `4×` `M3` brass heat-set inserts into the top shell bosses (`2 mm` PETG pad backing), seat the `Hart` battery brick and secure its retention strap, then fasten the lofted upper/belly shells and thigh covers with `M3×8` screws (`0.8 N·m`).],
    [Place Frog's central belly plate squarely onto a *suspended test cradle* so all four TPU foot pads hang `≥ 100 mm` clear of the bench.],
    [Verify the ELRS e-stop transmitter is linked, plug in the `Hart` brick, and confirm `Nerv` enumerates all `12` actuators across `CAN1–CAN4` with zero bus errors.],
    [Hold each leg against its stance alignment jig (`θ_hip = −38.7°`, `θ_knee = 102.5°` interior), write zero offsets, and verify *firmware soft stops (`3°` inside TPU bumpers)*, the *knee linkage torque cap*, and the *ab/ad back-swing exclusion limit* before lowering paws to the floor for a low-gain tethered stand test.],
  ),
  check: [All 12 joints track a `±10°` slow sine wave smoothly with `> 100 mm` bench clearance; triggering ELRS e-stop drops all 12 bridges to coast within `< 10 ms`; zero shell rub at stance or crouch.],
)
