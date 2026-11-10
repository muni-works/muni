// Explanatory figures for the IPSE paper: mechanisms the text describes in words.
// Same house style and helpers as figs.typ. Every number drawn here is stated in the text.

#import "@preview/cetz:0.4.2"
#import "figs.typ": *

#let thin(p, dash: none) = (paint: p, thickness: 0.55pt, dash: dash)
#let dot(pos, paint: c-text, r: 0.07) = cetz.draw.circle(pos, radius: r, fill: paint, stroke: none)
// a dimension line with end ticks and a centered label above it
#let dim(a, b, body, paint: c-label, dy: 0.2) = {
  import cetz.draw: *
  line(a, b, stroke: thin(paint))
  line((a.at(0), a.at(1) - 0.08), (a.at(0), a.at(1) + 0.08), stroke: thin(paint))
  line((b.at(0), b.at(1) - 0.08), (b.at(0), b.at(1) + 0.08), stroke: thin(paint))
  ftxt(((a.at(0) + b.at(0)) / 2, a.at(1) + dy), body, fill: paint)
}

// ---- provenance and staleness ------------------------------------------------------------
#let fig-provenance() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  panel((0, 4.75), [PROVENANCE])
  let rows = (([CAMERA FRAME], 3.0), ([OCCUPANCY GRID], 4.2), ([PLANNED PATH], 5.1), ([VELOCITY COMMAND], 5.9), ([EFFERENCE COPY], 6.5))
  let ys = (3.9, 3.15, 2.4, 1.65, 0.9)
  // the one stamp the whole chain shares
  line((3.0, 0.35), (3.0, 4.3), stroke: thin(c-sel, dash: "dashed"))
  lbl((3.0, 4.5), [BODY TIME ON EVERY STAMP], fill: c-sel, anchor: "west")
  for (j, (name, x)) in rows.enumerate() {
    let y = ys.at(j)
    lbl((0, y), name, anchor: "west", fill: c-text)
    line((2.6, y), (7.5, y), stroke: thin(c-line))
    if j > 0 {
      let (_, px) = rows.at(j - 1)
      farrow((x, y + 0.1), (px + 0.06, ys.at(j - 1) - 0.1))
    }
  }
  for (j, (name, x)) in rows.enumerate() { dot((x, ys.at(j)), paint: if j == 0 { c-sel } else { c-text }) }
  ftxt((4.55, 3.6), [parent], anchor: "west")
  ftxt((6.75, 0.9), [written by the door], anchor: "west")
  // the clock, with the publication times marked on it
  farrow((2.6, 0.35), (7.6, 0.35))
  for (_, x) in rows { line((x, 0.27), (x, 0.43), stroke: thin(c-label)) }
  lbl((2.6, 0.05), [BODY CLOCK], anchor: "west")
  ftxt((7.6, 0.05), [the delay at each stage], anchor: "east")

  // staleness: lifetimes on one scale, 70 ms = 3 cm
  let x0 = 8.6
  let k = 3.0 / 70
  panel((x0, 4.75), [STALENESS])
  let now = x0 + 50 * k
  let life = (([CAMERA FRAME], 70, 3.55), ([BODY STATE], 40, 2.5), ([HEAD POSE], 25, 1.45))
  for (name, ms, y) in life {
    let fresh = ms > 50
    let p = if fresh { c-ok } else { c-line-hi }
    lbl((x0, y + 0.42), name, anchor: "west", fill: c-text)
    lbl((12.2, y + 0.42), if fresh { [FRESH] } else { [STALE] }, anchor: "east", fill: if fresh { c-ok } else { c-fault })
    line((x0, y), (12.2, y), stroke: thin(c-line))
    rect((x0, y - 0.14), (x0 + ms * k, y + 0.14), fill: p.transparentize(if fresh { 80% } else { 40% }), stroke: thin(p))
    ftxt((x0 + ms * k - 0.08, y), [#ms ms], anchor: "east", fill: c-text)
  }
  line((now, 0.75), (now, 4.3), stroke: thin(c-text))
  lbl((now, 4.47), [NOW], fill: c-text)
  farrow((x0, 0.35), (12.2, 0.35))
  lbl((x0, 0.05), [TIME SINCE THE STAMP], anchor: "west")
  line((x0, 0.27), (x0, 0.43), stroke: thin(c-label))
})

// ---- the motor door on one axis ---------------------------------------------------------------
#let fig-door() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let (x0, y0) = (1.15, 2.0)
  let v(m) = y0 + m * 5.8            // metres per second to cm
  let xe = 12.0
  // axes
  line((x0, v(0.56)), (x0, y0), stroke: thin(c-label))
  line((x0, y0), (9.0, y0), stroke: thin(c-label))
  line((9.0, y0 - 0.12), (9.1, y0 + 0.12), stroke: thin(c-label))
  line((9.2, y0 - 0.12), (9.3, y0 + 0.12), stroke: thin(c-label))
  farrow((9.3, y0), (xe + 0.2, y0))
  lbl((0.3, v(0.28)), [FORWARD VELOCITY, m/s], angle: 90deg)
  for (m, t) in ((0, [0]), (0.4, [0.4])) {
    line((x0 - 0.08, v(m)), (x0, v(m)), stroke: thin(c-label))
    ftxt((x0 - 0.14, v(m)), t, anchor: "east")
  }
  // the clamp
  line((x0, v(0.4)), (xe, v(0.4)), stroke: thin(c-fault, dash: "dashed"))
  lbl((xe, v(0.4) + 0.2), [CLAMP], fill: c-fault, anchor: "east")
  // what chunk B asks for
  line((4.0, v(0.25)), (4.9, v(0.5)), (7.0, v(0.5)), stroke: thin(c-label, dash: "dotted"))
  ftxt((5.75, v(0.5) + 0.2), [requested], anchor: "center")
  // the velocity the door commands
  line((x0, v(0)), (1.5, v(0)), (2.3, v(0.25)), (4.0, v(0.25)), (4.54, v(0.4)), (7.0, v(0.4)), (7.9, v(0)), (9.0, v(0)),
    stroke: (paint: c-sel, thickness: 1.3pt, join: "round"))
  line((9.3, v(0)), (10.9, v(0)), stroke: (paint: c-sel, thickness: 1.3pt))
  lbl((3.15, v(0.25) + 0.2), [COMMANDED], fill: c-sel)
  // deadman
  line((7.0, y0 - 0.1), (7.0, v(0.56)), stroke: thin(c-label, dash: "dashed"))
  ftxt((7.1, v(0.56) - 0.1), [last valid chunk ends], anchor: "west")
  dim((7.0, v(0.2)), (7.9, v(0.2)), [], paint: c-text)
  ftxt((8.0, v(0.2)), [zero within 300 ms], anchor: "west", fill: c-text)
  dim((7.9, y0 + 0.45), (10.9, y0 + 0.45), [2 s more], paint: c-text)
  line((10.9, y0 - 0.1), (10.9, v(0.3)), stroke: thin(c-info))
  dot((10.9, v(0)), paint: c-info, r: 0.09)
  lbl((10.9, v(0.3) + 0.18), [STAND], fill: c-info)
  // the chunks that were requested
  let slab(pts, paint) = line(..pts, close: true, fill: paint.transparentize(85%), stroke: thin(paint))
  slab(((1.5, 1.05), (2.3, 1.5), (4.0, 1.5), (4.9, 1.05)), c-label)
  lbl((3.15, 1.26), [CHUNK A], fill: c-text)
  ftxt((5.05, 1.26), [asks 0.25 m/s], anchor: "west")
  slab(((4.0, 0.4), (4.9, 0.85), (7.0, 0.85), (7.0, 0.4)), c-label)
  lbl((5.85, 0.61), [CHUNK B], fill: c-text)
  ftxt((7.15, 0.61), [asks 0.5 m/s], anchor: "west")
  ftxt((4.45, 0.12), [cross-fade], anchor: "center")
  lbl((x0 - 0.14, 0.95), [CHUNKS], anchor: "east")
  lbl((xe + 0.2, y0 - 0.3), [BODY TIME, NOT TO SCALE], anchor: "east")
})

// ---- the clocks of the body and of the designed model ------------------------------------------
#let fig-timescales() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let ya = 2.55
  let X(lg) = 0.4 + (lg + 3) * 1.42
  let lg(s) = calc.log(s)
  farrow((0.1, ya), (12.2, ya))
  for (e, t) in ((-3, [1 ms]), (-2, [10 ms]), (-1, [100 ms]), (0, [1 s]), (1, [10 s]), (2, [100 s]), (lg(3600), [1 h]), (lg(86400), [1 day])) {
    line((X(e), ya - 0.08), (X(e), ya + 0.08), stroke: thin(c-label))
    ftxt((X(e), ya - 0.27), t)
  }
  lbl((12.2, ya + 0.25), [PERIOD, LOG SCALE], anchor: "east")
  // what runs today: each level commands the one below it
  let lv = (
    (lg(1 / 500), 0.75, [JOINT SERVOS], [500 Hz]),
    (lg(1 / 50), 1.5, [WALK POLICY · MOTOR DOOR], [50 Hz]),
    (lg(1 / 4), 2.25, [VISION GRID], [4 Hz]),
    (lg(1), 3.0, [GOALS], [1 Hz]),
  )
  for (j, (e, h, name, rate)) in lv.enumerate() {
    let x = X(e)
    line((x, ya), (x, ya + h), stroke: thin(c-text))
    dot((x, ya + h))
    lbl((x + 0.14, ya + h + 0.02), name, anchor: "west", fill: c-text)
    ftxt((x + 0.14, ya + h - 0.27), rate, anchor: "west")
    if j > 0 {
      let (pe, ph, ..) = lv.at(j - 1)
      farrow((x - 0.08, ya + h), (X(pe), ya + h), (X(pe), ya + ph + 0.22))
    }
  }
  ftxt((X(lg(1 / 500)) - 0.1, ya + 1.5 + 0.18), [commands], anchor: "west")
  // body condition: a span, not a rate
  let (a, b) = (X(lg(60)), X(lg(900)))
  line((a, ya + 0.75), (b, ya + 0.75), stroke: (paint: c-text, thickness: 1.3pt))
  line((a, ya), (a, ya + 0.75), stroke: thin(c-text))
  line((b, ya), (b, ya + 0.75), stroke: thin(c-text))
  lbl((a, ya + 1.27), [BODY CONDITION], anchor: "west", fill: c-text)
  ftxt((a, ya + 0.98), [drifts over minutes], anchor: "west")
  lbl((0.1, ya + 3.3), [RUNS ON THE ROBOT], anchor: "west")
  // the designed model and sleep
  let dv = (
    (lg(1 / 30), 1.0, [FAST LATENT], [30 Hz · step 4], "west"),
    (lg(1), 1.75, [SLOW LATENT], [1 Hz · step 4], "west"),
    (lg(86400), 1.0, [SLEEP], [each night · step 7], "east"),
  )
  for (e, d, name, rate, an) in dv {
    let x = X(e)
    let s = if an == "west" { 0.14 } else { -0.14 }
    line((x, ya - 0.5), (x, ya - d - 0.5), stroke: thin(c-sel, dash: "dashed"))
    dot((x, ya - d - 0.5), paint: c-sel)
    lbl((x + s, ya - d - 0.33), name, anchor: an, fill: c-sel)
    ftxt((x + s, ya - d - 0.62), rate, anchor: an)
  }
  // the slow latent conditions the fast one
  farrow((X(0) - 0.08, ya - 2.25), (X(lg(1 / 30)), ya - 2.25), (X(lg(1 / 30)), ya - 1.75), paint: c-sel)
  ftxt((X(lg(1 / 30)) - 0.1, ya - 2.25), [conditions], anchor: "east")
  lbl((0.1, ya - 0.95), [DESIGNED], anchor: "west", fill: c-sel)
})

// ---- the body and what it senses of itself ----------------------------------------------------
#let fig-body() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let cx = 6.1
  let limb = (paint: c-text, thickness: 1.4pt, cap: "round", join: "round")
  let J = ()   // joints, drawn last
  // head, with two eyes
  rect((cx - 0.48, 5.3), (cx + 0.48, 6.15), radius: 0.2, fill: c-surface, stroke: limb)
  dot((cx - 0.2, 5.78), paint: c-info, r: 0.08)
  dot((cx + 0.2, 5.78), paint: c-info, r: 0.08)
  line((cx, 5.3), (cx, 4.95), stroke: limb)
  // torso
  line((cx - 0.85, 4.95), (cx + 0.85, 4.95), (cx + 0.5, 3.15), (cx - 0.5, 3.15), close: true, fill: c-surface, stroke: limb)
  // inside the torso: processor, inertial unit, battery
  rect((cx - 0.42, 4.35), (cx + 0.02, 4.7), fill: c-sel.transparentize(80%), stroke: thin(c-sel))
  rect((cx + 0.14, 4.35), (cx + 0.42, 4.7), fill: c-sel.transparentize(80%), stroke: thin(c-sel))
  rect((cx - 0.34, 3.4), (cx + 0.34, 4.1), fill: c-sel.transparentize(80%), stroke: thin(c-sel))
  // arms and legs, mirrored
  for s in (-1, 1) {
    let sh = (cx + s * 0.98, 4.8)
    let el = (cx + s * 1.3, 3.85)
    let ha = (cx + s * 1.18, 2.95)
    line(sh, el, ha, stroke: limb)
    let hip = (cx + s * 0.3, 3.0)
    let kn = (cx + s * 0.38, 1.85)
    let an = (cx + s * 0.34, 0.7)
    line(hip, kn, an, stroke: limb)
    line((an.at(0) - s * 0.12, 0.42), (an.at(0) + s * 0.42, 0.42), stroke: limb)
    line(an, (an.at(0), 0.42), stroke: limb)
    J += (sh, el, hip, kn, an)
  }
  J.push((cx, 5.12))
  for p in J { circle(p, radius: 0.085, fill: c-bg, stroke: thin(c-sel)) }
  line((cx - 1.6, 0.3), (cx + 1.6, 0.3), stroke: thin(c-line-hi))

  // callouts: a leader from a point on the body to a label in the margin
  let call(from, y, side, name, sub, paint: c-text) = {
    let lx = if side < 0 { 3.9 } else { 8.3 }
    line(from, (from.at(0) + side * 0.25, y), (lx, y), stroke: thin(c-line-hi))
    let an = if side < 0 { "east" } else { "west" }
    lbl((lx + side * 0.12, if sub == none { y } else { y + 0.14 }), name, anchor: an, fill: paint)
    if sub != none { ftxt((lx + side * 0.12, y - 0.15), sub, anchor: an) }
  }
  lbl((3.78, 6.6), [SENSES AND ACTS ON THE WORLD], anchor: "east")
  call((cx - 0.2, 5.78), 5.95, -1, [EYES], [a stereo pair])
  call((cx - 0.48, 5.5), 5.25, -1, [MICROPHONE · SPEAKER], none)
  call((cx - 0.06, 5.12), 4.65, -1, [NECK], none)
  call((cx - 1.3, 3.85), 3.85, -1, [ARMS], none)
  call((cx - 0.38, 1.85), 1.85, -1, [LEGS], none)
  call((cx - 0.34, 0.5), 0.75, -1, [ODOMETRY], [from the legs and the inertial unit])

  lbl((8.42, 6.6), [SENSES ITSELF], anchor: "west", fill: c-sel)
  call((cx + 0.42, 4.52), 5.25, 1, [INERTIAL UNIT], none, paint: c-sel)
  call((cx + 0.02, 4.6), 4.55, 1, [PROCESSOR], [temperature], paint: c-sel)
  call((cx + 0.34, 3.75), 3.6, 1, [BATTERY], [voltage · current · charge], paint: c-sel)
  call((cx + 0.47, 1.85), 1.85, 1, [EVERY JOINT], [temperature · current], paint: c-sel)
})

// ---- the stability measure in E0 -----------------------------------------------------------------
// A drawing of the definition. The values are invented to show a low and a high drift.
#let fig-stability() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let beh = ([STAND], [POLICY WALK], [VENDOR WALK], [EXPLORE], [GO HOME], [TALK], [IDLE])
  let one(ox, title, means, paint, verdict, formula) = {
    let (w, h, oy) = (4.9, 2.6, 1.75)
    line((ox, oy + h), (ox, oy), (ox + w, oy), stroke: thin(c-label))
    panel((ox, oy + h + 0.72), title)
    lbl((ox - 0.25, oy + h / 2), [COMPONENT VALUE], angle: 90deg)
    let pts = ()
    for (j, m) in means.enumerate() {
      let x = ox + 0.4 + j * 0.68
      let y = oy + m * h
      line((x, y - 0.26), (x, y + 0.26), stroke: thin(paint))
      line((x - 0.07, y - 0.26), (x + 0.07, y - 0.26), stroke: thin(paint))
      line((x - 0.07, y + 0.26), (x + 0.07, y + 0.26), stroke: thin(paint))
      pts.push((x, y))
      lbl((x + 0.07, oy - 0.12), beh.at(j), anchor: "east", angle: 55deg)
    }
    line(..pts, stroke: thin(paint.transparentize(55%)))
    for p in pts { dot(p, paint: paint, r: 0.08) }
    lbl((ox, oy + h + 0.38), verdict, anchor: "west", fill: paint)
    formula
  }
  one(0.5, [A SELF COMPONENT], (0.50, 0.55, 0.47, 0.52, 0.49, 0.53, 0.50), c-sel, [D SMALL · S NEAR 1], none)
  one(7.1, [A TASK COMPONENT], (0.22, 0.74, 0.58, 0.88, 0.36, 0.14, 0.50), c-info, [D LARGE · S NEAR 0], none)
  // the two quantities, marked on the task panel
  let (ox, oy, h) = (7.1, 1.75, 2.6)
  let xa = ox + 0.4 + 3 * 0.68
  let xb = ox + 0.4 + 4 * 0.68
  line((xa + 0.34, oy + 0.88 * h), (xa + 0.34, oy + 0.36 * h), stroke: thin(c-text), mark: (start: "stealth", end: "stealth", fill: c-text, scale: 0.5))
  line((xa + 0.34, oy + 0.62 * h), (xb + 1.0, oy + 0.75 * h), stroke: thin(c-line-hi))
  ftxt((xb + 1.05, oy + 0.75 * h + 0.14), [difference], anchor: "west", fill: c-text)
  ftxt((xb + 1.05, oy + 0.75 * h - 0.14), [of means], anchor: "west", fill: c-text)
  line((ox + 0.47, oy + 0.22 * h - 0.2), (ox + 0.62, oy + 0.2), stroke: thin(c-line-hi))
  ftxt((ox + 0.66, oy + 0.17), [spread within a behavior], anchor: "west", fill: c-text)
})

// ---- the build order -------------------------------------------------------------------------
#let fig-build() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let steps = (
    ([FORWARD MODEL], [body z below the simulator's on held-out days]),
    ([ORGAN SWAPS], [body surprise no higher than with the code replaced]),
    ([PRECISION STREAMS], [catch rate no lower at E1's false-trip rate]),
    ([WORLD MODEL IN LOOP], [body z below the step 1 model's on held-out days]),
    ([ACTION SELECTION], [charge and joint heat stay in range with no threshold]),
    ([WORKSPACE], [completes the spoken requests that cortex completes]),
    ([SLEEP], [passes E2]),
    ([ONE NETWORK], [surprise and E0 statistics no worse after the merge]),
  )
  let (hh, ind) = (0.6, 0.36)
  // the scaffold every step rests on
  rect((0, 0), (12.2, 0.7), fill: c-surface, stroke: thin(c-text))
  lbl((0.2, 0.35), [THE SCAFFOLD], anchor: "west", fill: c-text, font: mono-sb)
  ftxt((2.6, 0.35), [streams · header · tape · motor door · state log. No step changes them.], anchor: "west")
  for (j, (name, test)) in steps.enumerate() {
    let x = (j + 1) * ind
    let y = 0.7 + j * hh
    rect((x, y), (12.2, y + hh), fill: c-sel.transparentize(92%), stroke: thin(c-sel))
    lbl((x + 0.25, y + hh / 2), [#(j + 1)], fill: c-sel, font: mono-sb, size: s-sm)
    lbl((x + 0.55, y + hh / 2), name, anchor: "west", fill: c-text)
    ftxt((x + 3.55, y + hh / 2), test, anchor: "west")
  }
  let top = 0.7 + 8 * hh
  lbl((0.36 + 3.55, top + 0.25), [THE STEP PASSES WHEN], anchor: "west")
  farrow((0.0, 0.85), (0.0, top), (2.6, top))
  lbl((0.0, top + 0.25), [BUILD ORDER], anchor: "west")
})
