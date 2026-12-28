// Skul — Sensor & Compute Head + 2-DoF RS05 Neck Assembly Manual
// Grounded in mini/head/{ASSEMBLY,PARTS}.md, mini/head/neck/{README,PLUS-WIRE,first-power,SCREWS}.md,
// mini/head/shell/README.md, mini/base/BASE.md & web/shop/data/products/skul.yaml

#import "lib/ikea.typ": *

#let skul-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-8, 8, -4.6, 4.6, step: 1.0)

  // Bottom: Chuk Neck Lock (Ø60 x 10 arm/chest/base half + Ø48 x 6.6 plate)
  iso-drum((0, 0, -3.4), 1.85, 0.55, body-fill: c-surface, top-fill: c-raised, bore: 0.55)
  iso-drum((0, 0, -2.55), 1.55, 0.36, body-fill: c-raised, top-fill: c-surface, bore: 0.45)

  // 2-DoF RS05 Neck (Turn RS05 + 7075 milled tray + Nod RS05 + left/right printed arms)
  iso-drum((0, 0, -1.75), 1.15, 0.72, body-fill: c-surface, top-fill: c-raised, bore: 0.32)
  iso-block((-0.95, -0.75, -0.85), (1.9, 1.5, 0.32), top-fill: c-raised, stroke-col: c-text)
  // Nod RS05 horizontal cylinder silhouette + printed arms reaching up into head
  iso-block((-0.78, -0.58, -0.45), (1.56, 1.16, 0.92), top-fill: c-surface, right-fill: c-raised, left-fill: c-bg, stroke-col: c-text)

  // Exploded Jetson Orin Nano Super compute carrier hovering on 4 sprung posts
  iso-block((-1.45, -1.25, 0.85), (2.9, 2.5, 0.32), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-info)

  // Front & Rear Head Shell Halves exploded slightly apart along front-back axis
  // Front shell half (with stereo eye dishes & mouth grille)
  iso-block((1.15, -1.55, 1.55), (1.05, 3.1, 2.55), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
  // Stereo IMX219 lens dishes on front face
  circle(iso(2.2, -0.72, 2.95), radius: (0.28, 0.36), fill: c-bg, stroke: 0.75pt + c-text)
  circle(iso(2.2, 0.65, 2.95), radius: (0.28, 0.36), fill: c-bg, stroke: 0.75pt + c-text)
  // Rear shell half (with cooling duct & rear battery hood)
  iso-block((-2.45, -1.55, 1.55), (1.15, 3.1, 2.55), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)

  // ONE FLAME ON COVER: 2.4-turn flat flexible neck coil & ±70° yaw arc!
  arc((0, -1.95), start: 195deg, stop: 345deg, radius: (2.25, 0.72), anchor: "origin", stroke: (paint: c-sel, thickness: 1.45pt), mark: (start: "<", end: ">", fill: c-sel, size: 0.18))
  content((2.45, -1.95), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[±70° YAW · 428 MM FLAT COIL])
})

#show: assembly-manual.with(
  sku: "MUNI-SKUL",
  title: "Skul",
  subtitle: "Sensor & Compute Head with 2-DoF RS05 Neck and Chuk Quick-Release",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "IN DESIGN · BENCH-LIMITED TO 2 A UNTIL NECK FUSING IS DECIDED"),
  readouts: (
    ("Head Envelope", "123 × 125 × 150 mm"),
    ("Mass (Safety)", "~1.25 kg (1.5 kg max)"),
    ("2-DoF Neck", "2× RS05 · ±70° / +19°..−20°"),
    ("Head Battery", "4S 16.8 V · 17–19 Wh"),
    ("Build Time", "~2.5 hr"),
  ),
  cover-art: skul-cover-art,
  safety-gate: (
    [*No diode on the head charging wire:* whenever the internal `4S` battery is plugged in, `16.8 V` is *live* on the neck `Chuk` contact ring—even with the head powered off! Unplug the desk charger or robot pack before attaching or removing Skul; never leave an empty powered base or chest `Chuk` uncovered.],
    [*Bench-supply bring-up ONLY (`2 A` current limit):* until neck fusing is finalized in writing, power the neck *exclusively* from a `2 A`-limited bench supply with zero people inside the head's swing radius.],
    [*Thermal ceiling (`50 °C` RS05 air limit):* start Jetson Orin Nano Super in `15 W` mode (`nvpmodel -m 0`) with fan forced full (`jetson_clocks --fan`). Never run `25 W` / `MAXN` unattended inside the sealed shell.],
    [*Never lift a robot by its head.* The four shell screws carry only head mass (`~1.25 kg`); lifting the body fractures the `PA12` lugs.],
  ),
)

= Overview & Architecture

Skul is the standalone desk-agent and humanoid sensor/compute head shared across Rook Mini, Rook Full, and the `4.8 kg` steel Desk Base. Inside a two-half `PETG` or `ASA` shell (`123 W × 125 D × 150 H mm`), two printed neck arms carry an `NVIDIA Jetson Orin Nano Super` dev kit on four `10 N` isolation springs, dual stereo `IMX219` CSI cameras, dual `I2S` ear microphones, a sealed front speaker, a `USB-to-CAN` adapter, and a split `4S` `16.8 V` head buffer battery (`17–19 Wh`) that runs both compute and the two `RobStride RS05` neck actuators.

*Acoustic & optical design note:* Skul uses software *Two-Path NLMS Acoustic Echo Cancellation (AEC)* on the host compute to cancel its own voice from the dual ear microphones. By design, the production shell has *intentionally zero hardware microphone mute switch and zero mechanical camera shutter*—keeping the front eye dishes open, snag-free, and acoustically clean.

#tools-strip((
  ("Hex Keys", "1.5 – 3.0 mm metric", "M2.5 sprung posts, M3 tray/shell, M4 turn/nod discs"),
  ("Torque & Calipers", "0.2–1.0 N·m · 0.01", "0.2 N·m cover, 0.6/0.8 N·m tray, 3.2±0.2 mm springs"),
  ("Insert Iron", "350 °C · M2.5 tip", "Melt 4× M2.5 brass inserts (0.1–0.2 proud) AWAY from board"),
  ("Clay & Feelers", "Clay · 0.05 mm", "Verify 0.1–0.2 mm rest gaps & ≤ 0.6 mm shell seam gap"),
  ("PTFE & Silicone", "3M 5451 · 0.14 mm", "Single wrap on neck cover wall + seal speaker & solder ring"),
  ("2 A Supply & Meter", "0–20 V / 2 A · mV", "Mandatory current-limited bring-up & < 50 mV contact drop"),
))

#hardware-gauge-1to1((
  ("M3×4 Cover (MAX!)", 3.0, 4.0, "shcs", 2),
  ("M2.5×8 Sprung", 2.5, 8.0, "shcs", 4),
  ("M3×10 Tray FHCS", 3.0, 10.0, "fhcs", 5),
  ("M4×8 Turn FHCS", 4.0, 8.0, "fhcs", 7),
  ("M3×16 Front Low", 3.0, 16.0, "shcs", 2),
  ("M3×20 Rear Low", 3.0, 20.0, "shcs", 2),
))

#pagebreak()

#parts-manifest((
  ("NECK-RS05", "2× RobStride RS05 Actuators (191 g each, yaw & nod)", "±70° yaw · +19°/−20° nod", 2, "Set unique CAN IDs & spin once on bench first"),
  ("NECK-TRAY", "Milled 7075-T651 Tray (32 g) + Chuk Plate (33 g, 6.6 mm)", "7075-T651 + Gold Ring PCB", 1, "Integral nod stops; confirm 0.05 mm hole spec"),
  ("NECK-ARMS", "Printed Left/Right Arms, Neck Cover, Steel Pin, 4× Sleeves", "ASA (side-printed) + Steel", 1, "Print arms lying on side; 12×14 bush cut to 6.7"),
  ("COIL-LOOM", "428 mm 2.4-Turn Flat Coil (4× 22 AWG + 4× 26 AWG)", "AS22759/32 + 3M 5451 tape", 1, "Tape goes on cover WALL, never around band"),
  ("COMPUTE", "NVIDIA Jetson Orin Nano Super + 4× MCE02001 Springs", "15 W mode · 4× M2.5 inserts", 1, "Angled plugs only: ≤ 7 mm power, ≤ 9 mm USB"),
  ("SENSORS", "2× RPi Cam v2 (IMX219 ONLY) + 2× SPH0645 + MAX98357A + Spkr", "200 mm 15→22 ribbons · I2S", 1, "Verify IMX219 (NOT rev-3 IMX355); zero shutter"),
  ("HEAD-BATT", "Split 4S 16.8 V Pack (2× 64×38×11 + BMS) + Front/Rear Shells", "17–19 Wh · PETG/ASA", 1, "200 mm inter-half wire; battery plug goes LAST"),
))

#v(0.5em)

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      caps(fill: c-text)[Skul Neck Chuk Contact Map (Cross-Safe with Arm Tools)],
      caps[5 Wired Pads · 210° Empty],
    )
    #v(0.55em)
    #table(
      columns: (auto, 1.1fr, 1.1fr, 1.2fr),
      [*Angle*], [*Inner Pad (r 18.5)*], [*Outer Pad (r 21.5)*], [*Safety & Routing Note*],
      [90°], [GND], [GND], [First-make ground (47° wipe arc)],
      [150°], [Unwired (was motors +)], [GND (base/chest)], [Neck RS05 runs from head 4S battery],
      [210°], [*EMPTY (no wire)*], [*EMPTY (no wire)*], [Arm CAN sits here — kept clear by design],
      [270°], [+16.8 V Charge], [+16.8 V Charge], [1.5 A max · NO diode (live w/ battery in!)],
      [330°], [USB D−], [USB D+], [Chest robot link only (unwired on Desk Base)],
    )
  ],
)

#pagebreak()

= 2-DoF RS05 Neck & 428 mm Flexible Coil Harness

Assign unique CAN IDs to both `RS05` motors on the bench first. Melt all four `M2.5` brass inserts (`0.1–0.2 mm` proud) into the printed arms *before* bringing the Jetson near, press the four steel sleeves (`Ø6 × 5`) into the left arm, the `12 × 14` bush (`6.7 mm`) into the right arm, and glue both `Ø4.76 × 31 mm` steel pegs `21 mm` deep.

#build-step(
  1,
  "Assemble 7075 Tray, RS05 Yaw/Nod Stack & 428 mm Flat Coil",
  time: "45 min",
  difficulty: 3,
  parts: ("2× RS05", "7075 Tray & Plate", "Cover & Arms", "428 mm Coil", "3M 5451", "2× M3×4 (MAX)"),
  tools: ("2–3 mm hex", "0.05 feeler"),
  torque: "0.2 / 0.6 / 0.8 N·m",
  loctite: "243",
  art: cetz.canvas(length: 0.82cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.0, 2.0, step: 0.9)

    // Left: Orthographic cutaway of 2-DoF neck stack (Chuk plate -> Turn RS05 -> Tray -> Nod RS05)
    rect((-4.7, -1.75), (-1.1, -1.35), fill: c-raised, stroke: 0.8pt + c-text)
    rect((-4.3, -1.35), (-1.5, -0.3), fill: c-surface, stroke: 0.75pt + c-text)
    line((-4.6, -0.3), (-1.2, -0.3), (-1.2, 1.38), (-1.6, 1.38), (-1.6, 0.02), (-4.2, 0.02), (-4.2, 1.48), (-4.6, 1.48), close: true, fill: c-raised, stroke: 0.8pt + c-text)
    rect((-4.08, 0.18), (-1.72, 1.3), fill: c-surface, stroke: 0.75pt + c-text)
    line((-1.66, 0.18), (-1.66, 1.3), stroke: 1.1pt + c-ok)
    line((-4.95, -0.14), (-4.45, -0.14), stroke: 1.2pt + c-info)

    // Right: Plan view of 2.4-turn 428 mm flat coil around Turn RS05 + 3M 5451 wall tape
    circle((2.7, 0.05), radius: 1.72, fill: c-surface, stroke: 0.85pt + c-text)
    circle((2.7, 0.05), radius: 1.6, fill: none, stroke: 1.0pt + c-info)
    // ONE FLAME ON PAGE: 2.4-turn flat flexible coil spiral!
    circle((2.7, 0.05), radius: 1.4, fill: none, stroke: 1.15pt + c-sel)
    circle((2.7, 0.05), radius: 1.22, fill: none, stroke: 1.15pt + c-sel)
    arc((2.7, 0.05), start: 30deg, stop: 190deg, radius: 1.04, anchor: "origin", stroke: 1.15pt + c-sel)
    circle((2.7, 0.05), radius: 0.85, fill: c-raised, stroke: 0.75pt + c-text)

    callout-tag((-5.45, 1.38), "1", from: (-4.4, 1.38), text-label: "Left M3 0.8", side: "left")
    callout-tag((-5.45, -0.14), "2", from: (-4.85, -0.14), text-label: "M3×4 MAX", side: "left")
    callout-tag((4.95, 1.32), "3", from: (3.95, 1.15), text-label: "3M 5451 ON WALL", side: "right")
    callout-tag((4.95, -1.18), "4", from: (3.75, -0.88), text-label: "428 mm · 2.4 turns", side: "right")
  }),
  actions: (
    [*Yaw base & tray:* bolt the `6.6 mm` `7075` `Chuk` plate to the turn `RS05` (`4× M3×12` FHCS), add the low-head `M3` turn-stop screw (`2.0 mm` high), and bolt the right arm's steel pin from *inside* (`1× M4×8` FHCS) before the nod motor blocks it.],
    [*Cover & nod motor:* stick one `0.14 mm` `3M 5451` PTFE tape layer on the cover *inside wall*, drop the tray in from above, fit turn `RS05` from below (`6× M4×8` to `0.6 N·m`), and lock cover seats with `2× M3×4` + `Ø9` washers (`0.2 N·m`—*never > 4 mm!*). Seat nod `RS05`, torque degreased left `M3` (`2× M3×8`, `2× M3×10`, `0.4 → 0.8 N·m`), shim right gap `≤ 0.05 mm`, and torque `3× M3×10`.],
    [*Arms & `428 mm` coil (`PLUS-WIRE.md`):* bolt left arm through sleeves (`4× M4×8`) with finger between stops; slip right arm on pin. Feed the `428 mm` (`2.4`-turn) band (`4× 22 AWG` + `4× 26 AWG`) from below, tie fixed end beside turn plug and moving end to cover, and seat wires in the 6 rear slots (`0.36 mm` recessed) with neutral silicone.],
    [*5-wire neck ring:* solder `90°` GND ×2, `270°` +16.8 V charge, `330°` USB ×2 (leave `210°` empty; motors run from head battery, not `150°`). Varnish joints, tape slot edge, seat pads `0–0.2 mm` recessed.],
  ),
  check: [Turn and nod stop-to-stop by hand (`±70°` yaw, `20°` down, `19°` back) with zero rub; `0.05 mm` feeler cannot enter seats; `OPEN` between `+16.8 V` and `GND` at every extreme.],
)

#do-dont(
  cetz.canvas(length: 0.78cm, {
    import cetz.draw: *
    circle((0, 0), radius: 0.82, fill: c-bg, stroke: 0.75pt + c-text)
    circle((0, 0), radius: 0.72, fill: none, stroke: 1.0pt + c-ok)
    circle((0, 0), radius: 0.54, fill: none, stroke: 0.9pt + c-info)
    content((0, -1.12), text(font: mono, size: s-xs, fill: c-label)[1× 3M 5451 on WALL · M3×4 max])
  }),
  [Apply a single `0.14 mm` layer of `3M 5451` glass tape to the *cover wall* (`2°` cost) and use `M3×4` screws ONLY on cover seats.],
  cetz.canvas(length: 0.78cm, {
    import cetz.draw: *
    circle((0, 0), radius: 0.82, fill: c-bg, stroke: 0.75pt + c-text)
    circle((0, 0), radius: 0.54, fill: none, stroke: 1.8pt + c-fault)
    content((0, -1.12), text(font: mono, size: s-xs, fill: c-fault)[Tape on coil (−9°!) or M3×6 hits stator])
  }),
  [Never wrap tape around the coil band (steals `9°` of yaw and binds!) and never install `> 4 mm` cover screws (gouges stator).],
)

#pagebreak()

= Compute Carrier, Stereo CSI Cameras, Audio & Head Battery

#build-step(
  2,
  "Clay-Shim Rests, Mount Jetson on Springs & Fit Front Sensors",
  time: "40 min",
  difficulty: 2,
  parts: ("Jetson Orin Nano Super", "4× MCE02001 Springs", "2× IMX219", "Speaker + Amp", "2× SPH0645", "USB-CAN"),
  tools: ("2.0 mm hex", "Calipers", "Clay"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.2, 2.3, step: 0.9)

    // Left: Sprung Jetson post detail (brass insert 0.1-0.2 proud + 1.6 PCB + MCE02001 spring set to 3.2 ± 0.2 mm!)
    rect((-5.8, -1.75), (-3.8, -0.55), fill: c-surface, stroke: 0.75pt + c-text) // Arm post
    rect((-5.25, -0.95), (-4.35, -0.35), fill: c-warn, stroke: 0.65pt + c-text) // Brass insert 0.15 proud!
    rect((-6.2, -0.35), (-3.4, 0.02), fill: c-raised, stroke: 0.8pt + c-info) // 1.6 mm Jetson PCB
    // Coil spring MCE02001 compressed to 3.2 ± 0.2 mm above PCB
    for k in range(5) {
      let y0 = 0.05 + k * 0.19
      line((-5.15, y0), (-4.45, y0 + 0.09), stroke: 0.8pt + c-sel)
      line((-4.45, y0 + 0.09), (-5.15, y0 + 0.19), stroke: 0.8pt + c-sel)
    }
    rect((-5.25, 1.02), (-4.35, 1.32), fill: c-raised, stroke: 0.75pt + c-text) // M2.5x8 cap head
    dim-line((-4.35, 0.02), (-4.35, 1.02), "3.2±0.2", offset: (0.85, 0))
    content((-4.8, -2.02), text(font: mono-m, size: 5.4pt, fill: c-sel)[SET BY LENGTH (NOT TORQUE)])

    // Right: Front shell interior layout (2x IMX219 plugs UP, speaker, amp, CAN shelf, ear mics)
    rect((0.35, -1.55), (6.45, 1.85), fill: c-surface, stroke: 0.8pt + c-text)
    // Left & Right IMX219 cameras with ribbon plugs facing UP!
    rect((1.05, 0.25), (2.55, 1.35), fill: c-raised, stroke: 0.75pt + c-text)
    rect((4.25, 0.25), (5.75, 1.35), fill: c-raised, stroke: 0.75pt + c-text)
    line((1.8, 1.35), (1.8, 1.72), stroke: 1.2pt + c-info, mark: (end: ">", fill: c-info, size: 0.14))
    line((5.0, 1.35), (5.0, 1.72), stroke: 1.2pt + c-info, mark: (end: ">", fill: c-info, size: 0.14))
    content((1.8, 0.8), text(font: mono-m, size: 5.4pt, fill: c-text)[IMX219 L])
    content((5.0, 0.8), text(font: mono-m, size: 5.4pt, fill: c-text)[IMX219 R])
    // USB-CAN shelf over mouth speaker
    rect((2.35, -0.52), (4.45, -0.02), fill: c-raised, stroke: 0.65pt + c-info)
    content((3.4, -0.27), text(font: mono, size: 5.1pt, fill: c-info)[USB-CAN STRAP])
    rect((2.15, -1.35), (4.65, -0.68), fill: c-bg, stroke: 0.7pt + c-text)
    content((3.4, -1.02), text(font: mono-m, size: 5.3pt, fill: c-text)[SPEAKER + SILICONE])
    // Left wall MAX98357A amp + Left/Right SPH0645 ear mics
    rect((0.52, -1.25), (1.25, -0.35), fill: c-raised, stroke: 0.65pt + c-ok)
    content((0.88, -0.8), text(font: mono, size: 4.8pt, fill: c-ok)[AMP])
    circle((0.68, 0.1), radius: 0.18, fill: c-ok)
    circle((6.12, 0.1), radius: 0.18, fill: c-ok)
    content((3.4, -1.95), text(font: mono-m, size: 5.4pt, fill: c-label)[TWO-PATH NLMS AEC · ZERO MUTE SW · ZERO SHUTTER])
  }),
  actions: (
    [*Clay-shim the four shell rests BEFORE installing the Jetson:* place clay + cling film on all four arm rests, screw both shell halves closed, remove, measure clay thickness, and bond `0.1 mm` shims until every rest measures `0.1–0.2 mm` clear. Confirm shell seam gap is `≤ 0.6 mm` everywhere.],
    [*Mount Jetson Orin Nano Super on springs:* confirm every `M2.5` brass insert stands `0.1–0.2 mm` proud of plastic, center the board in its hole play, and thread `4× M2.5×8` (pre-applied dry threadlocker on last `3 mm` only) through `Murphy & Read MCE02001` springs until each spring measures *`3.2 ± 0.2 mm` long* (`~10 N` clamp, set by calipers—*never* tightened solid!).],
    [*Populate the front shell half on the bench:* fasten `2×` `RPi Camera Module 2` (`IMX219` sensor only—verify via driver; rev-3 `IMX355` is unsupported) with `8× 2.0×6` plastic screws, *ribbon plugs facing UP* (`2 mm` shell clearance; software flips `180°`). Seal the `Same Sky` speaker behind the mouth with neutral silicone, tape the `MAX98357A` amp (`Adafruit 3006`) to the left wall pad, and strap the `USB-CAN` adapter onto its shelf.],
    [*Route ribbons, I2S audio & angled plugs:* fold the `200 mm` `15→22` pin CSI ribbons cleanly (right slack over Jetson under battery; left slack between cameras; verify `2.6 mm` / `5.3 mm` headroom under front battery). Wire the two `SPH0645` ear mics (`Adafruit 3421`) behind the ear grilles and amp to the 40-pin header (`12` CLK, `35` FS, `38` IN, `40` OUT, `3.3 V`, `5 V`, `GND`)—echo cancellation is handled in software (Two-Path NLMS AEC), with zero mute switch or shutter. Use *angled plugs only* (`≤ 7 mm` power pointing rearward, `≤ 9 mm` USB) with `2 mm` board slack.],
  ),
  check: [All four board springs read `3.2 ± 0.2 mm`; pressing a corner of the Jetson gives slightly and rebounds; fan lead lies completely flat below the cooling hood; zero contact between shell and computer (`≥ 0.95–1.60 mm` at all five clay checkpoints).],
)

#pagebreak()

= Battery Closure, Chuk Neck Lock & First-Power Bring-Up

#build-step(
  3,
  "Install Split 4S Battery, Snap Rear Shell & Lock onto Chuk",
  time: "25 min",
  difficulty: 2,
  parts: ("Split 4S Pack + BMS", "Battery Holders", "Front & Rear Shells", "M3×16 / M3×20 / M3×8"),
  tools: ("2.0 / 2.5 mm hex", "Adhesive"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.2, 2.2, step: 0.9)

    // Left: Side cutaway of straight-along-X rear shell closure + 2.5 flat turns of 200 mm battery wire
    rect((-5.9, -1.15), (-2.75, 1.45), fill: c-surface, stroke: 0.8pt + c-text)
    rect((-5.4, 0.72), (-3.25, 1.25), fill: c-raised, stroke: 0.7pt + c-info)
    rect((-1.75, -1.15), (0.65, 1.45), fill: c-surface, stroke: 0.8pt + c-text)
    rect((-1.4, 0.45), (0.28, 1.15), fill: c-raised, stroke: 0.7pt + c-info)
    circle((-2.25, 0.15), radius: 0.34, fill: none, stroke: 0.95pt + c-ok)
    circle((-2.25, 0.15), radius: 0.22, fill: none, stroke: 0.95pt + c-ok)
    // ONE FLAME ON PAGE: straight horizontal closure arrow (label cleanly below!)
    motion-arrow((-0.45, -1.55), (-2.55, -1.55), flame: true)
    content((-1.5, -1.92), text(font: mono-m, size: 5.4pt, fill: c-sel)[STRAIGHT IN (NEVER LIFT)])

    // Right: Two Chuk Neck Lock Release Modes (Desk/Mini button vs Rook Full 180° rear 3.4 mm pinhole!)
    rect((1.35, 0.22), (6.75, 1.72), fill: c-surface, stroke: 0.7pt + c-text)
    content((4.05, 1.28), text(font: mono-sb, size: 5.6pt, fill: c-text)[A · DESK BASE / ROOK MINI])
    content((4.05, 0.68), text(font: mono, size: 5.1pt, fill: c-label)[External cap/button · Press 2.5 mm + −45°])

    rect((1.35, -1.68), (6.75, -0.18), fill: c-surface, stroke: 0.7pt + c-info)
    content((4.05, -0.58), text(font: mono-sb, size: 5.6pt, fill: c-info)[B · ROOK FULL (180° ROTATED CHUK)])
    content((4.05, -1.2), text(font: mono, size: 5.1pt, fill: c-label)[Rear 3.4 mm pinhole (3 mm below seam) \ Insert 2.5 mm hex key + twist −45°])
  }),
  actions: (
    [*Front battery & front shell:* glue the front battery holder flat under the front roof, slide the front `2S` half in from behind with the `BMS` taped left of the fan, seat the front shell onto the neck arms, plug in cameras, amp, CAN adapter, and nod motor, and fasten `2× M3×16` low heads from below.],
    [*Rear battery & `200 mm` inter-half slack:* seat the rear `2S` half + rear holder (duct hood) straight back into the open rear shell (`1.5°` final tip, `2× M3×8` self-cutting screws). Coil the `200 mm` inter-half wire into `2.5` flat turns on top of the Jetson USB block (left side, USB cables below it).],
    [*Connect battery plug LAST & snap rear shell:* plug in power, USB, ear mics, and finally the keyed battery plug. Tuck wire slack, slide the rear shell *straight forward along X* (never lift over the arms!) until both top spring hooks snap home, and torque `2× M3×20` low heads underneath.],
    [*Lock onto Desk Base or Robot Neck (supply UNPLUGGED!):* drop Skul onto `CHUK-ARM` and twist `+45°` until the latch pin snaps home. To release: on the *Desk Base / Rook Mini*, press the rear cap/button and twist `−45°`; on *Rook Full*, the chest `Chuk` is rotated `180°`, so insert a `2.5 mm` hex key into the *rear `3.4 mm` pinhole* (`3 mm` below the neck seam) and twist `−45°`.],
  ),
  check: [Rear shell closes flush (`≤ 0.6 mm` seam gap) with both spring hooks engaged; opening sequence reverses strictly (unplug charger → remove 2 rear screws → pull lower edge back to unhook → unplug battery FIRST).],
)

#build-step(
  4,
  "First-Power Head Bring-Up (first-power.md · 2 A Bench Limit)",
  time: "20 min",
  difficulty: 3,
  parts: ("Locked Skul on Desk Base / Test Fixture", "2 A Current-Limited Bench Supply", "Thermometer at nod motor"),
  tools: ("Multimeter", "SSH / Serial terminal"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -1.6, 1.75, step: 0.9)

    // 4-gate first-power commissioning sequence strip (zero extra flame — Step 3 holds page flame!)
    let xs = (-5.2, -1.75, 1.75, 5.2)
    let hdrs = ("1 · 2 A BENCH ONLY", "2 · CONTACT < 50 mV", "3 · WRITE CSP LIMITS", "4 · THERMAL 45 / 50 °C")
    let vals = ("16.8 V · 2.0 A max\nNo hands in reach", "1 A load drop check\n> 100 mV = REJECT", "0x700B: 0.5 N·m\n0x7017: 90°/s · 1.5 A", "nvpmodel -m 0 (15 W)\nFan full · Park @ 50 °C")
    let cols = (c-warn, c-info, c-text, c-ok)
    for i in range(4) {
      let x = xs.at(i)
      rect((x - 1.5, -0.95), (x + 1.5, 1.05), fill: c-surface, stroke: 0.75pt + cols.at(i))
      content((x, 0.62), text(font: mono-sb, size: 5.3pt, fill: cols.at(i))[#hdrs.at(i)])
      content((x, -0.25), text(font: mono, size: 5.1pt, fill: c-text)[#vals.at(i)])
      if i < 3 {
        line((x + 1.52, 0.05), (xs.at(i + 1) - 1.52, 0.05), stroke: 0.8pt + c-label, mark: (end: ">", fill: c-label, size: 0.12))
      }
    }
    content((0, -1.35), text(font: mono-m, size: 5.4pt, fill: c-warn)[LIMITS RESET ON POWER-OFF: ALWAYS WRITE & READ BACK BOTH RS05 BEFORE MOTION])
  }),
  actions: (
    [*Contact-resistance & open-circuit gate:* with motors unplugged and Skul locked, confirm `OPEN` between `+16.8 V` and `GND` across full yaw and nod. Pass `1.0 A` from the bench supply and measure voltage drop across each closed ground and power contact (`~20 mV` nominal; `> 50 mV` clean gold pads; `> 100 mV` do not use).],
    [*Boot Jetson in `15 W` mode:* apply `16.8 V` limited to `2.0 A` (nobody within reach), set `nvpmodel -m 0` (`15 W` Super mode) and force the kit fan to full (`jetson_clocks --fan`). Verify both `IMX219` stereo cameras, `I2S` ear mics, speaker, and Two-Path NLMS AEC pipeline enumerate cleanly.],
    [*Write & read back `RS05` CSP limits (mandatory after every power-on):* switch both neck motors to Position Mode (CSP) and write `0x700B` torque limit `= 0.5 N·m`, `0x7017` speed limit `= 90°/s`, and `0x7018` phase current limit `= 1.5 A` (`~0.12 A` bus draw vs `15 A` unlimited!). Read back all three registers from both motors *before* enabling motion.],
    [*Thermal soak check:* monitor reported motor temperatures and an external thermometer at the nod motor under `15 W` normal load. Software must shed non-walking tasks at `45 °C` and park the head gently to rest before disabling motors at `50 °C`—never let an upright head drop limp.],
  ),
  check: [Both `RS05` motors track gentle yaw (`±67°` soft stop) and nod (`+18°/−19°` soft stop) smoothly at `< 0.4 A` total draw; contact drops `< 50 mV`; nod-motor air stabilizes `< 50 °C` in `15 W` mode.],
)
