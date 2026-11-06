// Figures for the IPSE paper, drawn in cetz in the house style (paper/ribt).
// The palette repeats ipse.typ's color roles: an included or imported file
// cannot see the parent's bindings.

#import "@preview/cetz:0.4.2"

#let c-bg      = rgb("#0b0907")
#let c-surface = rgb("#15110d")
#let c-line    = rgb("#2a2119")
#let c-line-hi = rgb("#4a3a2a")
#let c-text    = rgb("#e8e1d2")
#let c-label   = rgb("#a08d70")
#let c-sel     = rgb("#ff5f00")
#let c-ok      = rgb("#39ff14")
#let c-warn    = rgb("#ffd400")
#let c-fault   = rgb("#ff2052")
#let c-info    = rgb("#00f0ff")

#let mono-m  = ("IBM Plex Mono Medm", "IBM Plex Sans Medm")
#let mono-sb = ("IBM Plex Mono SmBld", "IBM Plex Sans SmBld")
#let sans    = ("IBM Plex Sans",)
#let s-xs = 6.5pt
#let s-sm = 7.5pt

// Web only: motion hooks. post.css picks the shapes it animates by color, so a tagged
// shape keeps its color with n subtracted from its alpha (invisible), and overlays are
// drawn only in the HTML build. The PDF is untouched.
#let web = sys.inputs.at("target", default: "pdf") == "html"
#let tag(c, n) = if web { let (r, g, b, a) = c.rgb().components(); rgb(r, g, b, int(calc.round(a / 100% * 255)) - n) } else { c }
#let overlay(body) = if web { body }

#let lbl(pos, body, anchor: "center", fill: c-label, size: s-xs, font: mono-m, angle: 0deg) = cetz.draw.content(pos, anchor: anchor, angle: angle, text(font: font, size: size, fill: fill, tracking: 0.04em, body))

// ---- the cover: growth rings ----------------------------------------------------
// One ring per day of the K1's life, center = 2026-08-05 (arrival). Every number
// comes from data/days.csv; data/README.md says where each column came from.
// Ring width   : distance walked that day (odometer path), log-scaled.
// Ring wobble  : that day's gyro RMS; the trunk keeps every earlier day's wobble.
// Ring color   : that day's median hottest-motor temperature, label -> orange.
// No line      : no record of the robot that day.
#let days = csv("../data/days.csv", row-type: dictionary)
#let num(s) = if s == "" { none } else { float(s) }
#let ring-stats = {
  let on = days.filter(d => d.state != "none")
  let dist = days.map(d => num(d.dist_m)).filter(x => x != none)
  (
    n: days.len(),
    on: on.len(),
    measured: days.filter(d => d.state == "trace" or d.state == "digest").len(),
    dist: dist.sum(),
    first: days.first().date,
    last: days.last().date,
  )
}

#let rings(width: 17.8, height: 10.6, radius: 5.0) = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let N = 240
  let tau = 2 * calc.pi
  // raw widths, then scaled so the trunk has the given radius
  let raw = days.map(d => {
    let dm = num(d.dist_m)
    if d.state == "none" { 0.03 }
    else if dm == none { 0.07 }
    else { 0.07 + 0.30 * calc.ln(1 + dm / 3) }
  })
  let k = radius / raw.sum()
  let cx = radius + 0.25
  let cy = height / 2
  let off = range(N).map(_ => 0.0)
  let rough = range(N).map(_ => 0.0)
  let drawn = ()
  let r = 0.0
  let marks = (:)
  for (i, d) in days.enumerate() {
    let w = raw.at(i) * k
    r += w
    let g = num(d.gyro_rms)
    if g != none {
      // the day's new irregularity: low lobes plus fine roughness, amplitude from the IMU,
      // phases fixed per day; clamped below the ring's own width so rings never cross
      let a = calc.min(g * 0.32, 0.35 * w)
      let ph(j) = calc.rem(i * 2.399963 * j + j * j * 0.7, tau)
      off = range(N).map(n => {
        let th = tau * n / N
        let lo = calc.sin(3 * th + ph(3)) * 0.45 + calc.sin(5 * th + ph(5)) * 0.3 + calc.sin(2 * th + ph(2)) * 0.25
        let hi = calc.sin(13 * th + ph(13)) * 0.5 + calc.sin(29 * th + ph(29)) * 0.3 + calc.sin(47 * th + ph(47)) * 0.2
        off.at(n) * 0.99 + a * lo
      })
      rough = range(N).map(n => {
        let th = tau * n / N
        a * 0.35 * (calc.sin(13 * th + ph(13)) * 0.5 + calc.sin(29 * th + ph(29)) * 0.3 + calc.sin(47 * th + ph(47)) * 0.2)
      })
    } else {
      rough = range(N).map(_ => 0.0)
    }
    let pts = range(N).map(n => {
      let th = tau * n / N
      let rr = r + off.at(n) + rough.at(n)
      (cx + rr * calc.cos(th), cy + rr * calc.sin(th))
    })
    let t = num(d.temp_c)
    let paint = if d.state == "none" { none }
      else if d.state == "noted" { c-line-hi }
      else if t != none { color.mix((c-sel, calc.clamp((t - 25) / 25, 0, 1) * 100%), (c-label, (1 - calc.clamp((t - 25) / 25, 0, 1)) * 100%)) }
      else { c-label.transparentize(25%) }
    let th = if d.state == "none" { 0.12pt } else if d.state == "trace" { 0.55pt } else if d.state == "digest" { 0.32pt } else { 0.28pt }
    drawn.push((pts, paint, th))
    marks.insert(d.date, pts)
  }
  // bark: one more outline just outside the latest day, holding its shape
  let bark = range(N).map(n => {
    let th = tau * n / N
    let rr = r + 0.07 + off.at(n)
    (cx + rr * calc.cos(th), cy + rr * calc.sin(th))
  })
  line(..bark, close: true, fill: c-surface, stroke: (paint: c-line-hi, thickness: 1.4pt))
  for (pts, paint, th) in drawn { if paint != none { line(..pts, close: true, stroke: (paint: paint, thickness: th)) } }
  // the pith: the first day
  circle((cx, cy), radius: 0.06, fill: c-sel, stroke: none)
  // annotations on the right, hairline leaders at fixed angles
  let lx = cx + radius + 1.0
  let at(key, ang) = marks.at(key).at(calc.rem(int(calc.round(ang / 360deg * N)) + N, N))
  let note(p, y, a, b, hot: false) = {
    line(p, (lx - 0.12, y), stroke: 0.3pt + c-label.transparentize(30%))
    circle(p, radius: 0.035, fill: if hot { c-sel } else { c-label }, stroke: none)
    lbl((lx, y + 0.13), a, anchor: "west", fill: if hot { c-sel } else { c-text })
    lbl((lx, y - 0.17), b, anchor: "west")
  }
  let day(key) = days.find(d => d.date == key)
  let fmt(key) = [#calc.round(float(day(key).dist_m)) m walked · #day(key).temp_c °C]
  note((cx, cy), cy + 2.6, [Aug 5], [arrives · day one])
  let (g0, g1) = (at("2026-08-26", 14deg), at("2026-10-08", 14deg))
  note(((g0.at(0) + g1.at(0)) / 2, (g0.at(1) + g1.at(1)) / 2), cy + 1.2, [Aug 27 – Oct 7], [42 days · no record])
  note(at("2026-10-09", 2deg), cy + 0.0, [Oct 9], [first walk on our own policy])
  note(at("2026-11-04", -12deg), cy - 1.2, [Nov 4], fmt("2026-11-04"), hot: true)
  note(at("2026-11-05", -26deg), cy - 2.6, [Nov 5], fmt("2026-11-05"))
})

// ---- Fig 1: the lifeform ----------------------------------------------------------
#let fig-lifeform() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let arrow(..pts, paint: c-label, dash: none) = line(..pts, mark: (end: "stealth", fill: paint, scale: 0.6), stroke: (paint: paint, thickness: 0.55pt, dash: dash))
  let txt(pos, body, fill: c-label, anchor: "center", angle: 0deg) = lbl(pos, body, fill: fill, font: sans, anchor: anchor, angle: angle)
  let node(a, b, title, lines, hot: false, dashed: false) = {
    let p = if hot { c-sel } else { c-line-hi }
    rect(a, b, fill: if hot { c-sel.transparentize(90%) } else { c-surface }, stroke: (paint: p, thickness: 0.55pt, dash: if dashed { "dashed" } else { none }))
    let x = (a.at(0) + b.at(0)) / 2
    let top = b.at(1)
    lbl((x, top - 0.3), upper(title), fill: if hot { c-sel } else { c-text }, font: mono-sb)
    for (j, l) in lines.enumerate() { txt((x, top - 0.68 - j * 0.3), l) }
  }
  // inheritable code
  node((0, 4.3), (2.6, 6.1), [genome], ([frozen reflexes], [interoceptive priors], [body plan]))
  node((0, 1.9), (2.6, 3.7), [epigenome], ([learned networks], [rewritten by sleep]), hot: true)
  // the body
  node((3.2, 3.2), (5.1, 4.8), [body], ([current limits], [compliance]))
  arrow((2.65, 5.0), (3.15, 4.55))
  arrow((2.65, 3.0), (3.15, 3.45))
  // brainstem: a narrow wall every action crosses
  rect((5.45, 1.9), (6.4, 6.1), fill: c-fault.transparentize(90%), stroke: 0.55pt + c-fault)
  lbl((5.66, 4.0), [BRAINSTEM], fill: c-fault, font: mono-sb, angle: 90deg)
  txt((5.93, 4.0), [medulla · deadman · e-stop], angle: 90deg)
  txt((6.19, 4.0), [never overridden], fill: c-fault, angle: 90deg)
  arrow((5.15, 4.0), (5.4, 4.0))
  // development: a staircase of skills
  let steps = ([babble], [stand], [walk], [go places], [pick up])
  let sx = 6.65
  let sw = 1.07
  for (j, s) in steps.enumerate() {
    let x = sx + j * sw
    let y = 4.95 + j * 0.12
    rect((x, 4.85), (x + sw - 0.07, y + 0.5), fill: c-surface, stroke: 0.5pt + c-line-hi)
    txt((x + (sw - 0.07) / 2, y + 0.25), s, fill: c-text)
  }
  lbl((sx, 6.0), [DEVELOPMENT], anchor: "west", fill: c-text, font: mono-sb)
  arrow((6.43, 5.2), (6.62, 5.2))
  // life and sleep
  node((6.65, 3.3), (11.93, 4.35), [life], ([surprise · arousal · curiosity],))
  node((6.65, 1.3), (11.93, 2.35), [sleep], ([replays the day's surprises],))
  arrow((9.3, 4.8), (9.3, 4.4))
  arrow((9.3, 3.25), (9.3, 2.4))
  arrow((6.43, 3.8), (6.62, 3.8))
  // sleep writes back into the epigenome
  arrow((6.6, 1.6), (2.95, 1.6), (2.95, 2.3), (2.65, 2.3), paint: c-sel)
  lbl((4.6, 1.82), [WRITES BACK], fill: c-sel)
  // offspring
  node((0, -1.25), (2.6, 0.45), [offspring], ([genome], [motor skills]), dashed: true)
  arrow((1.3, 1.85), (1.3, 0.5), dash: "dashed")
  arrow((-0.05, 5.2), (-0.35, 5.2), (-0.35, -0.4), (-0.05, -0.4), dash: "dashed")
  // web: an orange pulse travels life, sleep, the write-back and the epigenome (post.css)
  overlay({
    let glow(n) = (paint: tag(c-sel, n), thickness: 1.1pt)
    rect((6.65, 3.3), (11.93, 4.35), stroke: glow(1))
    line((9.3, 3.25), (9.3, 2.4), stroke: glow(2))
    rect((6.65, 1.3), (11.93, 2.35), stroke: glow(3))
    line((6.6, 1.6), (2.95, 1.6), (2.95, 2.3), (2.65, 2.3), stroke: glow(4))
    rect((0, 1.9), (2.6, 3.7), stroke: glow(5))
  })
  // what stays with the individual
  rect((3.2, -1.25), (11.93, 0.45), fill: none, stroke: (paint: c-line-hi, thickness: 0.5pt, dash: "dotted"))
  lbl((3.45, -0.15), [NEVER INHERITED], anchor: "west", fill: c-text, font: mono-sb)
  txt((3.45, -0.55), [the slow latent · episodic memory], anchor: "west")
  txt((11.68, -0.35), [stays with the individual], anchor: "east")
})

// ---- placeholders for figures not yet drawn ------------------------------------------
#let placeholder(title, body, height: 4.2cm) = block(width: 100%, height: height, fill: c-surface, stroke: (paint: c-line-hi, thickness: 0.6pt, dash: "dashed"), inset: 12pt, {
  set align(left)
  text(font: mono-sb, size: s-xs, tracking: 0.12em, fill: c-warn, upper[Placeholder · ] + upper(title))
  v(0.6em)
  text(font: sans, size: s-sm, fill: c-label, body)
})

// ---- shared helpers for the box-and-arrow figures -------------------------------------
#let farrow(..pts, paint: c-label, dash: none) = cetz.draw.line(..pts, mark: (end: "stealth", fill: paint, scale: 0.6), stroke: (paint: paint, thickness: 0.55pt, dash: dash))
#let ftxt(pos, body, fill: c-label, anchor: "center", angle: 0deg) = lbl(pos, body, fill: fill, font: sans, anchor: anchor, angle: angle)
#let fnode(a, b, title, lines, hot: false, paint: none, dashed: false) = {
  let p = if paint != none { paint } else if hot { c-sel } else { c-line-hi }
  cetz.draw.rect(a, b, fill: if hot { c-sel.transparentize(90%) } else if paint != none { paint.transparentize(90%) } else { c-surface }, stroke: (paint: p, thickness: 0.55pt, dash: if dashed { "dashed" } else { none }))
  let x = (a.at(0) + b.at(0)) / 2
  let top = b.at(1)
  lbl((x, top - 0.3), upper(title), fill: if paint != none { paint } else if hot { c-sel } else { c-text }, font: mono-sb)
  for (j, l) in lines.enumerate() { ftxt((x, top - 0.68 - j * 0.3), l) }
}

// ---- Fig 2: from the developmental scaffold to learned organs ----------------------------
#let fig-organs() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let organs = (([vestibular],), ([memory],), ([hippocampus], [map]), ([cortex],), ([occipital],), ([cerebellum],), ([amygdala],), ([medulla], [door]))
  let w = 1.46
  let g = 0.07
  let X(i) = i * (w + g)
  // a small network glyph: three layers of nodes, fully connected
  let net(cx, cy, n) = {
    let layers = ((-0.42, (-0.16, 0.0, 0.16)), (0.0, (-0.08, 0.08)), (0.42, (-0.16, 0.0, 0.16)))
    for li in range(2) {
      let (x0, ys0) = layers.at(li)
      let (x1, ys1) = layers.at(li + 1)
      for y0 in ys0 { for y1 in ys1 { line((cx + x0, cy + y0), (cx + x1, cy + y1), stroke: 0.25pt + tag(c-sel.transparentize(45%), n)) } }
    }
    for (x, ys) in layers { for y in ys { circle((cx + x, cy + y), radius: 0.035, fill: tag(c-sel, n), stroke: none) } }
  }
  lbl((0, 5.0), [TODAY · HAND-WRITTEN], anchor: "west", fill: c-text, font: mono-sb)
  for (i, name) in organs.enumerate() {
    let x = X(i)
    // tags 1..8: post.css cross-fades organ i into its network, one after another
    let n = i + 1
    rect((x, 3.75), (x + w, 4.7), fill: tag(c-surface, n), stroke: 0.55pt + tag(c-line-hi, n))
    let k = name.len()
    for (j, l) in name.enumerate() { ftxt((x + w / 2, 4.22 + (k - 1) * 0.14 - j * 0.28), l, fill: tag(c-text, n)) }
    farrow((x + w / 2, 3.7), (x + w / 2, 2.85), dash: "dashed")
    rect((x, 1.75), (x + w, 2.8), fill: tag(c-sel.transparentize(90%), n), stroke: 0.55pt + tag(c-sel, n))
    net(x + w / 2, 2.27, n)
    line((x + w / 2, 1.7), (x + w / 2, 1.05), stroke: 0.55pt + c-label)
  }
  lbl((0, 3.27), box(fill: c-bg, inset: (right: 4pt, y: 2pt))[LATER · LEARNED], anchor: "west", fill: c-sel, font: mono-sb)
  ftxt((X(5) - g / 2, 3.27), box(fill: c-bg, inset: (x: 4pt, y: 2pt))[each network is trained on its organ's recorded inputs and outputs], fill: c-label)
  // the bus stays
  let xe = X(7) + w
  rect((0, 0.7), (xe, 1.05), fill: c-surface, stroke: 0.55pt + c-label)
  lbl((xe / 2, 0.875), [TYPED LATCHED BUS · THE INTERFACE STAYS], fill: c-text)
  // the body interface and the brainstem, both under the bus
  line((2.2, 0.65), (2.2, 0.2), stroke: 0.55pt + c-label)
  fnode((0, -1.0), (4.4, 0.2), [body interface], ([K1 · G1 · tape · simulator],))
  line((X(6) + 0.6, 0.65), (X(6) + 0.6, 0.2), stroke: 0.55pt + c-fault)
  fnode((X(4), -1.0), (xe, 0.2), [brainstem], ([innate · never learned · never overridden],), paint: c-fault)
})

// ---- Fig 3: the four pillars ---------------------------------------------------------------
#let fig-pillars() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  // 1 interoception
  fnode((0, 1.4), (2.75, 3.8), [interoception], ([battery], [joint temperature], [motor current], [IMU]))
  ftxt((1.375, 1.1), [enters as observation])
  // 2 timescales: MTRSSM
  rect((3.35, 0.15), (7.9, 5.05), fill: none, stroke: (paint: c-line-hi, thickness: 0.5pt, dash: "dotted"))
  lbl((3.5, 4.82), [MTRSSM], anchor: "west", fill: c-text, font: mono-sb)
  fnode((3.65, 3.25), (7.6, 4.45), [fast latent], ([sensorimotor dynamics],))
  fnode((3.65, 0.45), (7.6, 2.35), [slow latent · workspace], ([situation and state of being], [capacity-limited broadcast]), hot: true)
  farrow((2.8, 3.1), (3.6, 3.75))
  farrow((2.8, 2.1), (3.6, 1.55))
  farrow((5.0, 3.2), (5.0, 2.4))
  farrow((6.3, 2.4), (6.3, 3.2))
  ftxt((4.95, 2.8), [abstracts], anchor: "east")
  ftxt((6.35, 2.8), [sets context], anchor: "west")
  // 3 episodic memory, keyed by the slow latent
  fnode((8.8, 3.2), (12.2, 4.6), [episodic memory], ([keyed by the slow latent],))
  farrow((7.65, 2.1), (8.75, 3.45), paint: c-sel)
  ftxt((8.4, 2.6), [key], fill: c-sel, anchor: "west")
  // 4 inner speech, recruited by the workspace
  fnode((8.8, 0.3), (12.2, 1.95), [inner speech], ([a local language model], [one faculty, not the planner]))
  farrow((7.95, 1.45), (8.75, 1.45), paint: c-sel)
  farrow((8.75, 0.8), (7.95, 0.8), dash: "dashed")
  line((7.65, 1.45), (7.95, 1.45), stroke: 0.55pt + c-sel)
  line((7.65, 0.8), (7.95, 0.8), stroke: (paint: c-label, thickness: 0.55pt, dash: "dashed"))
  ftxt((8.35, 1.65), [recruits], fill: c-sel)
  ftxt((8.35, 0.6), [words])
  // web: flow from interoception up to the slow latent, and now and then words come back (post.css)
  overlay({
    let glow(n, dash: none) = (paint: tag(c-sel, n), thickness: 1.0pt, dash: dash)
    line((2.8, 3.1), (3.6, 3.75), stroke: glow(1))
    line((5.0, 3.2), (5.0, 2.4), stroke: glow(2))
    line((8.75, 0.8), (7.65, 0.8), stroke: glow(3, dash: "dashed"))
  })
})

// ---- Fig 4: the surprise loop ---------------------------------------------------------------
#let fig-surprise() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  fnode((0, 3.2), (2.3, 4.5), [medulla], ([sends the command],))
  fnode((3.6, 3.2), (6.2, 4.5), [body and world], ([what happens],))
  fnode((3.6, 0.9), (6.2, 2.2), [forward model], ([one step · phyz at first],))
  farrow((2.35, 3.85), (3.55, 3.85))
  ftxt((2.95, 4.07), [command])
  farrow((1.25, 3.15), (1.25, 1.55), (3.55, 1.55), paint: c-sel)
  lbl((1.35, 2.35), [EFFERENCE COPY], fill: c-sel, anchor: "west")
  // the comparator
  let (qx, qy) = (7.15, 2.7)
  circle((qx, qy), radius: 0.26, fill: c-surface, stroke: 0.55pt + c-text)
  lbl((qx, qy), [−], fill: c-text, size: 9pt, font: mono-sb)
  farrow((6.25, 3.85), (qx, 3.85), (qx, qy + 0.3))
  ftxt((7.27, 3.5), [sensed], anchor: "west")
  farrow((6.25, 1.55), (qx, 1.55), (qx, qy - 0.3))
  ftxt((7.27, 1.9), [predicted], anchor: "west")
  // surprise, weighted by precision
  fnode((8.0, 2.1), (12.2, 3.3), [surprise], ([a typed stream for each organ],), hot: true)
  farrow((qx + 0.3, qy), (7.95, qy), paint: c-sel)
  fnode((8.0, 4.0), (12.2, 5.2), [precision], ([arousal · fatigue · curiosity],))
  farrow((10.1, 3.95), (10.1, 3.35))
  ftxt((10.2, 3.64), [weights each error], anchor: "west")
  // what surprise drives
  let outs = ([attention], [sleep replay], [E0])
  let ow = 1.33
  let xs = range(3).map(j => 8.0 + j * (ow + 0.1))
  line((10.1, 2.05), (10.1, 1.6), stroke: 0.55pt + c-label)
  line((xs.at(0) + ow / 2, 1.6), (xs.at(2) + ow / 2, 1.6), stroke: 0.55pt + c-label)
  for (j, o) in outs.enumerate() {
    let x = xs.at(j)
    rect((x, 0.5), (x + ow, 1.2), fill: c-surface, stroke: 0.55pt + c-line-hi)
    ftxt((x + ow / 2, 0.85), o, fill: c-text)
    farrow((x + ow / 2, 1.6), (x + ow / 2, 1.25))
  }
  lbl((8.0, 0.2), [SURPRISE DRIVES], anchor: "west")
  // web: dashes travel the loop and the comparator pulses (post.css)
  overlay({
    let ants(n) = (paint: tag(c-sel, n), thickness: 0.9pt, dash: (array: (2.2pt, 4.4pt)))
    line((2.35, 3.85), (3.55, 3.85), stroke: ants(1))
    line((1.25, 3.15), (1.25, 1.55), (3.55, 1.55), stroke: ants(1))
    line((6.25, 3.85), (qx, 3.85), (qx, qy + 0.3), stroke: ants(1))
    line((6.25, 1.55), (qx, 1.55), (qx, qy - 0.3), stroke: ants(1))
    line((qx + 0.3, qy), (7.95, qy), stroke: ants(1))
    circle((qx, qy), radius: 0.26, stroke: (paint: tag(c-sel, 2), thickness: 1.2pt))
  })
})
