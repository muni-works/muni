// Knub — Passive Compliant Ball End Effector Assembly Manual
// Grounded in shared/hand/README.md (§1b), mini/head/neck/chuk/LATHE.md & web/shop/data/products/knub.yaml

#import "lib/ikea.typ": *

#let knub-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-8, 8, -4.5, 4.5, step: 1.0)

  // Bottom: Wrist Chuk v3 Arm Half (Ø60 x 10 mm)
  iso-drum((0, 0, -2.55), 2.15, 0.72, body-fill: c-surface, top-fill: c-raised, bore: 0.65, bolt-circle: 1.25, bolt-count: 6)

  // Middle: Ø48 x 5 mm Chuk v3 Tool Plate (3 lugs + Ø16 spigot + 4x M3 countersunk)
  iso-drum((0, 0, -0.35), 1.85, 0.36, body-fill: c-surface, top-fill: c-raised, bore: 0.52, bolt-circle: 1.22, bolt-count: 4)
  for ang in (10deg, 140deg, 260deg) {
    let lx = 1.65 * calc.cos(ang)
    let ly = 1.65 * calc.sin(ang)
    iso-block((lx - 0.28, ly - 0.28, -0.35), (0.56, 0.56, 0.22), top-fill: c-raised, stroke-col: c-text)
  }

  // Top: Compliant Ø64 TPU Sphere / Dome hovering above tool plate (clean geometric wireframe globe!)
  let sc = iso(0, 0, 2.25)
  circle(sc, radius: 1.85, fill: c-surface, stroke: 0.9pt + c-text)
  // Latitude & longitude ribs to read immediately as a smooth sphere
  circle(sc, radius: (1.85, 0.62), fill: none, stroke: 0.5pt + c-line-hi)
  circle((sc.at(0), sc.at(1) + 0.75), radius: (1.68, 0.48), fill: none, stroke: 0.45pt + c-line-hi)
  circle((sc.at(0), sc.at(1) - 0.75), radius: (1.68, 0.48), fill: none, stroke: 0.45pt + c-line-hi)
  circle(sc, radius: (0.68, 1.85), fill: none, stroke: 0.45pt + c-line-hi)

  // Exploded center axis
  explode-line((0, 0, 0.45), (0, 0, -1.8), col: c-info)

  // ONE FLAME ON COVER: +45° bayonet twist-lock arc between tool plate and Chuk arm half
  arc((0, -0.95), start: 205deg, stop: 330deg, radius: (2.55, 0.92), anchor: "origin", stroke: (paint: c-sel, thickness: 1.4pt), mark: (end: ">", fill: c-sel, size: 0.2))
  content((2.65, -0.95), anchor: "west", text(font: mono-m, size: 6pt, fill: c-sel, tracking: 0.08em)[+45° LOCK · ZERO WIRES])
})

#show: assembly-manual.with(
  sku: "MUNI-KNUB",
  title: "Knub",
  subtitle: "Passive Compliant Ball End Effector for Lymb Mini, Lymb Pro & Lymb Max",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "IN DESIGN · V3 CHUK TOOL PLATE REVISION PENDING"),
  readouts: (
    ("Ball Diameter", "Ø64 / Ø72 / Ø84 mm"),
    ("Mass (Mini/Pro/Max)", "32 / 39 / 49 g"),
    ("Mount Interface", "Ø48 × 5 mm Chuk v3"),
    ("Electrical", "Zero Wires · Passive"),
    ("Build Time", "10 min"),
  ),
  cover-art: knub-cover-art,
  safety-gate: (
    [*Passive tool — zero contacts, zero wires.* Inspect the `Ø48 × 5 mm` tool plate face before every lock to confirm zero metal shavings, loose screws, or conductive films across the `r 17.6–22.4 mm` pogo sweep band.],
    [*Power off the arm port before locking or removing Knub.* On rev-1 arms the `EN` pin is not wired to an eFuse, so `48 V` remains live on the wrist pogo pins whenever the arm port is energized. Switch Port OFF, wait for CAN silence + `10 s`, and verify `< 12 V`.],
    [*Recess all `M3` countersunk heads ≥ 0.3 mm below the wipe face.* A proud screw head will snag and bend the Mill-Max `0908-1` pogo pins during the `+45°` lock twist.],
  ),
)

= Overview & Sizing

Knub is the default passive end effector shipped with every Lymb arm when no powered gripper is fitted. A smooth compliant `TPU` dome / hollow `PA12` sphere bolts directly onto the universal `Ø48 × 5 mm` `Chuk` v3 tool plate—giving Lymb a safe, snag-free tactile tip for pushing, bracing, homing, and contact calibration while keeping `Chuk` as the single wrist interface across the entire fleet.

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      caps(fill: c-text)[Knub Sizing Matrix (Chuk v3 Universal Tool Plate)],
      caps[All Sizes Fit Every Lymb],
    )
    #v(0.55em)
    #table(
      columns: (1fr, auto, auto, auto, 1.2fr),
      [*Paired Arm*], [*Ball Diameter*], [*Modelled Mass*], [*Payload Left*], [*Form & Interface Note*],
      [Lymb Mini], [Ø64 mm], [32 g], [0.47 – 0.57 kg], [Flush with Ø60–64 wrist ring; compliant TPU dome],
      [Lymb Pro], [Ø72 mm], [39 g], [0.96 kg], [Proportionally scaled to Pro forearm; same Ø48 plate],
      [Lymb Max], [Ø84 mm], [49 g], [2.95 kg], [Full-size ball end; same Ø48 × 5 mm Chuk v3 plate],
    )
  ],
)

#tools-strip((
  ("Hex Key", "2.0 mm metric", "4× M3×8 ISO 10642 90° flat-head countersunk screws"),
  ("Torque Driver", "0.5 – 1.5 N·m", "0.9 N·m into PA12/insert boss · 1.2 N·m into 7075 plate"),
  ("Digital Calipers", "0.01 mm resolution", "Verify M3 screw heads sit ≥ 0.3 mm recessed below face"),
  ("Threadlocker", "Loctite 243 (Blue)", "One micro-drop on M3 threads — wipe wipe-band clean"),
  ("IPA & Lint-Free Wipe", "99% Isopropyl", "Degrease wipe band so zero metal dust reaches pogo pins"),
  ("Multimeter (Optional)", "Ω / Continuity", "Confirm insulating face across r 17.6–22.4 mm band"),
))

#hardware-gauge-1to1((
  ("M3×8 FHCS (90°)", 3.0, 8.0, "fhcs", 4),
  ("M3×10 FHCS (Alt)", 3.0, 10.0, "fhcs", 4),
  ("M3 Insert Ø4.6×5", 4.6, 5.0, "insert", 4),
))

#parts-manifest((
  ("KNUB-DOME", "Compliant Ø64 TPU Sphere / Dome (or Ø72 / Ø84 Shell)", "TPU 95A / PA12 MJF (2 mm wall)", 1, "Check smooth seam, zero loose print powder inside"),
  ("CHUK-PLT", "Passive Chuk v3 Tool Plate (Ø48 × 5 mm, Ø16 Spigot)", "7075-T6 or PA12 (No PCB)", 1, "Three lugs (1× 60° keyed, 2× 40°), Ø5.1 latch hole"),
  ("SCR-M3X8", "90° Countersunk Flat-Head Screw (ISO 10642)", "M3×8 A2-70 Stainless", 4, "Must recess ≥ 0.3 mm below pogo wipe surface"),
))

#pagebreak()

= Assembly, Passive Inspection & Wrist Lock

#build-step(
  1,
  "Inspect Ø48 × 5 Chuk Plate & Perform Zero-Wire Passive Check",
  time: "3 min",
  difficulty: 1,
  parts: ("CHUK-PLT (Ø48 × 5 mm)", "IPA wipe"),
  tools: ("Digital calipers", "Lint-free wipe"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.2, 2.3, step: 0.9)

    // Left: Plan view of Ø48 x 5 mm Chuk v3 tool plate (contact-side face)
    circle((-2.8, 0.05), radius: 1.85, fill: c-surface, stroke: 0.8pt + c-text)
    // Shaded non-conductive wipe band r 17.6..22.4 (NO PCB!)
    circle((-2.8, 0.05), radius: 1.52, fill: none, stroke: (paint: c-info, thickness: 0.55pt, dash: "dashed"))
    circle((-2.8, 0.05), radius: 1.18, fill: none, stroke: (paint: c-info, thickness: 0.55pt, dash: "dashed"))
    // Central Ø16 x 1.5 spigot
    circle((-2.8, 0.05), radius: 0.62, fill: c-raised, stroke: 0.75pt + c-text)
    // 3 bayonet lugs (60° keyed lug at top-right, two 40° lugs)
    arc((-2.8, 0.05), start: -20deg, stop: 40deg, radius: 2.08, anchor: "origin", stroke: 2.6pt + c-sel)
    arc((-2.8, 0.05), start: 100deg, stop: 140deg, radius: 2.08, anchor: "origin", stroke: 2.2pt + c-text)
    arc((-2.8, 0.05), start: 220deg, stop: 260deg, radius: 2.08, anchor: "origin", stroke: 2.2pt + c-text)
    // Latch hole Ø5.1 at 20°
    let lh = (-2.8 + 1.38 * calc.cos(20deg), 0.05 + 1.38 * calc.sin(20deg))
    circle(lh, radius: 0.16, fill: c-bg, stroke: 0.75pt + c-ok)
    // 4x M3 countersunk bolt holes at r 17.5 (40 / -30 / ±140°)
    for ang in (40deg, -30deg, 140deg, -140deg) {
      let bx = -2.8 + 1.12 * calc.cos(ang)
      let by = 0.05 + 1.12 * calc.sin(ang)
      circle((bx, by), radius: 0.11, fill: c-bg, stroke: 0.55pt + c-text)
    }

    callout-tag((-6.05, 1.55), "1", from: (-3.3, 0.45), text-label: "Ø16×1.5 Spigot", side: "left")
    callout-tag((-6.05, -1.35), "2", from: (-3.9, -0.95), text-label: "Wipe band (NO PCB)", side: "left")
    // Right: Magnifying detail loupe on the 60° keyed lug + Ø5.1 latch hole
    detail-loupe(lh, (3.45, 0.15), 1.55, title: "Passive Face Check", () => {
      rect((-0.95, -0.4), (0.95, 0.4), fill: c-surface, stroke: 0.7pt + c-text)
      circle((-0.42, 0.0), radius: 0.2, fill: c-bg, stroke: 0.7pt + c-ok)
      line((0.1, -0.3), (0.75, 0.3), stroke: 0.6pt + c-info)
      content((0.0, 0.76), text(font: mono-m, size: 5.2pt, fill: c-ok)[Ø5.1 · ZERO COPPER])
      content((0.0, -0.76), text(font: mono, size: 5.0pt, fill: c-label)[60° LUG = 1 WAY])
    })
  }),
  actions: (
    [*Verify mechanical datums:* inspect the `Ø16 × 1.5 mm` central spigot, the three outward bayonet lugs (`r 28.1 mm`—one wide `60°` keying lug and two `40°` lugs), and the `Ø5.1 × 2.5 mm` latch hole for burrs or print blobs.],
    [*Confirm zero-wire passive isolation:* verify no gold pad PCB, copper tape, or metal chips are present anywhere on the `r 17.6–22.4 mm` pogo sweep ring. Wipe the entire back face clean with IPA.],
    [*Verify bayonet keep-out:* confirm the dome neck stays strictly inside `r 29.0 mm` for the first `2.0 mm` below the tool plate so it clears the `Chuk` claw skirt cleanly.],
  ),
  check: [Wipe band is clean, smooth, and electrically non-conductive (`> 10 MΩ` across the face); `60°` keying lug is intact and sharp-edge-free.],
)

#pagebreak()

#build-step(
  2,
  "Seat & Torque Compliant Ø64 TPU Sphere/Dome onto Tool Plate",
  time: "4 min",
  difficulty: 1,
  parts: ("KNUB-DOME (Ø64 TPU)", "CHUK-PLT (Ø48×5)", "4× M3×8 FHCS"),
  tools: ("2.0 mm hex", "Calipers"),
  torque: "0.9 / 1.2 N·m",
  loctite: "243",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.2, 2.2, step: 0.9)

    // Left: Orthographic cutaway of Ø64 TPU sphere/dome bolted onto Ø48 x 5 tool plate
    circle((-2.2, 0.55), radius: 1.52, fill: c-surface, stroke: 0.85pt + c-text)
    rect((-3.45, -0.92), (-0.95, -0.28), fill: c-surface, stroke: 0.8pt + c-text)
    rect((-3.85, -1.52), (-0.55, -0.92), fill: c-raised, stroke: 0.85pt + c-text)
    // 2 visible M3x8 countersunk screws entering from below tool plate into dome bosses
    line((-3.2, -1.52), (-2.95, -1.52), (-3.03, -1.32), (-3.03, -0.62), (-3.12, -0.62), (-3.12, -1.32), close: true, fill: c-bg, stroke: 0.65pt + c-info)
    line((-1.45, -1.52), (-1.2, -1.52), (-1.28, -1.32), (-1.28, -0.62), (-1.37, -0.62), (-1.37, -1.32), close: true, fill: c-bg, stroke: 0.65pt + c-info)

    // ONE FLAME ON PAGE: bolt seating arrow with clean non-overlapping label to its left
    motion-arrow((-3.08, -2.05), (-3.08, -1.6), flame: true)
    content((-3.32, -1.88), anchor: "east", text(font: mono-m, size: 5.5pt, fill: c-sel)[4× M3×8])

    // Right: Cross-pattern torque diagram (1 -> 2 -> 3 -> 4 at r 17.5)
    circle((3.45, 0.1), radius: 1.45, fill: c-surface, stroke: 0.75pt + c-text)
    let pts = (
      (3.45 + 0.95 * calc.cos(40deg), 0.1 + 0.95 * calc.sin(40deg)),
      (3.45 + 0.95 * calc.cos(-140deg), 0.1 + 0.95 * calc.sin(-140deg)),
      (3.45 + 0.95 * calc.cos(-30deg), 0.1 + 0.95 * calc.sin(-30deg)),
      (3.45 + 0.95 * calc.cos(140deg), 0.1 + 0.95 * calc.sin(140deg)),
    )
    line(pts.at(0), pts.at(1), stroke: (paint: c-info, thickness: 0.65pt, dash: "dashed"))
    line(pts.at(2), pts.at(3), stroke: (paint: c-info, thickness: 0.65pt, dash: "dashed"))
    for (idx, p) in pts.enumerate() {
      circle(p, radius: 0.22, fill: c-text, stroke: none)
      content(p, text(font: mono-sb, size: 5.8pt, fill: c-bg)[#(idx + 1)])
    }
    content((3.45, -1.8), text(font: mono-m, size: 5.5pt, fill: c-ok)[CROSS TORQUE · HEAD ≥ 0.3 MM RECESSED])
  }),
  actions: (
    [*Align the compliant `Ø64` `TPU` dome / shell* onto the underside of `CHUK-PLT` so the four `M3` threaded bosses align with the `r 17.5 mm` (`40°/−30°/±140°`) countersunk holes.],
    [*Apply one micro-drop of Loctite `243`* to each `M3×8` `90°` flat-head screw and start all four by hand to prevent cross-threading.],
    [*Torque in the `1 → 2 → 3 → 4` cross pattern* to `0.9 N·m` (`PA12`/heat-set insert bosses) or `1.2 N·m` (`7075` threads).],
    [*Run a straightedge or fingernail across the tool plate face:* confirm all four screw heads sit *at least `0.3 mm` recessed* below the flat contact face so wrist pogo tips glide effortlessly over them.],
  ),
  check: [Zero wobble between dome and tool plate; all four `M3` flat heads recessed `≥ 0.3 mm`; zero Loctite residue on the mating face.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.55), (2.2, 0.55), fill: c-bg, stroke: 0.55pt + c-line-hi)
    rect((-1.6, -0.45), (1.6, 0.15), fill: c-surface, stroke: 0.65pt + c-ok)
    line((-0.35, 0.05), (0.35, 0.05), (0.14, -0.18), (0.14, -0.45), (-0.14, -0.45), (-0.14, -0.18), close: true, fill: c-raised, stroke: 0.65pt + c-ok)
    line((-1.6, 0.15), (1.6, 0.15), stroke: 0.9pt + c-ok)
    content((0, -0.88), text(font: mono, size: s-xs, fill: c-label)[Head ≥ 0.3 mm recessed · pogo clears])
  }),
  [Seat all four `M3` countersunk heads `≥ 0.3 mm` below the wipe plane and keep the face completely dry and clean.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    rect((-2.2, -0.55), (2.2, 0.55), fill: c-bg, stroke: 0.55pt + c-line-hi)
    rect((-1.6, -0.45), (1.6, 0.15), fill: c-surface, stroke: 0.65pt + c-fault)
    line((-0.35, 0.35), (0.35, 0.35), (0.14, 0.12), (0.14, -0.45), (-0.14, -0.45), (-0.14, 0.12), close: true, fill: c-raised, stroke: 0.7pt + c-fault)
    content((0, -0.88), text(font: mono, size: s-xs, fill: c-fault)[Proud head snags/bends pogo pins])
  }),
  [Never twist Knub onto Lymb if any screw head sits proud or if metallic debris is present on the wipe band.],
)

#pagebreak()

#build-step(
  3,
  "+45° Bayonet Twist Lock & Release onto Lymb Wrist",
  time: "3 min",
  difficulty: 1,
  parts: ("Assembled Knub", "Lymb wrist CHUK-ARM (power OFF)"),
  tools: ("Multimeter (< 12 V)", "Hands"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.4, 7.4, -2.55, 2.35, step: 0.9)

    // Left: Align 60° keyed lug & press flat against 3 leaf springs
    iso-drum((-2.0, 2.0, -1.0), 1.4, 0.52, body-fill: c-surface, top-fill: c-raised, bore: 0.4)
    iso-drum((-2.0, 2.0, 0.4), 1.2, 0.3, body-fill: c-surface, top-fill: c-raised, bore: 0.34)
    let ball-l = iso(-2.0, 2.0, 1.38)
    circle(ball-l, radius: 0.82, fill: c-surface, stroke: 0.8pt + c-text)
    explode-line((-2.0, 2.0, 0.4), (-2.0, 2.0, -0.48), col: c-info)
    content((-3.46, -2.35), text(font: mono-m, size: 5.5pt, fill: c-label)[A · ALIGN 60° LUG · PRESS FLAT])

    // Right: Locked Knub + +45° click arrow (ONE FLAME ON PAGE!)
    iso-drum((1.6, -1.6, -1.0), 1.4, 0.52, body-fill: c-surface, top-fill: c-raised, bore: 0.4)
    iso-drum((1.6, -1.6, -0.38), 1.2, 0.3, body-fill: c-surface, top-fill: c-raised, bore: 0.34)
    let ball-r = iso(1.6, -1.6, 0.62)
    circle(ball-r, radius: 0.82, fill: c-surface, stroke: 0.8pt + c-text)
    turn-arrow((2.77, 0.32), (1.65, 0.5), 205deg, 335deg, col: c-sel)
    content((2.77, 1.82), text(font: mono-m, size: 5.6pt, fill: c-sel)[+45° CLICK])
    // Release button indicator
    callout-tag((4.95, -0.75), "R", from: iso(2.35, -2.1, -0.74), text-label: "Press 1.44 + −45°", side: "right")
    content((2.77, -2.35), text(font: mono-m, size: 5.5pt, fill: c-ok)[B · LOCKED · ZERO PLAY])
  }),
  actions: (
    [*Verify power is OFF:* command the arm port OFF on `Nerv`, wait for CAN silence + `10 s`, and confirm `< 12 V` at the wrist `Chuk`. Inspect all three `17-7PH` claw leaf springs.],
    [*Seat & lock (`+45°`):* align Knub's wide `60°` keying lug with the matching wrist window, press the ball gently flat onto the `Chuk` face against the leaf springs, and twist `+45°` (`~1.2 N·m`) until `LATCH-PIN` snaps audibly home.],
    [*Release (`−45°`):* power OFF first, depress the flush side release button `1.44 mm` inward (or press with a `4.0 mm` pin through the `4.6 mm` wrist cover hole), twist `−45°` back to the stop, and lift straight off.],
    [*Confirm firmware recognition:* restore power to Lymb; verify Bus B detects no tool actuator and automatically loads passive `knub` mass/CoM parameters (`32 / 39 / 49 g`).],
  ),
  check: [Zero axial rock or twist play when locked; Knub cannot back out without depressing the side release button; arm reports `0` Bus B tool faults on power-up.],
)
