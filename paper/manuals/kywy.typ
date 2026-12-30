// Kywy — Kiwi-Shaped Desk Companion Biped Assembly Manual
// Grounded in kywy/README.md, kywy/LOW-VOLTAGE.md, kywy/HEAD-OPTIONS.md, kywy/fab/{README.md,parts.csv} & shop/data/products/kywy.yaml

#import "lib/ikea.typ": *

#let kywy-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.5, 7.5, -4.0, 4.0, step: 1.0)

  // Three-quarter orthographic/blueprint elevation of Kywy:
  // Tilted warm-paper egg cap over warm-black egg belly, small pressed head, long glowing bill + pilot-light tip, exposed 5-DoF servo legs & wide non-tip 4-toe paper feet!

  // Wide non-tip flat desk feet (left & right) on bench datum
  line((-5.2, -3.15), (5.2, -3.15), stroke: (paint: c-line-hi, thickness: 0.6pt, dash: (3pt, 2pt)))
  // Back foot
  rect((-1.65, -3.15), (0.35, -2.72), fill: c-surface, stroke: 0.75pt + c-label)
  // Front foot (wide non-tip sole + 4-toe silhouette)
  line((-0.55, -3.15), (1.75, -3.15), (1.58, -2.75), (0.65, -2.62), (-0.42, -2.78), close: true, fill: c-raised, stroke: 0.85pt + c-text)

  // Exposed warm-black serial bus servo legs (5 DoF per leg)
  // Back leg
  line((-0.75, -2.72), (-1.15, -1.75), (-0.55, -0.82), stroke: 2.8pt + c-surface)
  line((-0.75, -2.72), (-1.15, -1.75), (-0.55, -0.82), stroke: 0.75pt + c-label)
  // Front leg with visible LX-225 servo housings
  rect((-0.05, -2.62), (0.52, -1.92), fill: c-surface, stroke: 0.8pt + c-text)
  rect((-0.42, -1.92), (0.28, -1.18), fill: c-raised, stroke: 0.8pt + c-text)
  rect((0.02, -1.18), (0.68, -0.45), fill: c-surface, stroke: 0.8pt + c-text)
  circle((0.24, -2.30), radius: 0.14, fill: c-bg, stroke: 0.65pt + c-text)
  circle((-0.08, -1.55), radius: 0.14, fill: c-bg, stroke: 0.65pt + c-text)

  // Egg Belly (warm black matte lower shell)
  circle((-0.45, 0.72), radius: (2.65, 2.05), fill: c-surface, stroke: 0.9pt + c-text)
  // Tilted seam separating warm-paper upper cap from warm-black belly
  bezier((-3.02, 0.18), (2.15, 1.32), (-1.15, 0.35), (0.55, 0.82), stroke: 1.0pt + c-text)
  // Internal dashed silhouette of Nogn Mini + 2S pack + hip frame
  rect((-1.85, 0.25), (0.55, 1.48), fill: none, stroke: (paint: c-info, thickness: 0.55pt, dash: (2.2pt, 2pt)))

  // Small pressed warm-paper head pod at front (+x) + black dot eye
  circle((1.98, 1.62), radius: (1.05, 0.92), fill: c-raised, stroke: 0.9pt + c-text)
  circle((2.28, 1.85), radius: 0.14, fill: c-bg, stroke: 0.8pt + c-text)

  // Long smoked light-pipe bill angling downward toward desk
  line((2.82, 1.72), (5.02, 0.42), (4.88, 0.16), (2.62, 1.18), close: true, fill: c-surface, stroke: 0.85pt + c-text)
  // Internal light-pipe axis dashed line
  line((2.75, 1.48), (4.72, 0.38), stroke: (paint: c-line-hi, thickness: 0.55pt, dash: (2pt, 1.8pt)))

  // ONE FLAME ON COVER: the literal translucent amber TPU "pilot light" standby tip!
  line((4.62, 0.65), (5.28, 0.26), (5.14, 0.02), (4.48, 0.40), close: true, fill: c-sel, stroke: 0.9pt + c-sel)
  circle((5.18, 0.16), radius: 0.32, fill: none, stroke: (paint: c-sel, thickness: 0.65pt, dash: (2pt, 1.8pt)))
  line((5.52, 0.16), (6.15, 0.16), stroke: 0.6pt + c-sel)
  content((6.25, 0.16), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[PILOT LIGHT \ AMBER TIP])

  // Height readout datum (261 mm standing)
  dim-line((-3.55, -3.15), (-3.55, 2.75), "261 mm", offset: (-0.85, 0))
})

#show: assembly-manual.with(
  sku: "MUNI-KYWY",
  title: "Kywy",
  subtitle: "Kiwi-Shaped Desk Companion Biped · Reference Assembly Manual",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "ON HOLD · REFERENCE BUILD · PACKING, 2S BOARD & HORN SCREWS PENDING"),
  readouts: (
    ("Height (Model)", "261 mm Standing"),
    ("Actuators", "13× Serial Bus Servos"),
    ("Compute", "Nogn Mini (RK3588)"),
    ("Pack", "Hart Mini · 2S 36 Wh"),
    ("Build Time", "~4.5 h"),
  ),
  cover-art: kywy-cover-art,
  safety-gate: (
    [*Engineering hold — parked design:* Kywy is paused in design. Do *not* print `egg_cap` or `egg_belly` yet (exported shell geometry, internal packing of `Nogn Mini` + `Hart Mini` + 2S body board, head opening Option A vs B, and `LX-225` horn screw size remain open).],
    [*2S lithium rail ceiling (`8.4 V` max):* `LX-225` bus servos are rated `6.0–8.4 V` (seller spec, unverified). Cap bench supply and 2S charge termination at *`8.3 V`* with a `10 A` / `20 A` peak fuse — never connect `12 V` or `48 V` power.],
    [*Zero pinch & magnet polarity check:* Dry-fit all `Ø6 × 3 mm` N52 shell magnets and verify matching North/South attraction pairs *before* bonding into the ASA seam posts.],
  ),
)

= Overview & Architecture

Kywy is a kiwi-shaped desk companion biped running the shared `ipse` runtime on an onboard `Nogn Mini` (`RK3588`, 8 GB). A single matte ASA egg shell conceals the compute, 2S battery, and wiring, leaving honest warm-black serial bus servos below and a single warm-paper head pressed into the front.

Its signature element is the long translucent light-pipe bill: matte smoked black when off, glowing along its full length during active focus-timer or status events, with *only the translucent amber tip staying softly lit as a literal pilot light* in standby.

#tools-strip((
  ("Hex & Phillips", "1.5 · 2.0 · 2.5 mm · PH0", "M3 frame/USB-C screws & provisional servo horn screws"),
  ("Digital Calipers", "0.01 mm resolution", "Confirm LX-225 horn spline & M2/M2.5 hole pitch"),
  ("Soldering Iron", "340 °C · fine chisel", "5 mm bill root LED harness & 2S fuse leads"),
  ("Bench Supply", "7.4 V · 2 A limit (≤ 8.3 V)", "Safe first bring-up before connecting 2S Hart Mini"),
  ("Cyanoacrylate / Epoxy", "Plastic-safe gel", "Bond 8× Ø6×3 N52 shell magnets & amber tip seal"),
  ("Multimeter", "V / Ω Continuity", "Verify 2S polarity, 5 V rail, and zero shell shorts"),
))

#hardware-gauge-1to1((
  ("M3×8 SHCS (Frame)", 3.0, 8.0, "shcs", 16),
  ("M3×6 BHCS (USB-C)", 3.0, 6.0, "fhcs", 2),
  ("M2×6 Horn (Prov.)", 2.0, 6.0, "shcs", 52),
  ("N52 Magnet Ø6×3", 6.0, 3.0, "pin", 8),
  ("M3 Brass Insert", 3.0, 5.0, "insert", 8),
  ("LED Ø5 Root Pipe", 5.0, 8.5, "standoff", 1),
))

#parts-manifest((
  ("KYWY-SHL", "Egg Cap (Warm Paper) & Egg Belly (Warm Black, USB-C Slot)", "ASA Matte · 2.5 mm wall", 2, "HOLD: shell export & head opening pending Option A/B"),
  ("KYWY-HIP", "Internal Hip Chassis Frame (110 × 96 × 12 mm)", "PETG / PA-CF", 1, "Holds 2× hip-yaw servos, 2S pack & LV body board"),
  ("KYWY-SRV", "Serial Bus Servos (40 × 20 × 40 mm, 5/leg + 3 head)", "LX-225 Class (6–8.4 V)", 13, "Verify real horn screw size before printing links"),
  ("KYWY-LNK", "7× U-Brackets + 2× Thighs + 2× Shins", "PETG Black", 11, "Check screwdriver clearance on top horn holes"),
  ("KYWY-FT", "Wide Non-Tip 4-Toe Flat-Sole Feet (83.5 × 62.5 mm)", "TPU 95A (Warm Paper)", 2, "Pair with weighted desk parking cradle during test"),
  ("KYWY-HD", "Head Front & Back Shells + 2× Press-Fit Black Dot Eyes", "ASA Matte", 4, "2 mm shell; eye sockets + bill root cavity"),
  ("KYWY-BIL", "Translucent Light-Pipe Bill (100.7 mm) + Amber Tip", "Clear SLA / PETG + TPU", 1, "Smoked outer tint; translucent amber TPU pilot tip"),
  ("KYWY-ELC", "Nogn Mini (RK3588) + 2S LV Body Board + Hart Mini 36 Wh", "2S1P P50B + 12 V Boost", 1, "HOLD: 2S LV board & compact 76×44×23 pack pending"),
))

#pagebreak()

= Desk Base, Feet & Expressive Actuator Stack

Build the lower non-tip desk stance and 13-servo kinematic stack on the `KYWY-HIP` chassis frame before closing the egg shells.

#build-step(
  1,
  "Assemble Non-Tip Feet, Desk Base Stance & 13-Servo Actuator Stack",
  time: "1.5 h",
  difficulty: 2,
  parts: ("KYWY-HIP ×1", "13× LX-225", "7× U-Brackets", "4× Leg Links", "2× TPU Feet"),
  tools: ("2.0 mm hex", "PH0 driver", "Desk base"),
  torque: "0.5 N·m (M3)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.5, 2.6, step: 0.9)

    // Left: weighted desk parking cradle + wide TPU 95A non-tip foot stack
    // Desk base plate (weighted steel/ballasted parking cradle) — projected cleanly within x ∈ [-5.2..-1.3], y ∈ [-1.85..0.35]
    iso-block((-2.5, 1.2, -1.20), (2.2, 1.6, 0.28), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
    // Two wide flat TPU 95A feet seated in non-tip stance
    iso-block((-2.25, 1.40, -0.92), (0.85, 0.55, 0.18), top-fill: c-surface, stroke-col: c-ok)
    iso-block((-1.25, 2.05, -0.92), (0.85, 0.55, 0.18), top-fill: c-surface, stroke-col: c-ok)
    content((-3.05, -2.28), text(font: mono-m, size: 5.8pt, fill: c-label)[NON-TIP FEET + WEIGHTED BASE])

    // Right: Exploded 5-DoF leg + hip frame + 3-DoF neck/head stack + internal cable loop
    // Hip frame plate
    iso-block((1.35, -0.75, 0.45), (2.25, 1.55, 0.24), top-fill: c-raised, stroke-col: c-text)
    // Left & Right hip-yaw servos standing in pockets
    iso-block((1.65, -0.45, 0.15), (0.65, 0.45, 0.72), top-fill: c-surface, stroke-col: c-text)
    iso-block((2.55, 0.15, 0.15), (0.65, 0.45, 0.72), top-fill: c-surface, stroke-col: c-text)

    // 3-DoF Neck/Head actuator stack above front of hip frame
    iso-block((2.85, -0.42, 1.05), (0.58, 0.42, 0.62), top-fill: c-surface, stroke-col: c-info)
    iso-block((3.12, -0.35, 1.72), (0.48, 0.42, 0.45), top-fill: c-raised, stroke-col: c-info)

    // Lower leg chain below hip frame
    let p-hip = iso(1.95, -0.25, 0.10)
    let p-knee = iso(1.95, -0.25, -0.95)
    let p-ank = iso(1.95, -0.25, -1.85)
    line(p-hip, p-knee, stroke: 3.2pt + c-surface)
    line(p-hip, p-knee, stroke: 0.8pt + c-text)
    line(p-knee, p-ank, stroke: 3.2pt + c-surface)
    line(p-knee, p-ank, stroke: 0.8pt + c-text)
    circle(p-knee, radius: 0.16, fill: c-bg, stroke: 0.65pt + c-text)

    // ONE FLAME ON PAGE: internal ≥ 10 mm strain-relieved TTL servo cable service loop!
    bezier((2.35, 0.85), (3.85, 0.45), (3.55, 1.15), (4.25, 0.75), stroke: (paint: c-sel, thickness: 1.45pt))
    bezier((3.85, 0.45), (2.75, -0.25), (3.45, 0.15), (3.05, -0.05), stroke: (paint: c-sel, thickness: 1.45pt))
    content((4.35, 0.55), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel)[≥ 10 mm CABLE LOOP \ 3× TTL BUSES])

    callout-tag((-0.45, 1.95), "1", from: iso(2.45, 0.35, 0.65), text-label: "PETG Hip Frame", side: "left")
    callout-tag((-0.45, 0.95), "2", from: iso(3.12, -0.15, 1.92), text-label: "3-DoF Neck/Head Stack", side: "left")
    callout-tag((4.25, -1.25), "3", from: p-knee, text-label: "5-DoF Leg (LX-225)", side: "right")
  }),
  actions: (
    [*Pre-assign servo IDs before bolting:* Connect each `LX-225` individually to a `7.4 V` half-duplex TTL bus debugger and program IDs `1–5` (Left leg), `6–10` (Right leg), and `11–13` (Neck pitch, Head pitch, Head yaw), centered at `500` (`120°` mid-travel).],
    [Seat the two hip-yaw servos into `KYWY-HIP` pockets with output shafts pointing down (`4 mm` case clearance below the plate).],
    [Assemble both symmetric 5-DoF legs (*hip yaw → hip roll → hip pitch → knee pitch → ankle pitch*) using `u_bracket`, `link_thigh`, and `link_shin`, then bolt the wide flat-sole `TPU 95A` four-toe feet (`KYWY-FT`) onto the ankle horns.],
    [Mount the 3-DoF expressive neck/head servo stack at the front of `KYWY-HIP` (or 2-DoF head pitch/yaw if Option A recessed socket is selected) and dress the *3 independent TTL buses* (Left leg, Right leg, Neck/Head for `~95 Hz` tick rate) with `≥ 10 mm` strain-relieved loops at every pivot.],
    [Set Kywy onto the weighted non-tip desk parking base for zero-tip balance while installing the head pod and shells.],
  ),
  check: [All 13 servos sit at mechanical neutral (`500`) with feet flat and parallel on the desk base; manual leg and neck sweeps show zero pinched TTL wires or bracket interference.],
)

#pagebreak()

= Head Pod & Translucent Amber Pilot-Light Bill

Assemble the warm-paper ASA head pod and the signature light-pipe bill with its translucent amber TPU pilot-light tip — the literal standby flame of the Pilot Light design language.

#build-step(
  2,
  "Assemble Head Pod, Light-Pipe Bill & Translucent Amber Pilot-Light Tip",
  time: "45 min",
  difficulty: 2,
  parts: ("head_front + head_back", "2× Black Dot Eyes", "KYWY-BIL Light Pipe", "Amber TPU Pilot Tip", "5 mm Root LED PCB"),
  tools: ("Soldering iron", "Plastic-safe gel adhesive", "2.0 mm hex"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.3, 2.5, step: 0.9)

    // Exploded cross-section of Head Pod + Bill Light Pipe + Amber Pilot-Light Tip!
    // Head back shell
    arc((-3.35, 0.25), start: 105deg, stop: 255deg, radius: (1.15, 1.35), anchor: "origin", stroke: 0.9pt + c-text)
    line((-3.65, 1.55), (-3.65, -1.05), stroke: (paint: c-line-hi, thickness: 0.5pt, dash: "dashed"))
    // Internal optional head-pod payload bay (audio / mic / camera expansion placeholder)
    rect((-3.15, -0.45), (-2.15, 0.95), fill: c-surface, stroke: (paint: c-info, thickness: 0.6pt, dash: (2pt, 1.8pt)))
    content((-2.65, 0.25), text(font: mono, size: 5.2pt, fill: c-info)[POD \ BAY])

    // Head front shell with eye socket + bill root collar
    arc((-1.15, 0.25), start: -75deg, stop: 75deg, radius: (1.15, 1.35), anchor: "origin", stroke: 0.9pt + c-text)
    circle((-0.55, 0.85), radius: 0.16, fill: c-bg, stroke: 0.85pt + c-text)

    // 5 mm LED emitter seated in root pocket
    rect((0.15, 0.02), (0.68, 0.48), fill: c-raised, stroke: 0.75pt + c-info)
    line((-0.55, 0.25), (0.15, 0.25), stroke: 0.8pt + c-info)

    // Translucent light-pipe bill (100.7 mm taper) with smoked matte outer skin
    line((0.95, 0.58), (4.15, 0.36), (4.15, 0.14), (0.95, -0.08), close: true, fill: c-surface, stroke: 0.85pt + c-text)
    // Light rays propagating down the core
    line((1.15, 0.25), (3.95, 0.25), stroke: (paint: c-label, thickness: 0.6pt, dash: (3pt, 1.8pt)))

    // ONE FLAME ON PAGE: translucent amber TPU pilot-light tip sliding onto bill end!
    line((4.95, 0.36), (5.75, 0.31), (5.75, 0.19), (4.95, 0.14), close: true, fill: c-sel, stroke: 0.9pt + c-sel)
    motion-arrow((4.86, 0.25), (4.25, 0.25), flame: true)
    content((5.25, 0.68), text(font: mono-m, size: 6pt, fill: c-sel)[SEAT TIP])

    // Callouts cleanly positioned above/below
    callout-tag((-4.95, 1.85), "1", from: (-4.15, 1.15), text-label: "ASA Head Shell", side: "left")
    callout-tag((-0.55, 1.98), "2", from: (-0.55, 1.02), text-label: "Press-Fit Dot Eyes (×2)", side: "right")
    callout-tag((2.55, 1.45), "3", from: (2.55, 0.48), text-label: "Smoked Light-Pipe Bill", side: "right")

    // Detail loupe on LED optical coupling + amber tip diffusion
    detail-loupe((0.55, 0.25), (-4.75, -0.85), 1.08, title: "5 mm LED Root Pocket", () => {
      rect((-0.78, -0.35), (-0.12, 0.35), fill: c-raised, stroke: 0.65pt + c-info)
      line((-0.12, -0.45), (0.78, -0.35), (0.78, 0.35), (-0.12, 0.45), close: true, fill: c-surface, stroke: 0.65pt + c-text)
      line((-0.12, 0), (0.68, 0), stroke: (paint: c-ok, thickness: 0.7pt, dash: "dashed"))
      content((0.05, -0.68), text(font: mono-m, size: 5.2pt, fill: c-text)[0 mm AIR GAP])
    })
  }),
  actions: (
    [Press the `2×` warm-black `eye` pins flush into `head_front`'s eye sockets (light interference fit; zero glue smear on matte ASA).],
    [Seat the `5 mm` high-CRI amber/RGB LED emitter squarely into the rear pocket of `KYWY-BIL` with *zero air gap* against the flat polished optical face, and route its twin `30 AWG` silicone wires back through the head-yaw center bore.],
    [Slip the translucent *amber TPU pilot-light tip* onto the end of the smoked light-pipe bill and seat it flush against the step shoulder so standby LED light concentrates into a soft `#ff6600` ember without harsh side leak.],
    [Install optional head-pod sensing/audio hardware (mic, speaker, or camera module if fitted on developer builds; baseline `ipse` desk build runs no-camera) into the internal pod bay, then close `head_front` and `head_back` onto the neck/head pitch horn.],
  ),
  check: [Bench-test LED at `5 mA` standby drive: the smoked bill body stays dark matte while the *amber tip glows evenly as a single pilot light*; at full drive, light travels cleanly along the bill with zero bright root leak at the head seam.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.1, -0.32), (-1.45, 0.32), fill: c-raised, stroke: 0.7pt + c-info)
    line((-1.45, -0.35), (1.45, -0.22), (1.45, 0.22), (-1.45, 0.35), close: true, fill: c-surface, stroke: 0.75pt + c-ok)
    rect((1.45, -0.20), (2.05, 0.20), fill: c-ok, stroke: 0.7pt + c-ok)
    content((0.0, -0.78), text(font: mono, size: s-xs, fill: c-label)[Flush LED root · Even amber tip])
  }),
  [Seat the 5 mm LED flush in the bill pocket and mask the root collar so standby glow emits only at the amber tip.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.35, -0.32), (-1.75, 0.32), fill: c-raised, stroke: 0.7pt + c-fault)
    line((-1.15, -0.35), (1.45, -0.22), (1.45, 0.22), (-1.15, 0.35), close: true, fill: c-surface, stroke: 0.75pt + c-fault)
    circle((-1.45, 0.0), radius: 0.22, fill: none, stroke: 0.8pt + c-fault)
    content((0.0, -0.78), text(font: mono, size: s-xs, fill: c-fault)[Air gap · Light leaks into ASA head])
  }),
  [Never leave an unmasked gap between the LED and bill root (creates bright halo bleed through the matte ASA head).],
)

#pagebreak()

= Monochrome Shells & Single-Cable USB-C Desk Bring-Up

Close the warm-black belly and magnetic lift-off warm-paper cap around the electronics core, then bring Kywy up over its single rear USB-C port.

#build-step(
  3,
  "Seat Electronics Core, Magnetic ASA Shells & Single-Cable USB-C Bring-Up",
  time: "1.5 h",
  difficulty: 2,
  parts: ("KYWY-SHL ×2", "8× N52 Magnets", "Nogn Mini + 2S", "USB-C Cable"),
  tools: ("2.0 mm hex", "7.4 V PSU", "USB-C PD"),
  torque: "0.6 N·m (M3)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.4, 2.5, step: 0.9)

    // Exploded vertical stack of Belly -> Electronics -> Magnetic Cap + Rear USB-C cable!
    // Lower warm-black ASA belly shell
    arc((-0.85, -0.55), start: 195deg, stop: 345deg, radius: (2.65, 1.35), anchor: "origin", stroke: 0.9pt + c-text)
    line((-3.41, -0.90), (1.71, -0.90), stroke: 0.75pt + c-line-hi)

    // Electronics stack inside belly: 2S Hart Mini + 2S LV body board + Nogn Mini
    rect((-2.60, -0.82), (0.85, -0.22), fill: c-surface, stroke: 0.75pt + c-info)
    content((-0.88, -0.52), text(font: mono, size: 5.5pt, fill: c-info)[HART MINI 2S + LV BOARD])
    rect((-2.25, -0.10), (0.50, 0.45), fill: c-raised, stroke: 0.75pt + c-text)
    content((-0.88, 0.18), text(font: mono-m, size: 5.8pt, fill: c-text)[NOGN MINI (RK3588)])

    // Upper warm-paper ASA cap floating above with 4x N52 magnet pairs
    arc((-0.85, 1.25), start: 15deg, stop: 165deg, radius: (2.65, 1.15), anchor: "origin", stroke: 0.9pt + c-text)
    line((-3.41, 1.55), (1.71, 1.55), stroke: 0.75pt + c-text)
    for mx in (-3.05, 1.35) {
      rect((mx - 0.16, 1.32), (mx + 0.16, 1.55), fill: c-info, stroke: none)
      rect((mx - 0.16, -0.90), (mx + 0.16, -0.68), fill: c-info, stroke: none)
      line((mx, 1.28), (mx, -0.65), stroke: (paint: c-info, thickness: 0.5pt, dash: (2pt, 2pt)))
    }

    // Rear single-cable USB-C panel-mount port (SparkFun CAB-15455) plugging into belly rear
    rect((-4.15, -1.32), (-3.35, -0.92), fill: c-raised, stroke: 0.8pt + c-text)
    // ONE FLAME ON PAGE: single USB-C cable insertion vector!
    motion-arrow((-6.45, -1.12), (-4.38, -1.12), flame: true, label: "USB-C PD + DATA")

    // Callouts cleanly outside
    callout-tag((3.45, 1.85), "1", from: (1.25, 1.85), text-label: "Warm-Paper ASA Cap", side: "right")
    callout-tag((3.45, 0.85), "2", from: (1.35, 1.42), text-label: "4× Ø6×3 N52 Pairs", side: "right")
    callout-tag((3.45, -0.45), "3", from: (0.85, -0.45), text-label: "2S Boost + RK3588", side: "right")
    callout-tag((3.45, -1.45), "4", from: (1.15, -1.52), text-label: "Warm-Black Belly", side: "right")
  }),
  actions: (
    [Mount the panel-mount USB-C extension (`SparkFun CAB-15455`, `2× M3×6` at `18 mm` pitch) into the rear `14 × 8 mm` belly slot and bolt `KYWY-HIP` onto the `4×` belly M3 bosses.],
    [Install the compact `Hart Mini` 2S pack (`7.2 V` nom / `8.3 V` charge cap), the `2S LV` body board (with `12 V` boost to `Nogn Mini` so a sagging 2S pack cannot brown out the `RK3588`), and `Nogn Mini`, then mate the three TTL servo buses and bill-LED lead.],
    [Bond `8×` `Ø6 × 3 mm` N52 magnets into the four opposing seam posts of `KYWY-BLY` and `KYWY-CAP` with consistent *North-up* polarity so the cap self-aligns cleanly and lifts off by hand for battery access.],
    [*Single-cable desk bring-up:* Connect a USB-C PD (up to `20 V`, `3 A` + USB 2.0) cable — or a `7.4 V / 2 A` current-limited bench DC supply on Prototype 0 — verify `Nogn Mini` boots `ipse`, scan all `13` servo IDs, confirm the amber pilot-light tip breathes in standby, and verify a stationary zero-wobble stand pose before untethering.],
  ),
  check: [Cap seats flush around the `0.2 mm` belly alignment lip with crisp magnetic snap; USB 2.0 enumerates in *both* cable flip orientations; all 13 servos report temperature & voltage (`7.2–8.3 V`) with idle draw `< 1.5 A`.],
)
