// Nogn — Compute Module & Carrier Board Assembly Manual (Mini, Pro, Max)
// Grounded in electronics/nogn/{README,SPEC,STATUS,MODULE_FIT,BENCH}.md,
// hat-skunkworks/README.md, and web/shop/data/products/nogn-{mini,pro,max}.yaml

#import "lib/ikea.typ": *

#let nogn-cover-art = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  blueprint-grid(-7.5, 7.5, -4.2, 4.2, step: 1.0)

  // Bottom: 85 x 56 mm 8-layer Nogn carrier PCB on 4x insulated M3 standoffs
  for (sx, sy) in ((-2.4, -1.6), (2.4, -1.6), (-2.4, 1.6), (2.4, 1.6)) {
    iso-drum((sx, sy, -2.1), 0.18, 0.7, body-fill: c-raised, top-fill: c-surface, stroke-col: c-label, stroke-w: 0.55pt)
  }
  iso-block((-2.8, -1.9, -1.4), (5.6, 3.8, 0.25), top-fill: c-surface, right-fill: c-raised, left-fill: c-bg, stroke-col: c-text, stroke-w: 0.85pt)

  // TE 2309411-1 8.0 mm 260-pin SO-DIMM edge socket along back edge
  iso-block((-2.3, 1.05, -1.15), (4.6, 0.55, 0.42), top-fill: c-raised, stroke-col: c-info, stroke-w: 0.75pt)
  // USB-C & CSI-2 FFC connectors on edges
  iso-block((-2.75, -0.6, -1.15), (0.65, 0.85, 0.28), top-fill: c-bg, stroke-col: c-label)
  iso-block((1.6, -1.8, -1.15), (1.0, 0.45, 0.22), top-fill: c-bg, stroke-col: c-info)

  // Middle: Compute SOM (69.6 x 45 mm) tilting down into the 260-pin socket
  iso-block((-2.2, -1.25, 0.15), (4.4, 2.75, 0.22), top-fill: c-surface, right-fill: c-raised, left-fill: c-bg, stroke-col: c-text, stroke-w: 0.85pt)
  // Thermal interface pad hovering above SOM SoC die
  iso-block((-0.9, -0.55, 0.85), (1.8, 1.4, 0.14), top-fill: c-raised, stroke-col: c-info, stroke-w: 0.65pt)

  // Top: Finned aluminum heatsink hovering above thermal pad
  iso-block((-2.2, -1.25, 1.55), (4.4, 2.75, 0.55), top-fill: c-surface, right-fill: c-raised, left-fill: c-bg, stroke-col: c-text, stroke-w: 0.85pt)
  // Heatsink cooling fins across top face
  for fx in (-1.7, -1.1, -0.5, 0.1, 0.7, 1.3, 1.9) {
    line(iso(fx, -1.25, 2.1), iso(fx, 1.5, 2.1), stroke: 0.55pt + c-label)
  }

  // Explode alignment lines at corners
  for (cx, cy) in ((-2.0, -1.0), (2.0, -1.0), (2.0, 1.25)) {
    explode-line((cx, cy, -1.1), (cx, cy, 1.55), col: c-line-hi)
  }

  // ONE FLAME ON COVER: 30-degree SOM insertion & latch-down arc!
  let a-pt = iso(2.4, -0.2, 0.5)
  arc((a-pt.at(0) + 0.35, a-pt.at(1) - 0.15), start: 10deg, stop: 82deg, radius: 1.35, anchor: "origin", stroke: (paint: c-sel, thickness: 1.3pt), mark: (start: "<", fill: c-sel, size: 0.18))
  content((4.15, 0.7), anchor: "west", text(font: mono-m, size: 5.8pt, fill: c-sel, tracking: 0.08em)[SEAT AT 30° · LATCH DOWN])

  // Subtle architectural labels
  content((-4.0, 1.75), anchor: "east", text(font: mono, size: 5.5pt, fill: c-label)[FINNED HEATSINK · CROSS TORQUE])
  content((-4.0, -0.35), anchor: "east", text(font: mono, size: 5.5pt, fill: c-label)[260-PIN SO-DIMM · TE 2309411-1])
  content((3.9, -1.85), anchor: "west", text(font: mono, size: 5.5pt, fill: c-label)[85 × 56 mm 8L CARRIER · M.2 NVMe])
})

#show: assembly-manual.with(
  sku: "MUNI-NOGN",
  title: "Nogn",
  subtitle: "Robot Compute Module & Carrier Board — Mini, Pro & Max Assembly, Camera FFC & Bench Bring-Up",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("warn", "FAB HOLD · POWER COPPER & TVS POLARITY FIXES REQUIRED BEFORE ORDER"),
  readouts: (
    ("Carrier", "85 × 56 mm · 8-Layer"),
    ("Socket", "SO-DIMM 260 (8.0 mm)"),
    ("Storage", "M.2 2242 NVMe + AX210"),
    ("Cameras", "2 × 22-Pin CSI-2 FFC"),
    ("Build Time", "35 min"),
  ),
  cover-art: nogn-cover-art,
  safety-gate: (
    [*Fab-hold & pre-power diode rule:* Before powering ANY Nogn carrier, run the unpowered diode-mode polarity check across `J800` (48 V), `J14` (pack), and USB-C `VBUS`. Early pre-hold boards had `D17`/`D808`/`D12` TVS diodes oriented backwards — a forward `0.3–0.8 V` reading means *do not power*.],
    [*Keyed DC lead only:* Nogn omits a series reverse-polarity MOSFET to save board area and heat. Never power the board with loose alligator clips or unkeyed banana leads.],
    [*Isolated mounting rings:* Screw pads `H1`–`H4` MUST read `> 10 MΩ` to `GND`. The robot chassis ties to `GND` at one single point on Nerv — never through Nogn standoffs.],
  ),
)

= Overview & Variant Matrix

Nogn is the Linux compute carrier that runs standalone on a desk (via USB-C PD or 48 V DC) or installs inside Skul / pairs over USB 2.0 FS (`J3`) with Nerv so the robot operates untethered. Retail Nogn units ship with the compute module pre-fitted, tested, and imaged; this manual covers field service, module reseating, thermal paste/pad replacement, NVMe/Wi-Fi expansion, CSI-2 camera cabling, and bench bring-up.

#wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #caps(fill: c-text)[Nogn Compute Tier Matrix — Mini, Pro & Max]
    #v(0.55em)
    #table(
      columns: (0.85fr, 1.35fr, 1.05fr, 1.05fr, 1.3fr),
      [*Tier*], [*Compute Module*], [*Socket / Power*], [*Display & I/O*], [*Thermal & Deployment Notes*],
      [Nogn Mini], [Turing RK1 (RK3588, 8 GB RAM, 6 TOPS NPU)], [SO-DIMM 260 · 5 V rail · 5–15 W], [*No HDMI output* (DP1 only); USB/Eth], [Low-profile fin stack; pin check pending before open sale],
      [Nogn Pro], [NVIDIA Jetson Orin NX 16 GB (157 TOPS; shop entry: Orin Nano 8 GB)], [SO-DIMM 260 · 5 V / 12 V · 15–25 W], [Side-entry HDMI + 2 × 2-lane CSI-2], [Active 4-pin PWM fan (`≤ 26 mm` stack in Skul); 20 W policy mode],
      [Nogn Max], [NVIDIA Jetson Orin AGX (32 / 64 GB, 200–275 TOPS; SO-DIMM Max: Orin NX 16 GB)], [699-pin AGX carrier (40–60 W) / SO-DIMM], [HDMI + 4–6 CSI-2 + M.2 PCIe x4], [High-TDP torso fin stack + 40 mm fan; dedicated 48 V wide buck],
    )
  ],
)

#tools-strip((
  ("Precision Hex & Phillips", "1.5 · 2.0 mm · PH0", "M2.5 SOM/heatsink screws, M2 M.2 screws, M3 standoffs"),
  ("ESD Mat & Wrist Strap", "1 MΩ Grounded", "Mandatory before touching 260-pin SO-DIMM gold fingers"),
  ("Torque Driver", "0.25 – 0.60 N·m", "Even cross-pattern clamp torque on heatsink bosses"),
  ("Multimeter", "Diode + MΩ", "Pre-power TVS polarity check & camera FFC pin-1 check"),
  ("Bench Supply", "48 V · Keyed Lead", "Current-limited 0.3 A (bare) / 1.5 A (with SOM)"),
  ("Thermal Pad", "1.0–1.5 mm · IPA", "≥ 6 W/m·K pad on SOM die; clean old residue cleanly"),
))

#pagebreak()

#heading(level: 2, numbering: none)[Hardware Identification & Bill of Materials]

#hardware-gauge-1to1((
  ("M3×7 Standoff (Keel)", 3.0, 7.0, "standoff", 4),
  ("M3×6 SHCS (Carrier)", 3.0, 6.0, "shcs", 4),
  ("M2.5×6 SHCS (SOM)", 2.5, 6.0, "shcs", 2),
  ("M2.5×10 (Heatsink)", 2.5, 10.0, "shcs", 4),
  ("M2×3 PH (M.2 SSD)", 2.0, 3.0, "shcs", 2),
  ("M2.5×8 Standoff", 2.5, 8.0, "standoff", 2),
))

#parts-manifest((
  ("NOGN-CARRIER", "Nogn 85 × 56 mm 8-Layer Carrier PCB (ENIG)", "TE 2309411-1 8.0 mm Socket", 1, "Confirm H1–H4 rings > 10 MΩ to GND; check TVS bands"),
  ("NOGN-SOM", "Fitted Compute Module (RK1 / Orin NX / AGX)", "260-Pin SO-DIMM or 699-Pin", 1, "Verify label matches carrier rail before seating"),
  ("NOGN-HSINK", "Machined Aluminum Heatsink + 4-Pin PWM Fan", "≤ 26 mm Stack (Skul)", 1, "Check 6061 base flatness & thermal pad coverage"),
  ("SSD-M2-2242", "NVMe M.2 2242 SSD (M-Key, PCIe Gen3 x4)", "TE 1-2199230-6 (4.2 mm)", 1, "Pre-imaged with Muni OS + runtime; back side J31"),
  ("WIFI-AX210", "Intel AX210 M.2 2230 (E-Key) + 2× U.FL Coax", "TE 2199230-4 (Back J701)", 1, "Route coax clear of 48 V inductor L1 & sharp edges"),
  ("FFC-CSI-22", "22-Pin 0.5 mm CSI-2 Camera FFC (0.3 mm Thick)", "Same-Side Gold Contacts", 2, "20-cycle socket rating; verify Pin 1 = 3.3 V first"),
))

#pagebreak()

= Carrier Standoffs, 30° SOM Seating & Heatsink Torque

#build-step(
  1,
  "Mount Carrier on Standoffs, Seat SOM at 30° & Torque Heatsink",
  time: "15 min",
  difficulty: 2,
  parts: ("NOGN-CARRIER ×1", "M3×7 Standoffs ×4", "NOGN-SOM ×1", "NOGN-HSINK ×1"),
  tools: ("2.0 mm hex", "ESD strap"),
  torque: "0.35 / 0.6 N·m",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.4, 2.6, step: 0.9)

    // Left: Orthographic side view of 30-deg SOM insertion into TE 2309411-1 8.0 mm socket (ONE FLAME)
    // Carrier PCB on 7 mm M3 standoffs
    rect((-6.6, -1.6), (-0.8, -1.35), fill: c-surface, stroke: 0.85pt + c-text)
    rect((-6.4, -2.05), (-6.1, -1.6), fill: c-raised, stroke: 0.6pt + c-label)
    rect((-1.3, -2.05), (-1.0, -1.6), fill: c-raised, stroke: 0.6pt + c-label)
    // 8.0 mm TE 2309411-1 SO-DIMM socket on left end
    rect((-6.3, -1.35), (-5.2, -0.55), fill: c-raised, stroke: 0.8pt + c-info)
    content((-5.75, -0.95), text(font: mono, size: 4.5pt, fill: c-info)[U1 8.0])
    // M2.5 Latch standoff on right end
    rect((-1.7, -1.35), (-1.3, -0.68), fill: c-raised, stroke: 0.65pt + c-text)

    // SOM tilted at 30 degrees entering U1
    line((-5.3, -0.68), (-1.65, 1.42), (-1.53, 1.62), (-5.18, -0.48), close: true, fill: c-surface, stroke: 0.9pt + c-text)
    content((-3.6, 0.82), text(font: mono-m, size: 5pt, fill: c-text)[SOM @ 30°])
    // Final seated ghost position (dashed)
    rect((-5.3, -0.68), (-1.3, -0.48), fill: none, stroke: (paint: c-ok, thickness: 0.6pt, dash: "dashed"))

    // ONE FLAME: Curved press-down arc from 30 deg to horizontal latch
    arc((-5.2, -0.65), start: 3deg, stop: 28deg, radius: 4.05, anchor: "origin", stroke: (paint: c-sel, thickness: 1.35pt), mark: (start: "<", fill: c-sel, size: 0.18))
    content((-0.55, 0.45), anchor: "west", text(font: mono-m, size: 5.2pt, fill: c-sel)[PRESS TO])
    content((-0.55, 0.05), anchor: "west", text(font: mono-m, size: 5.2pt, fill: c-sel)[CLICK])

    content((-3.7, -2.25), text(font: mono-m, size: s-xs, fill: c-label)[A · 30° SO-DIMM SEATING (5.37 mm UNDER-GAP)])

    // Right: Top view of heatsink 1 -> 2 -> 3 -> 4 cross-pattern torque sequence
    rect((2.3, -1.55), (6.5, 1.45), fill: c-surface, stroke: 0.85pt + c-text)
    // Die thermal pad outline in center
    rect((3.4, -0.75), (5.4, 0.65), fill: c-bg, stroke: (paint: c-info, thickness: 0.65pt, dash: "dashed"))
    content((4.4, -0.05), text(font: mono, size: 5pt, fill: c-info)[THERMAL PAD])
    // Cross diagonal arrows
    line((2.8, 0.95), (6.0, -1.05), stroke: 0.5pt + c-line-hi)
    line((6.0, 0.95), (2.8, -1.05), stroke: 0.5pt + c-line-hi)
    // Callout sequence 1, 2, 3, 4 in X pattern
    callout-tag((2.8, 0.95), "1")
    callout-tag((6.0, -1.05), "2")
    callout-tag((6.0, 0.95), "3")
    callout-tag((2.8, -1.05), "4")
    content((4.4, 1.85), text(font: mono-m, size: 5.2pt, fill: c-ok)[CROSS TORQUE: 0.35 N·m (2 PASSES)])
    content((4.4, -2.25), text(font: mono-m, size: s-xs, fill: c-text)[B · HEATSINK CLAMP SEQUENCE])
  }),
  actions: (
    [*Verify standoff isolation & mount carrier:* Check with a multimeter that all four `H1`–`H4` screw rings read `> 10 MΩ` to board `GND`. Fasten Nogn onto the four `7 mm` M3 keel standoffs with `M3 × 6` SHCS (`0.6 N·m`), verifying `H4` (`x = 81.5, y = 47.5`) clears the SOM standoff cleanly.],
    [*Inspect SOM label & seat at `30°`:* Confirm the module matches the carrier power rail (all current boards feed regulated `5 V` via `U5`/`U24`; *AGX Max* uses the 699-pin vertical mezzanine header instead of SO-DIMM). Slide the 260-pin gold edge fully into `U1` (`TE 2309411-1`, `8.0 mm` height) at a `30°` angle until the key notch bottoms out.],
    [*Latch flat & secure:* Press the free edge of the SOM gently downward until both spring latches click home over the board notches, and install the two `M2.5 × 6` hold-down screws (`0.35 N·m`). Confirm `≥ 1.8 mm` underside clearance above flat inductor `L1` (`3.37 mm` max).],
    [*Apply thermal pad & cross-torque heatsink:* Peel both liners from the `≥ 6 W/m·K` silicone thermal pad and center it squarely on the SoC heatspreader. Lower the heatsink straight onto the four bosses (connect the 4-pin PWM fan plug on the top edge), snug all four `M2.5 × 10` screws in `1 → 2 → 3 → 4` X-order, then torque in two passes to `0.35 N·m`.],
  ),
  check: [Zero visible PCB bow across the SOM; gold contact fingers are completely hidden inside `U1`; fan spins freely by hand without clipping the shroud; total module + heatsink stack stays `≤ 26 mm` inside Skul.],
)

#pagebreak()

= Back-Side M.2 Expansion & CSI-2 Camera FFC Orientation

Flip the carrier onto an ESD mat to install the back-side `M.2 2242` NVMe SSD (`J31`), `M.2 2230` Wi-Fi (`J701`), and the dual `22-pin` CSI-2 camera ribbons (`J812` left / `J813` right).

#build-step(
  2,
  "Seat M.2 NVMe SSD, Wi-Fi Card & Verify CSI-2 FFC Contact Side",
  time: "10 min",
  difficulty: 2,
  parts: ("SSD-M2-2242 ×1", "WIFI-AX210 ×1", "M2×3 PH ×2", "FFC-CSI-22 ×2"),
  tools: ("PH0 driver", "Tweezers", "Multimeter"),
  torque: "0.25 N·m (M2)",
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.3, 2.4, step: 0.9)

    // Back-side PCB plan showing J31 (M.2 2242 NVMe), J701 (M.2 2230 AX210), J812 & J813 CSI-2 FFC sockets
    rect((-6.4, -1.8), (1.8, 1.9), fill: c-surface, stroke: 0.85pt + c-text)
    content((-2.3, 2.15), text(font: mono-m, size: 5.2pt, fill: c-label)[NOGN BACK FACE (B.Cu) · MAX PART HEIGHT ≤ 6.0 mm])

    // J31 M.2 2242 NVMe SSD
    rect((-5.8, 0.25), (-1.4, 1.55), fill: c-raised, stroke: 0.75pt + c-text)
    rect((-5.8, 0.25), (-5.25, 1.55), fill: c-bg, stroke: 0.7pt + c-info)
    content((-3.3, 1.05), text(font: mono-m, size: 5.2pt, fill: c-text)[J31 · M.2 2242 NVMe])
    content((-3.3, 0.6), text(font: mono, size: 4.6pt, fill: c-label)[M-KEY · PCIe Gen3 ×4])
    circle((-1.6, 0.9), radius: 0.14, fill: c-bg, stroke: 0.6pt + c-text)

    // J701 M.2 2230 AX210 Wi-Fi
    rect((-5.8, -1.45), (-2.3, -0.2), fill: c-raised, stroke: 0.75pt + c-text)
    rect((-5.8, -1.45), (-5.25, -0.2), fill: c-bg, stroke: 0.7pt + c-info)
    content((-3.8, -0.65), text(font: mono-m, size: 5.2pt, fill: c-text)[J701 · AX210])
    content((-3.8, -1.08), text(font: mono, size: 4.6pt, fill: c-label)[E-KEY · 2× U.FL])

    // J812 & J813 Hirose FH12-22S-0.5SH(55) CSI-2 sockets along right edge
    rect((-0.5, 0.25), (1.3, 1.5), fill: c-bg, stroke: 0.85pt + c-sel)
    content((0.4, 1.05), text(font: mono-m, size: 5pt, fill: c-sel)[J812 · CAM L])
    content((0.4, 0.6), text(font: mono, size: 4.5pt, fill: c-label)[CSI1 · 2-Lane])
    rect((-0.5, -1.45), (1.3, -0.2), fill: c-bg, stroke: 0.85pt + c-info)
    content((0.4, -0.65), text(font: mono-m, size: 5pt, fill: c-info)[J813 · CAM R])
    content((0.4, -1.08), text(font: mono, size: 4.5pt, fill: c-label)[CSI2 · 2-Lane])

    // Detail loupe zooming on J812 Hirose bottom-contact ZIF bale & Pin 1 = 3.3V / Pin 22 = GND!
    detail-loupe((1.15, 0.45), (4.65, 0.05), 1.65, title: "FH12-22S Bottom Contact", () => {
      // PCB surface line
      line((-1.2, -0.78), (1.2, -0.78), stroke: 0.8pt + c-text)
      // Socket body
      rect((-1.0, -0.78), (0.3, -0.05), fill: c-raised, stroke: 0.7pt + c-info)
      // Bottom gold contacts highlighted
      rect((-0.9, -0.75), (0.2, -0.58), fill: c-ok, stroke: none)
      // FFC ribbon sliding in with contacts DOWN (facing PCB!)
      rect((-0.7, -0.55), (1.15, -0.3), fill: c-surface, stroke: 0.75pt + c-text)
      content((0.0, 0.82), text(font: mono-m, size: 4.6pt, fill: c-ok)[CONTACTS FACE PCB])
      content((0.0, 0.4), text(font: mono, size: 4.4pt, fill: c-text)[Pin 1: 3.3 V · Pin 22: GND])
      content((0.0, -1.1), text(font: mono, size: 4.2pt, fill: c-label)[0.3 mm FFC · 20 cycles])
    })
  }),
  actions: (
    [*Install `M.2 2242` NVMe (`J31`) & `AX210` Wi-Fi (`J701`):* Insert each card at `~20°` into its keyed `4.2 mm` TE socket, press flat onto the `M2` standoff, and torque `M2 × 3` to `0.25 N·m`. Snap both `U.FL` antenna coax pigtails straight down onto `AX210` until they click (never lever sideways).],
    [*Orient the 22-pin CSI-2 camera FFCs (`J812`/`J813`):* `Hirose FH12-22S-0.5SH(55)` is a *bottom-contact* ZIF socket (`Pin 1 = 3.3 V`, `Pin 22 = GND`, matching NVIDIA dev-kit pinout). Use only a `22-pin`, `0.5 mm`-pitch, `0.3 mm`-thick FFC with *same-side gold contacts* at both ends.],
    [*Seat & lock the ZIF bale gently:* Lift the dark actuator tab to `90°`, slide the FFC straight in with the *gold contacts facing DOWN toward the PCB* (blue stiffener facing UP), and fold the tab closed cleanly. The socket is rated for `20` mating cycles — avoid repeated unplugging.],
    [*Meter the free FFC end before plugging any camera (`BENCH.md` row 120):* Power `CAM_3V3` and verify `3.3 V` appears *only* on the camera board's supply pin and `0 V` on `GND`, with hardwired privacy LED `D810` illuminated. Plug in the optional `J814`/`J815` hardware sync trigger (`Pin 1 = 1.8 V`, `Pin 2 = GND`, `Pin 3 = 3.3 V` — use Pin 1 *or* Pin 3, never both).],
  ),
  check: [NVMe and AX210 sit completely parallel to `B.Cu` (`≤ 6.0 mm` total height); FFC stiffener sits square and parallel to socket lip; `D810` privacy LED illuminates only when `CAM_3V3` (`U814`) is enabled.],
)

#do-dont(
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    line((-2.2, -0.45), (2.2, -0.45), stroke: 0.75pt + c-text)
    rect((-1.6, -0.45), (-0.1, 0.25), fill: c-raised, stroke: 0.75pt + c-ok)
    rect((-1.4, -0.42), (-0.2, -0.26), fill: c-ok, stroke: none)
    rect((-1.1, -0.24), (1.9, 0.02), fill: c-surface, stroke: 0.75pt + c-ok)
    rect((0.6, 0.02), (1.9, 0.14), fill: c-info, stroke: none)
    content((0.0, -0.82), text(font: mono, size: s-xs, fill: c-label)[Gold contacts DOWN (PCB) · Stiffener UP])
  }),
  [Use same-side FFC inserted with *gold contacts facing DOWN* into `J812`/`J813` and verify `3.3 V` on Pin 1 before attaching the camera.],
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    line((-2.2, -0.45), (2.2, -0.45), stroke: 0.75pt + c-text)
    rect((-1.6, -0.45), (-0.1, 0.25), fill: c-raised, stroke: 0.75pt + c-fault)
    rect((-1.1, -0.24), (1.9, 0.02), fill: c-surface, stroke: 0.75pt + c-fault)
    rect((-1.1, 0.02), (0.3, 0.16), fill: c-fault, stroke: none)
    content((0.0, -0.82), text(font: mono, size: s-xs, fill: c-fault)[Flipped / opposite-side FFC shorts 3.3 V→GND])
  }),
  [Never insert opposite-side FFC or flip contacts UP — reverses Pin 1 (`3.3 V`) onto Pin 22 (`GND`) and trips `U814` eFuse.],
)

#pagebreak()

= Nerv USB 2.0 FS Link & 48 V / DC Bench Boot

#build-step(
  3,
  "Connect USB 2.0 FS to Nerv (J3) & Run Staged 48 V Bench Boot",
  time: "10 min",
  difficulty: 2,
  parts: ("Assembled Nogn", "USB-C Data Cable → Nerv J3", "Keyed 48 V Bench Lead"),
  tools: ("Multimeter (Diode)", "Current-Limited 48 V PSU", "Thermal Camera"),
  art: cetz.canvas(length: 1cm, {
    import cetz.draw: *
    blueprint-grid(-7.2, 7.2, -2.1, 2.1, step: 0.9)

    // Left: Keyed 48 V Bench PSU (0.3 A -> 1.5 A) -> Nogn -> USB 2.0 FS (12 Mbps) -> Nerv J3
    rect((-6.9, -0.95), (-4.2, 0.95), fill: c-raised, stroke: 0.8pt + c-info)
    content((-5.55, 0.48), text(font: mono-sb, size: 5.5pt, fill: c-info)[48.0 V BENCH PSU])
    content((-5.55, 0.02), text(font: mono, size: 4.8pt, fill: c-text)[Step 1: 0.3 A (Bare)])
    content((-5.55, -0.45), text(font: mono, size: 4.8pt, fill: c-text)[Step 2: 1.5 A (SOM)])

    line((-4.2, 0.0), (-2.1, 0.0), stroke: 1.0pt + c-info, mark: (end: ">", fill: c-info, size: 0.16))
    content((-3.15, 0.38), text(font: mono-m, size: 5pt, fill: c-info)[KEYED LEAD])
    content((-3.15, -0.38), text(font: mono, size: 4.5pt, fill: c-label)[Diode check 1st])

    // Center: Nogn carrier + SOM booting runtime
    rect((-2.1, -1.25), (1.9, 1.25), fill: c-surface, stroke: 0.9pt + c-text)
    content((-0.1, 0.78), text(font: mono-sb, size: 6pt, fill: c-text)[NOGN + SOM])
    content((-0.1, 0.28), text(font: mono, size: 4.8pt, fill: c-ok)[V12 OK · D70 DARK · < 41 W])
    content((-0.1, -0.22), text(font: mono, size: 4.8pt, fill: c-label)[VMOD = 5.0 V (U5/U24)])
    content((-0.1, -0.75), text(font: mono, size: 4.8pt, fill: c-text)[Boots MUON · Host Control])

    // Right: USB 2.0 FS cable to Nerv J3
    line((1.9, 0.0), (4.1, 0.0), stroke: 1.0pt + c-ok, mark: (end: ">", fill: c-ok, size: 0.16))
    content((3.0, 0.38), text(font: mono-m, size: 5pt, fill: c-ok)[USB 2.0 FS])
    content((3.0, -0.38), text(font: mono, size: 4.5pt, fill: c-label)[12 Mbit/s · 64 B])

    rect((4.1, -0.95), (6.9, 0.95), fill: c-raised, stroke: 0.8pt + c-text)
    content((5.5, 0.45), text(font: mono-sb, size: 5.5pt, fill: c-text)[NERV · J3 USB-C])
    content((5.5, -0.05), text(font: mono, size: 4.8pt, fill: c-label)[HeadToNerv /])
    content((5.5, -0.45), text(font: mono, size: 4.8pt, fill: c-label)[NervToHead 200 Hz])

    content((0, -1.7), text(font: mono, size: 4.8pt, fill: c-label)[NOTE: NO ARMING BIT EXISTS ON USB — PHYSICAL E-STOP + START BOX ALWAYS GATES MOTORS])
  }),
  actions: (
    [*Mandatory unpowered diode-mode pre-check:* With nothing connected, touch red probe to `J800` (48 V), `J14` (pack `+`), and USB-C `VBUS`, black probe to `GND`. Confirm `OPEN` (never `0.3–0.8 V`, which signals a reversed TVS diode). Swapping leads reads one normal clamp diode drop.],
    [*Stage 1 — Bare carrier power (`48.0 V`, `0.3 A` limit):* With no SOM fitted and `VBAT` pads insulated, apply `48.0 V` strictly through the *keyed* lead. Confirm `V12` comes up on the first try, fault LED `D70` stays dark, supply never hits current limit, and `Q1`/`Q2`/`Q44` stay cool under IR camera.],
    [*Stage 2 — SOM boot (`48.0 V`, `1.5 A` limit):* Power off, seat the imaged SOM + heatsink + fan, and power on at `48.0 V` limited to `1.5 A` (`< 41 W` draw, `~0.9 A`). Wait `≤ 40 s` for Linux boot and confirm the `muon` control daemon comes online cleanly (reach Nogn Mini headless over SSH/USB, as RK1 carries no HDMI output).],
    [*Link USB 2.0 FS to Nerv (`J3`):* Plug the shielded USB-C data lead between Nogn's USB host port and Nerv `J3`. Confirm `nerv-proto` 64-byte bulk frames (`HeadToNerv` / `NervToHead`) exchange at `200 Hz` with zero CRC32-C errors and `0` watchdog drops.],
  ),
  check: [Board draws `< 41 W` under boot, hottest power FET stays `< 85 °C`, `VBAT` open pads stay `< 0.5 V`, `muon` telemetry displays live Nerv `VBUS48`, IMU, and `STOP_CLR` status cleanly over `J3`.],
)

#safety-callout("warn", "Failed-Start Lockout & Clean Shutdown", [If the bench supply hits current limit or yellow/red fault LED `D70` blinks during bring-up, cut power immediately and diagnose — do *not* repeatedly power-cycle, as the supervisor counts failed starts and latches off after consecutive trips. Always issue a clean OS shutdown (`< 20 s`) before cutting 48 V on pack-less bench rigs to protect NVMe metadata.])
