// Lymb — Tabletop & Humanoid Robot Arm Assembly Manual (Mini, Pro, Max + 4.8 kg Desk Base)
// Grounded in full/arm/{README,WIRES,PARTS}.md, mini/arm/build/{MINI-ASSEMBLY,MINI-PARTS,MINI-FIRST}.md,
// mini/base/BASE.md & web/shop/data/products/lymb-{mini,pro,max}.yaml

#import "lib/ikea.typ": *

#let lymb-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-8, 8, -4.6, 4.6, step: 1.0)

  // Bottom: Ø190 x 24 mm 4.8 kg steel Desk Base + recessed Chuk pocket
  iso-drum((0, 0, -3.5), 2.75, 0.55, body-fill: c-surface, top-fill: c-raised, bore: 1.05, bolt-circle: 0.72, bolt-count: 6)
  // Rear USB-C & latch cap indicator on base rim
  iso-block((2.15, -0.35, -3.4), (0.55, 0.7, 0.35), top-fill: c-surface, stroke-col: c-edge)

  // Shoulder turret & J1/J2 drums (exploded slightly above base)
  iso-drum((0, 0, -1.9), 1.35, 0.85, body-fill: c-surface, top-fill: c-raised, bore: 0.4, bolt-circle: 0.85, bolt-count: 6)
  // Flat 7075 upper-arm side plates rising diagonally
  iso-block((-0.55, -0.45, -0.65), (1.1, 0.25, 2.35), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
  iso-block((-0.55, 0.35, -0.65), (1.1, 0.25, 2.35), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
  // Solid lower end block tying plates
  iso-block((-0.48, -0.2, 1.1), (0.96, 0.55, 0.5), top-fill: c-raised, stroke-col: c-text)

  // Elbow drum + forearm reaching right-upward
  iso-drum((0.2, 0.1, 1.8), 1.05, 0.75, body-fill: c-surface, top-fill: c-raised, bore: 0.35)
  // Forearm angle & calm 2-DoF wrist housing
  iso-block((0.8, -0.25, 2.05), (2.25, 0.58, 0.48), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
  // Wrist Chuk disc at end of forearm
  iso-drum((3.3, 0.05, 1.95), 0.78, 0.36, body-fill: c-surface, top-fill: c-raised, bore: 0.25, bolt-circle: 0.5, bolt-count: 6)

  // ONE FLAME ON COVER: Internal ≥ 9 mm rolling cable loop path from shoulder to wrist Chuk!
  let w0 = iso(0.0, 0.0, -2.55)
  let w1 = iso(0.0, 0.0, -1.05)
  let w2 = iso(0.0, 0.05, 0.55)
  let w3 = iso(0.2, 0.1, 2.15)
  let w4 = iso(3.3, 0.05, 2.32)
  bezier(w0, w1, (-1.1, -1.8), (1.0, -1.5), stroke: (paint: c-sel, thickness: 1.5pt))
  bezier(w1, w3, (-0.85, 0.4), (-0.75, 1.7), stroke: (paint: c-sel, thickness: 1.5pt))
  line(w3, w4, stroke: (paint: c-sel, thickness: 1.5pt), mark: (end: ">", fill: c-sel, size: 0.2))
  content((3.95, 3.85), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[INTERNAL WIRE PATH · R ≥ 9 MM])
})

#show: assembly-manual.with(
  sku: "MUNI-LYMB",
  title: "Lymb",
  subtitle: "Tabletop & Humanoid Robot Arm — Mini, Pro, Max & 4.8 kg Steel Desk Base",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "PREORDER / IN DESIGN · MEASURE REAL MOTOR THREADS BEFORE TORQUE"),
  readouts: (
    ("Lineup", "Mini · Pro · Max"),
    ("Payload (Flange)", "0.5 / 1.0 / 3.0 kg"),
    ("Reach (Jaw Tips)", "590 / 766 / 780 mm"),
    ("Desk Base", "Ø190 × 24 mm · 4.8 kg"),
    ("Build Time", "~3.5 hr"),
  ),
  cover-art: lymb-cover-art,
  safety-gate: (
    [*Measure every blind motor thread before torquing.* Hand-thread each screw to its head first; if it bottoms early, it clamps nothing and will strip the aluminum housing.],
    [*Never leave an energized `chuk` open.* On rev-1 arms `EN` is unswitched: `48 V` (arm) or `16.8 V` (desk base) is present whenever the port or USB-C supply is live. Unplug supply, wait for CAN silence + `10 s`, and verify `< 12 V` before changing tools.],
    [*Flat 7075 plates and solid end blocks rely on dry clamp friction.* Degrease mating faces and `12.9` fasteners before Loctite `243`; never reuse shoulder `M4` screws after yielding.],
    [*48 V / 600 W bus hazard:* Use `Nerv` (or a `3–10 Ω ≥ 50 W` braking bleed resistor plus a hard-wired E-stop cutting `48 V`). A software stop is never a safety stop.],
  ),
)

= Overview & Variant Matrix

Lymb is Municipal Robotics' six-axis bench arm and seven-axis humanoid arm architecture: laser-cut and milled flat `7075-T651` structural plates bolted to solid edge-tapped end blocks, smooth inner-lid `PA12` or `ASA` shells with zero exposed exterior cables, and a universal v3 `Chuk` quick-release wrist.

Every wire runs internally with rolling hairpin loops sized to `R ≥ 9 mm` inside bend radius so nothing snags on fixtures or wears through in continuous motion. The same mechanical build discipline covers the entire line—from the bench-scale `Lymb Mini` to `Lymb Pro`, `Lymb Max`, and the `4.8 kg` solid steel Desk Base.

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      caps(fill: c-text)[Lymb Lineup & Actuator Matrix (Modelled / Design Specifications)],
      caps[Universal Chuk v3 Wrist],
    )
    #v(0.55em)
    #table(
      columns: (auto, 1.35fr, auto, auto, auto, auto),
      [*Variant*], [*Actuator Complement (J1 → Wrist)*], [*Payload*], [*Reach (Flange / Jaw)*], [*Arm Mass*], [*Wrist Chuk*],
      [Lymb Mini], [Shoulder `RS02` (twin bench / `RS06` study), Roll/Elbow `RS00`, Wrist `EL05`], [0.5 kg], [467 / 590 mm], [4.58 kg], [EL05 (`Ø24` M4)],
      [Lymb Pro], [Humanoid 7-DoF: `RS03` shoulder, `RS06` roll/elbow, `RS00` wrist · Bench: `RS04`/`RS02`/`RS00`], [1.0 kg], [625 / 766 mm], [9.83 kg], [RS00 (`Ø27` M3)],
      [Lymb Max], [Twin `RS04` shoulder, `RS04` J1/J3/J4, `RS03` wrist pitch, `RS00` J7 (and `RS02` bench opt.)], [3.0 kg], [639 / 780 mm], [11.88 kg], [RS00 (`Ø27` M3)],
    )
  ],
)

#tools-strip((
  ("Hex Keys", "1.3 – 10 mm metric", "M2.5 stop screw through M5 elbow bolts & M16 bearing pin"),
  ("Torque Driver", "0.4–6 & 25 N·m", "Cross-pattern motor & end-block torque; J2 bearing pin"),
  ("Calipers & Feeler", "0.01 · 0.05 / 0.3 mm", "Verify blind motor hole depths, loop gaps & flush seats"),
  ("Meter & USB-CAN", "Ω · V DC · 1 Mbit/s", "Continuity/short check, < 12 V bleed & motor ID setup"),
  ("Loctite & IPA", "243 · Degreaser", "Degrease 7075 faces & 12.9 screws; paint-mark heads"),
  ("Wire Tape & Ties", "Polyimide · 2.5 mm", "Line every metal wire edge before pulling silicone leads"),
))

#hardware-gauge-1to1((
  ("M3×8 FHCS (90°)", 3.0, 8.0, "fhcs", 30),
  ("M3×12 SHCS", 3.0, 12.0, "shcs", 16),
  ("M4×10 FHCS (90°)", 4.0, 10.0, "fhcs", 14),
  ("M4×12 SHCS (Base)", 4.0, 12.0, "shcs", 6),
  ("M4×20 SHCS", 4.0, 20.0, "shcs", 12),
  ("M5×16 FHCS (90°)", 5.0, 16.0, "fhcs", 12),
))

#pagebreak()

#parts-manifest((
  ("BASE-DISC", "Desk Base Disc (Ø190 × 24 mm, 14.5 mm pocket)", "Steel, 4.8 kg + non-slip ring", 1, "Keep 6× M4 threads, seat & pocket uncoated"),
  ("BASE-LATCH", "Desk Base Cap, Longer Button, Power Holder & Key", "PETG/ASA + 17-4PH", 1, "Verify USB-C socket protrusion before printing"),
  ("ARM-7075", "Shoulder Bracket, Arm Plates, Elbow Plates & End Blocks", "7075-T651 (≥ 435 MPa yield)", 1, "Check 90° cone countersinks & deburr wire slots"),
  ("FOREARM-A", "Milled Forearm Angles a1–a4 + Bearing Pin & 20×23 Bush", "7075-T651 + PAP2010 bush", 1, "Verify a2 plug notch & a3 1 mm wire bevel"),
  ("WIRE-LOOM", "20 AWG Silicone Power (≤ 1.5 OD) + Thin CAN (≤ 1.8 OD)", "Fine-strand + XT30(2+2)-F", 1, "Bare ends until pulled through slots; add tape"),
  ("SHELL-KIT", "Smooth Inner-Lid Shells (Shoulder, Upper, Elbow, Wrist)", "PA12 MJF or ASA (1.8 mm wall)", 1, "9× M3 plastic screws all on body-facing side"),
  ("CHUK-ARM", "Wrist / Base Chuk v3 Half (RS00, EL05, or Chest)", "7075-T6 Black Anodized", 1, "Pre-assembled per MUNI-CHUK-V3 manual"),
))

#v(0.5em)

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      caps(fill: c-text)[Internal Wire Loop & Bend-Radius Budget (WIRES.md)],
      caps[20 AWG ≤ 1.5 OD · CAN ≤ 1.8 OD],
    )
    #v(0.55em)
    #table(
      columns: (1.2fr, 1.3fr, auto, auto),
      [*Joint*], [*Routing Geometry*], [*Free Length*], [*Min Inside R*],
      [Shoulder J1 (±120°)], [Dual hairpins (Loop A power+CAN, Loop B power, 52° sep.)], [160 mm each], [9 mm (8 CAN)],
      [Shoulder J2 (−12°..145°)], [Flat side-by-side in 2.1 mm rear-leg gap → pivot hairpin], [165 mm], [10 mm (8.5 CAN)],
      [Upper-Arm Turn (±150°)], [Rolling hairpin below motor ring around elbow plates], [185 mm], [14 mm],
      [Elbow (−14°..125°)], [Flat side-by-side across back of motor (2.9 mm slot)], [90–110 mm], [15 mm],
      [Forearm Turn (±150°)], [Rolling hairpin around forearm motor], [145 mm], [9.4 mm],
      [Wrist (±30° / ±70° palm)], [3.1 mm knuckle slot → 2.7 mm rear cheek behind a3], [66–70 mm], [17 / 11 mm],
    )
  ],
)

#pagebreak()

= Desk Base Assembly (Ø190 × 24 mm · 4.8 kg)

Build the heavy steel Desk Base first when deploying Lymb or Skul on a workbench. Follow the exact order below—`base-cap` hooks over the extended release button and cannot be inserted before the `Chuk` half is bolted down.

#build-step(
  1,
  "Seat Chuk Half, Release Cap & Rear Power Holder in Steel Disc",
  time: "25 min",
  difficulty: 2,
  parts: ("BASE-DISC (4.8 kg)", "CHUK-ARM", "base-button", "base-cap", "holder + key", "6× M4×12", "M2.5×14"),
  tools: ("2/3 mm hex", "Soldering iron"),
  torque: "2.5 N·m (M4)",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.5, 2.5, step: 0.9)

    // Cross-section through Ø190 x 24 mm steel desk base (clean IKEA orthographic cutaway)
    // Main steel body: x = -5.6 to +3.9, y = -1.55 to +0.85
    rect((-5.6, -1.55), (3.9, 0.85), fill: c-surface, stroke: 0.85pt + c-text)
    // Central 14.5 mm deep Chuk pocket: x = -2.4 to +1.3, y = -0.30 to +0.85
    rect((-2.4, -0.30), (1.3, 0.85), fill: c-bg, stroke: 0.6pt + c-line-hi)
    // Wire ring under Chuk (r 17..24, 3 mm deep) + Ø5 rear wire tunnel to power pocket
    rect((-1.8, -0.62), (0.7, -0.30), fill: c-bg, stroke: 0.45pt + c-info)
    rect((0.7, -0.62), (2.05, -0.38), fill: c-bg, stroke: 0.45pt + c-info)
    // Drain channel down + out outside non-slip ring
    rect((-1.5, -1.55), (-1.2, -0.62), fill: c-bg, stroke: 0.4pt + c-line-hi)
    // Rear 19x38x10 power holder pocket (x = 2.05 to 3.9, y = -0.95 to +0.05)
    rect((2.05, -0.95), (3.9, 0.05), fill: c-bg, stroke: 0.6pt + c-line-hi)
    // Power holder & board inside rear pocket
    rect((2.2, -0.82), (3.85, -0.08), fill: c-raised, stroke: 0.7pt + c-text)
    // Retention key entering from below (x = 2.35..2.85)
    rect((2.35, -1.95), (2.85, -1.15), fill: c-raised, stroke: 0.7pt + c-info)
    line((2.6, -1.12), (2.6, -0.84), stroke: (paint: c-info, thickness: 0.6pt, dash: (2pt, 1.8pt)))

    // Chuk half hovering/dropping straight down into 14.5 mm pocket (stands 1.0 mm proud!)
    rect((-2.25, 1.35), (1.15, 2.2), fill: c-raised, stroke: 0.8pt + c-text)
    // Longer 17-4PH button protruding right
    rect((1.15, 1.62), (1.85, 1.96), fill: c-surface, stroke: 0.7pt + c-text)
    // Printed release cap dropping from above over the button
    line((1.55, 1.15), (2.45, 1.15), (2.45, 1.52), (1.85, 1.52), (1.55, 1.30), close: true, fill: c-raised, stroke: 0.7pt + c-text)

    // ONE FLAME ON PAGE: straight-down drop arrow for Chuk half
    motion-arrow((-0.55, 1.28), (-0.55, 0.35), flame: true, label: "1. DROP IN")

    // Dimensions & Callouts (placed cleanly in open whitespace!)
    dim-line((-5.6, -1.55), (-5.6, 0.85), "24 mm", offset: (-0.75, 0))
    callout-tag((-4.1, 1.8), "1", from: (-2.25, 1.8), text-label: "CHUK-ARM (+1.0 proud)", side: "left")
    callout-tag((3.4, 1.95), "2", from: (2.15, 1.42), text-label: "Cap (2.5 down -> 1.44 in)", side: "right")
    callout-tag((3.55, -2.05), "3", from: (2.85, -1.6), text-label: "3-rib Key (from below)", side: "right")
    callout-tag((-3.9, -2.05), "4", from: (-1.35, -1.55), text-label: "Water drain (outside ring)", side: "left")

    // Magnifying detail loupe on rear USB-C holder insulation & key stop (cleanly clear on right!)
    detail-loupe((3.45, -0.45), (5.85, -0.15), 1.15, title: "USB-C Pocket", () => {
      rect((-0.72, -0.35), (0.72, 0.45), fill: c-surface, stroke: 0.6pt + c-text)
      rect((-0.45, -0.12), (0.62, 0.22), fill: c-raised, stroke: 0.6pt + c-info)
      content((0, -0.62), text(font: mono-m, size: 4.8pt, fill: c-text)[9.3×3.6 · 1.0 INS])
    })
  }),
  actions: (
    [*Pre-assemble `CHUK-ARM` first:* install latch pin, `D20470` spring, *longer* `base-button`, stop screw (`1/2` turn back), 3 leaf springs, and pogo holders (`90°` GND ×2, `150°` out GND, `270°` +16.8 V ×2; leave `210°` empty).],
    [*Route wires & drop `CHUK-ARM` straight down* into the `14.5 mm` pocket (top stands `1.0 mm` proud of steel disc). Pull leads through the `r 17–24 mm` ring and `Ø5 mm` rear tunnel; torque `6× M4×12` into steel (`9.2 mm` thread, `2.5 N·m`, Loctite `243`).],
    [*Install `base-cap` from above* so its ramp seats over the extended button, then thread `1× M2.5×14` from *below* until the cap stops level with the disc surface.],
    [*Rear power module:* solder wires to the `PPSTrigger V2.2` (`16.8 V / 1.5 A`, trim underside leads `≤ 0.4 mm`), slide parts-side-up into `base-holder`, push holder into the `19 × 38 × 10 mm` rear pocket while drawing slack into the ring, and press `base-key` firmly up from below.],
  ),
  check: [Cap presses `2.5 mm` smoothly (`3–15 N` target) and returns crisply; `1.0 mm` air gap around neck/arm foot; `> 10 MΩ` board-to-steel insulation; USB-C stays *unplugged* whenever the base is empty.],
)

#pagebreak()

= Structural Frame: Flat 7075 Plates & Solid End Blocks

Lymb uses zero folded aluminum brackets—soft bending alloys fail below `0.5` safety factor next to motor outputs. Every structural link is flat `7075-T651` plate bolted to edge-tapped solid blocks with true `90°` countersunk `12.9` fasteners.

#build-step(
  2,
  "Assemble Shoulder Bracket, Arm Plates & Elbow End-Block Box",
  time: "55 min",
  difficulty: 2,
  parts: ("Shoulder bracket", "Arm & elbow plates", "End blocks (8 / 24 mm)", "Bearing pin + bush", "12.9 FHCS"),
  tools: ("2.5–10 mm hex", "IPA"),
  torque: "2.9 / 25 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.4, 2.5, step: 0.9)

    // Left: Exploded flat-plate + solid end-block elbow box (y = -x trick keeps both sides level!)
    // Rear 4 mm elbow plate
    iso-block((-2.3, 2.3, -1.5), (1.35, 0.22, 2.85), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)
    // Solid 8 mm upper end block + 24 mm lower end block between plates
    iso-block((-2.15, 1.4, 0.6), (1.05, 0.65, 0.45), top-fill: c-raised, stroke-col: c-info)
    iso-block((-2.15, 1.4, -1.3), (1.05, 0.65, 1.1), top-fill: c-raised, stroke-col: c-info)
    // Front 6 mm elbow plate offset outward along -y
    iso-block((-2.3, 0.35, -1.5), (1.35, 0.28, 2.85), top-fill: c-raised, right-fill: c-surface, left-fill: c-bg, stroke-col: c-text)

    // ONE FLAME ON PAGE: horizontal clamp arrow closing 6 mm outer plate onto 24 mm lower block
    motion-arrow((-1.6, -1.85), (-2.55, -1.25), flame: true, label: "4× M5×16", label-anchor: "west")

    // Right: Bearing pin + 20x23 bush + shoulder bracket stack
    iso-drum((1.4, -1.4, -1.05), 1.2, 0.8, body-fill: c-surface, top-fill: c-raised, bore: 0.4, bolt-circle: 0.78, bolt-count: 6)
    iso-fastener((1.4, -1.4, 0.55), target-3d: (1.4, -1.4, -0.25), len: 0.52, countersunk: false, hex-tool: true)

    callout-tag((-4.95, 1.65), "1", from: iso(-2.15, 1.4, 0.85), text-label: "8 mm block (2× M4)", side: "left")
    callout-tag((-4.95, -1.15), "2", from: iso(-2.15, 1.4, -0.85), text-label: "24 mm block (4× M5)", side: "left")
    callout-tag((3.6, 1.55), "3", from: iso(1.4, -1.4, 0.8), text-label: "J2 Pin (M16×1 · 25 N·m)", side: "right")

    // Magnifying loupe on true 90° countersink seating (flush, zero step!)
    detail-loupe(iso(-1.6, 0.35, 0.35), (5.55, -0.85), 1.15, title: "90° Cone Seat", () => {
      line((-0.82, -0.45), (-0.82, 0.32), (-0.40, 0.32), (-0.18, 0.04), (-0.18, -0.45), close: true, fill: c-surface, stroke: 0.6pt + c-text)
      line((0.82, -0.45), (0.82, 0.32), (0.40, 0.32), (0.18, 0.04), (0.18, -0.45), close: true, fill: c-surface, stroke: 0.6pt + c-text)
      line((-0.38, 0.32), (0.38, 0.32), (0.16, 0.04), (0.16, -0.58), (-0.16, -0.58), (-0.16, 0.04), close: true, fill: c-raised, stroke: 0.7pt + c-info)
      content((0, 0.62), text(font: mono-m, size: 5.0pt, fill: c-ok)[FLUSH · 90° CONE])
    })
  }),
  actions: (
    [*Verify thread depths & bush first:* press the `20 × 23 mm` `PAP2010` plain bush (`7 mm` cut on Mini) into the shoulder rear cheek. Hand-thread every motor screw down to its head dry; confirm zero bottoming before Loctite.],
    [*Degrease all `7075-T651` clamp faces* with IPA. Mount the shoulder bracket and front/rear arm plates (`12.9` `90°` FHCS) onto the motor ring (`2× M5` per side) with `0.5 mm` radial air gap to the upper-arm motor body.],
    [*Assemble the elbow box:* bolt the `6 mm` outer leg plate and `4 mm` inner back plate to the `8 mm` upper end block (`2× M4×14` per side) and `24 mm` lower end block (`4× M5×16` per side). Note: left and right elbow plates share the same profile but are countersunk from opposite sides—check orientation before assembly!],
    [*Torque sequence:* snug J2's `6× M4` output screws loose first, torque the `J2` bearing pin (`M16×1`, `10 mm` hex, Loctite `243`) to `25 N·m` and paint-mark across pin and plate, then finish torquing the motor output screws in a cross pattern.],
  ),
  check: [Every `90°` countersunk head sits flush or `≤ 0.1 mm` recessed; J1–J4 turn smoothly by hand through full mechanical travel with zero binding or scraping; paint witness marks applied on all shoulder & pin heads.],
)

#pagebreak()

= Internal Rolling Wire Loops (≥ 9 mm Bend Radius)

Line every metal wire edge—shoulder slots, bearing pin bores, elbow `3.0 mm` channel, and cup notches—with polyimide tape *before* pulling a single conductor. Leave plug housings off until the loom is threaded through the links.

#build-step(
  3,
  "Pull & Tie Shoulder, Elbow & Forearm Rolling Wire Hairpins",
  time: "45 min",
  difficulty: 3,
  parts: ("2× pair 20 AWG silicone power (≤ 1.5 OD)", "1× thin twisted CAN pair (≤ 1.8 OD)", "Polyimide tape", "2.5 mm cable ties"),
  tools: ("Flush cutters", "Tweezers", "Feeler gauge (0.3 mm)"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.4, 2.5, step: 0.9)

    // Left: Shoulder dual-hairpin ring diagram (Loop A at 150° & Loop B at 324°, 52° apart)
    circle((-3.3, 0.1), radius: 2.05, fill: c-surface, stroke: 0.75pt + c-text)
    circle((-3.3, 0.1), radius: 1.35, fill: c-bg, stroke: 0.6pt + c-line-hi)
    // Loop A (power + CAN) on upper half — ONE FLAME ON PAGE!
    arc((-3.3, 0.1), start: 35deg, stop: 155deg, radius: 1.78, anchor: "origin", stroke: 1.5pt + c-sel)
    arc((-3.3, 0.1), start: 55deg, stop: 155deg, radius: 1.52, anchor: "origin", stroke: 1.2pt + c-sel)
    arc((-2.25, 1.35), start: -35deg, stop: 145deg, radius: 0.18, anchor: "origin", stroke: 1.5pt + c-sel)
    // Loop B (second power pair) on lower half in info cyan
    arc((-3.3, 0.1), start: 210deg, stop: 330deg, radius: 1.78, anchor: "origin", stroke: 1.3pt + c-info)
    arc((-3.3, 0.1), start: 230deg, stop: 330deg, radius: 1.52, anchor: "origin", stroke: 1.1pt + c-info)
    arc((-2.1, -0.95), start: -145deg, stop: 35deg, radius: 0.18, anchor: "origin", stroke: 1.3pt + c-info)

    content((-3.3, 0.1), text(font: mono-m, size: 5.6pt, fill: c-label)[J1 AXIS \ R 52–59])
    callout-tag((-5.7, 1.75), "A", from: (-4.4, 1.45), text-label: "Loop A (R ≥ 9)", side: "left")
    callout-tag((-5.7, -1.55), "B", from: (-4.4, -1.25), text-label: "Loop B (52°)", side: "left")

    // Right: Elbow 3.0 mm slot flat side-by-side layout section
    rect((0.85, -1.35), (5.55, 1.55), fill: c-surface, stroke: 0.75pt + c-text)
    rect((1.25, -0.25), (5.15, 0.45), fill: c-bg, stroke: 0.65pt + c-info)
    // Flat row of 4 wires (2 power + 2 CAN) lying side-by-side, NOT stacked!
    for i in range(4) {
      let cx = 2.0 + i * 0.8
      let col = if i < 2 { c-text } else { c-info }
      circle((cx, 0.1), radius: 0.23, fill: c-raised, stroke: 0.8pt + col)
    }
    dim-line((5.15, -0.25), (5.15, 0.45), "2.9 mm", offset: (1.25, 0))
    content((3.2, 1.05), text(font: mono-m, size: 5.6pt, fill: c-text)[ELBOW SLOT · FLAT RIBBON ONLY])
    content((3.2, -0.82), text(font: mono, size: 5.4pt, fill: c-label)[20 AWG ≤ 1.5 OD · CAN ≤ 1.8 OD])
  }),
  actions: (
    [*Shoulder first joint (`±120°`):* dress two `160 mm` rolling hairpins in the `21 mm` chest-to-collar ring (`R 52.4–59 mm`): *Loop A* (power pair + CAN outermost at `R ≥ 8 mm`, anchored at `150°` above rear leg) and *Loop B* (second power pair anchored at `324°`, `52°` apart).],
    [*Second shoulder joint (`−12°` to `+145°`):* feed both branches flat, side by side, through the `2.1 mm` passage between the rear leg and arm cover (`0.2–0.3 mm` air per side), then coil a `165 mm` hairpin (`R ≥ 10 mm` power, `8.5 mm` CAN) around the pivot.],
    [*Upper-arm turn & elbow:* lay a `185 mm` hairpin (`R ≥ 14 mm`) below the motor ring, then tap off the two-pair power at the elbow motor and continue *one* `20 AWG` power pair + CAN *flat side-by-side* across the `2.9 mm` elbow slot (`R ≥ 15 mm`, `90–110 mm` free span).],
    [*Forearm turn (`±150°`):* wrap a `145 mm` hairpin (`R ≥ 9.4 mm`) around the forearm motor before exiting to the wrist.],
  ),
  check: [Swing every joint slowly across full mechanical stops by hand: zero wire tension, zero pinch points, and every rolling hairpin maintains `R ≥ 9 mm` inside bend radius (`≥ 6×` the `1.5 mm` OD).],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.3, -0.75), (2.3, 0.75), fill: c-bg, stroke: 0.55pt + c-line-hi)
    line((-1.9, 0.35), (0.6, 0.35), stroke: 1.4pt + c-ok)
    arc((0.6, 0.0), start: -90deg, stop: 90deg, radius: 0.35, anchor: "origin", stroke: 1.4pt + c-ok)
    line((-1.9, -0.35), (0.6, -0.35), stroke: 1.4pt + c-ok)
    content((0.0, -1.08), text(font: mono, size: s-xs, fill: c-label)[R ≥ 9 mm rolling loop · flat side-by-side])
  }),
  [Maintain `≥ 9 mm` inside bend radius (`6× OD`) and lay conductors flat side-by-side in the `2.9 mm` elbow slot.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.3, -0.75), (2.3, 0.75), fill: c-bg, stroke: 0.55pt + c-line-hi)
    line((-1.9, 0.14), (0.9, 0.14), (0.9, -0.14), (-1.9, -0.14), stroke: 1.4pt + c-fault)
    circle((0.9, 0.0), radius: 0.22, fill: none, stroke: (paint: c-fault, thickness: 0.8pt, dash: "dashed"))
    content((0.0, -1.08), text(font: mono, size: s-xs, fill: c-fault)[Sharp < 5 mm kink or stacked round bundle])
  }),
  [Never fold wires into a `< 5 mm` pinch or tie them into a round bundle—a round bundle jams the `3 mm` elbow slot and fatigues copper.],
)

#pagebreak()

= Calm 2-DoF Wrist, Wrist Chuk & Smooth Inner-Lid Shells

The forearm angles (`a1`–`a4`) and wrist covers are symmetric between left and right arms (rotated `180°`). Install the forearm and middle outer shells *before* bolting `a3`, `a4`, and `CHUK-ARM`, because those shells capture the link joints cleanly.

#build-step(
  4,
  "Build Calm 2-DoF Wrist (a2–a4), Rear Cheek & Install Wrist Chuk",
  time: "35 min",
  difficulty: 3,
  parts: ("Angles a1–a4", "Wrist motors", "CHUK-ARM ×1", "M3/M4 bolts"),
  tools: ("2–3 mm hex", "Torque driver"),
  torque: "≤ 1.5 / 1.2 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.2, 2.3, step: 0.9)

    // Left-to-right side-elevation cutaway of calm 2-DoF wrist -> rear cheek -> Chuk (centered cleanly!)
    rect((-5.2, -0.7), (-3.1, 0.9), fill: c-surface, stroke: 0.75pt + c-text)
    circle((-2.75, 0.1), radius: 0.88, fill: c-raised, stroke: 0.75pt + c-text)
    // Diagonal plug exiting at 120° through a2 notch
    rect((-3.5, 0.82), (-2.9, 1.32), fill: c-bg, stroke: 0.65pt + c-info)

    // a3 + middle piece + palm motor knuckle (open rear ring)
    rect((-1.85, -0.52), (0.35, 0.72), fill: c-surface, stroke: 0.75pt + c-text)
    circle((0.78, 0.1), radius: 0.88, fill: c-raised, stroke: 0.75pt + c-text)

    // Rear cheek & wire pass (2.7 mm channel behind a3, 66 mm free swing for ±70°)
    line((0.35, -1.1), (2.15, -1.1), (2.35, -0.52), (2.35, 0.9), (1.7, 0.9), (1.7, -0.8), (0.35, -0.8), close: true, fill: c-surface, stroke: 0.7pt + c-text)
    // ONE FLAME ON PAGE: flat wrist bundle sweeping behind a3 under rear cheek to Chuk
    bezier((-2.75, -0.52), (0.55, -0.94), (-1.2, -0.95), (-0.35, -0.95), stroke: 1.45pt + c-sel)
    bezier((0.55, -0.94), (3.25, -0.18), (1.6, -0.94), (2.25, -0.68), stroke: 1.45pt + c-sel, mark: (end: ">", fill: c-sel, size: 0.18))

    // a4 + Wrist Chuk bolted at right end
    rect((2.4, -0.7), (3.25, 0.9), fill: c-raised, stroke: 0.75pt + c-text)
    rect((3.7, -0.9), (4.35, 1.08), fill: c-raised, stroke: 0.85pt + c-text)
    line((3.25, 0.52), (3.7, 0.52), stroke: (paint: c-info, thickness: 0.6pt, dash: (2pt, 1.8pt)))
    line((3.25, -0.32), (3.7, -0.32), stroke: (paint: c-info, thickness: 0.6pt, dash: (2pt, 1.8pt)))
    circle((4.02, -0.9), radius: 0.13, fill: c-bg, stroke: 0.65pt + c-ok)

    callout-tag((-3.9, 1.85), "1", from: (-3.2, 1.3), text-label: "Plug 120° (a2 notch)", side: "left")
    callout-tag((0.8, -1.8), "2", from: (1.05, -0.94), text-label: "2.7 mm cheek (R ≥ 11)", side: "right")
    callout-tag((4.75, 1.55), "3", from: (4.02, 1.08), text-label: "CHUK-ARM (4.6 btn)", side: "right")
  }),
  actions: (
    [*Clock the small wrist motors* into `a2` and `a3` so the first wrist plug exits at `120°` (through `a2`'s edge notch) and the palm plug exits at `125°` toward the body. Limit back-face `M3` screws (`3.5 mm` deep) to *at most `1.5 N·m`*.],
    [*Slip the forearm outer shell* onto `a2` *before* bolting `a3`, and slip the middle outer shell onto `a3` *before* bolting `a4`.],
    [*Dress the calm-wrist wire run:* exit the first knuckle through the `3.1 mm` rounded slot, twist flat `≤ 55°` around the middle-piece wall (`R ≥ 9.5 mm`), tie on `a3`'s rear face (`20.6 mm` above palm axis, `19.6 mm` inboard, pointing `58°` outward), and leave `66 mm` free across the `2.7 mm` rear-cheek pass (`R ≥ 11 mm`).],
    [*Snap the wrist end piece* onto `a4` from below, solder the 4 arm wires (`90°` GND, `150°` 48 V, `210°` CANH/CANL) to `CHUK-ARM`, and torque `CHUK-ARM` onto `a4` (`6× M3×8` at `1.2 N·m` for `RS00`, or `6× M4` onto the `3× Ø4` pins for `EL05`). Confirm the `4.6 mm` button bore faces the body.],
  ),
  check: [Wrist sweeps `±30°` side-to-side and `±70°` palm pitch cleanly (`≥ 0.88 mm` cover clearance); a `4.0 mm` test pin enters the `4.6 mm` wrist hole `4.5 mm` deep and fully retracts the `Chuk` latch pin.],
)

#build-step(
  5,
  "Close Smooth Inner-Lid Shells (All 9× M3 Screws Body-Side)",
  time: "25 min",
  difficulty: 1,
  parts: ("Forearm & middle lids", "Top & upper arm shells/lids", "Elbow shell/lid/strip", "Shoulder front & rear halves", "3× M3×16 · 3× M3×12 · 3× M3×10"),
  tools: ("2.0 mm hex", "400-grit sandpaper (wrist steps)"),
  torque: "Snug (0.3 N·m plastic)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -1.5, 1.7, step: 0.9)

    // Clean sequential 4-stage shell closure strip (no flame needed — step 4 owns page flame!)
    let xs = (-5.2, -1.75, 1.75, 5.2)
    let titles = ("1 · MIDDLE + FORE", "2 · ELBOW + UPPER", "3 · TOP SHELL", "4 · SHOULDER")
    let screws = ("3× M3×12 + snap", "3× M3×16", "Spring 9.5 · 2× M3×10", "Last · 1× M3×10")
    for i in range(4) {
      let x = xs.at(i)
      rect((x - 1.45, -0.85), (x + 1.45, 0.95), fill: c-surface, stroke: 0.65pt + c-text)
      // Shell U-profile + inner lid closing from body side
      rect((x - 0.95, -0.25), (x + 0.45, 0.48), fill: c-raised, stroke: 0.7pt + c-text)
      rect((x + 0.72, -0.25), (x + 1.02, 0.48), fill: c-bg, stroke: 0.7pt + c-info)
      line((x + 0.7, 0.12), (x + 0.48, 0.12), stroke: 0.8pt + c-info, mark: (end: ">", fill: c-info, size: 0.12))
      content((x, 1.25), text(font: mono-m, size: 5.5pt, fill: c-text)[#titles.at(i)])
      content((x, -1.18), text(font: mono, size: 5.3pt, fill: c-label)[#screws.at(i)])
    }
  }),
  actions: (
    [*Wrist & forearm lids:* snap the middle lid's rear edge home and fasten `1× M3×12`; close the forearm lid with `2× M3×12`. Lightly sand the `0.9 mm` innermost wrist knuckle step if visible.],
    [*Upper arm & elbow:* close the elbow shell, top strip, and body-side lid (`2× M3×16`); close the lower upper-arm shell and lid (`1× M3×16`).],
    [*Top shell:* guide from outside and slightly above—the lower skirts flex outward `≤ 9.5 mm` to clear the motor ring—and fasten `2× M3×10`.],
    [*Shoulder halves last:* close front and rear halves around the collar and secure the single `M3×10` inside the collar from the armpit with the arm raised.],
  ),
  check: [Zero screw heads visible from front, outside, or rear; shoulder clears covers by `≥ 0.5 mm` across `−12°..+145°`; forearm and wrist never rub when both joints turn together.],
)

#pagebreak()

= USB-CAN & Nerv Commissioning

Perform the entire mechanical dry-check and resistance sweep *before* applying `48 V`. Never energize an uncommissioned arm with anyone inside its reach envelope (`590–780 mm`).

#build-step(
  6,
  "Wire Nerv / USB-CAN Bus, Assign Joint IDs & Verify Safe Motion",
  time: "30 min",
  difficulty: 2,
  parts: ("Nerv Limb Controller (or 48 V 600 W + bleed + E-stop + USB-CAN)", "120 Ω bus terminator", "Knub locked on Chuk"),
  tools: ("Multimeter", "Laptop with USB-C / CAN tools"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.0, 2.1, step: 0.9)

    // Clean electrical commissioning schematic block diagram
    // Left: 48 V Supply + Hard E-stop
    rect((-6.7, -0.85), (-4.4, 0.95), fill: c-surface, stroke: 0.75pt + c-text)
    content((-5.55, 0.35), text(font: mono-sb, size: 6pt, fill: c-text)[48 V DC])
    content((-5.55, -0.25), text(font: mono, size: 5.3pt, fill: c-label)[600 W · E-STOP])

    // Center: Nerv Board (Soft-start, Bleed Resistor, Watchdog, Bus A/B)
    rect((-3.15, -1.15), (0.65, 1.25), fill: c-raised, stroke: 0.85pt + c-text)
    content((-1.25, 0.78), text(font: mono-sb, size: 6.5pt, fill: c-text)[NERV])
    content((-1.25, 0.08), text(font: mono, size: 5.1pt, fill: c-label)[SOFT-START · BLEED \ HW WATCHDOG · USB-C])
    content((-1.25, -0.74), text(font: mono-m, size: 5.1pt, fill: c-info)[BUS A (J1–J4) · BUS B (J6+)])

    // Right: Lymb Joint Chain + 120 Ω End Termination
    rect((1.95, 0.25), (6.65, 1.25), fill: c-surface, stroke: 0.7pt + c-text)
    content((4.3, 0.75), text(font: mono-m, size: 5.4pt, fill: c-text)[BUS A · J1 → J2 → J3 → J4 (1M)])
    rect((1.95, -1.15), (6.65, -0.15), fill: c-surface, stroke: 0.7pt + c-text)
    content((4.3, -0.65), text(font: mono-m, size: 5.4pt, fill: c-text)[BUS B · J6 → J7 → CHUK · 120 Ω])

    // ONE FLAME ON PAGE: 48 V + Hard E-Stop power path into Nerv
    motion-arrow((-4.4, 0.05), (-3.15, 0.05), flame: true, label: "48 V")
    line((0.65, 0.75), (1.95, 0.75), stroke: 1.0pt + c-info, mark: (end: ">", fill: c-info, size: 0.14))
    line((0.65, -0.65), (1.95, -0.65), stroke: 1.0pt + c-info, mark: (end: ">", fill: c-info, size: 0.14))

    content((0.0, -1.72), text(font: mono-m, size: 5.6pt, fill: c-ok)[PRE-POWER GATE: 48 V TO GND > 10 kΩ · CANH–CANL = 60 Ω (DUAL 120 Ω)])
  }),
  actions: (
    [*Pre-power resistance check (unplugged):* measure `48 V` to `GND` (`OPEN / charging cap > 10 kΩ`), every rail to aluminum chassis (`> 10 MΩ`), and `CANH` to `CANL` (`~60 Ω` with both `120 Ω` terminators fitted, or `120 Ω` single-ended before connecting adapter).],
    [*Connect controller:* plug the arm's `XT30(2+2)` bus into `Nerv` (Bus A for shoulder/elbow, Bus B for wrist & `Chuk`), verify the hardware E-stop cuts `48 V` cleanly, and lock `Knub` onto the wrist `Chuk` so no bare contacts are exposed.],
    [*Bring up CAN at `1 Mbit/s` Classic CAN:* power on via `Nerv` soft-start (or `3 A` current-limited bench supply first), verify every actuator replies on its assigned CAN ID (`J1`..`J7`), and confirm `0` fault flags.],
    [*Zero & low-torque jog:* jog each joint individually at `< 10%` torque limit through its skin-safe range (e.g., Pro/Max: `J2 −175°..0°`, `J4 ±100°`, `J6 ±70°`; Mini: `J2 −180°..15°`, `J4 ±105°`, `J6 ±75°`). Verify braking energy dissipates cleanly without bus over-voltage.],
  ),
  check: [All joints report steady bus voltage, nominal temperatures, and smooth zero-cogging motion. Before swapping `Knub` for `Gryp`, switch the arm port OFF, wait for CAN silence + `10 s`, and verify `< 12 V` at the wrist.],
)

#safety-callout("warn", "Tool Swap & Unattended Power Discipline", [
  Because rev-1 arms do not switch `48 V` on the `EN` pogo pin, *never* install or remove a tool with the arm port energized. Always command Port OFF (or unplug the `48 V` supply / `USB-C` on the Desk Base), wait until every motor drops off CAN plus `10 s` for bus capacitors to bleed below `12 V`, inspect all three `17-7PH` leaf springs, and twist the replacement tool `+45°` until the latch clicks before re-applying power.
])
