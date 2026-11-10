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

#let planned(pos, anchor: "north-east") = cetz.draw.content(pos, anchor: anchor, box(stroke: 0.5pt + c-warn, inset: (x: 4pt, y: 2.5pt), text(font: ("IBM Plex Mono SmBld", "IBM Plex Sans SmBld"), size: 6.5pt, fill: c-warn, tracking: 0.08em, upper[Design · mostly planned])))
#let lbl(pos, body, anchor: "center", fill: c-label, size: s-xs, font: mono-m, angle: 0deg) = cetz.draw.content(pos, anchor: anchor, angle: angle, text(font: font, size: size, fill: fill, tracking: 0.04em, body))

// ---- the cover: growth rings ----------------------------------------------------
// One ring per day of the K1's life, center = 2026-08-05 (arrival). Every number
// comes from data/days.csv; data/README.md says where each column came from.
// Ring width   : distance walked that day (odometer path), log-scaled.
// Ring wobble  : that day's gyro RMS; the trunk keeps every earlier day's wobble.
// Ring color   : that day's sample-weighted mean of segment median hottest-motor temperature, 25 C label -> 50 C orange.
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
  let fmt(key) = [#calc.round(float(day(key).dist_m)) m odometer · #day(key).temp_c °C]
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
  planned((11.93, 7.0))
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
  planned((12.2, 5.35))
  let organs = (([vestibular],), ([memory],), ([hippo-], [campus], [map]), ([cortex],), ([occipital],), ([cerebellum],), ([amygdala],), ([insula],), ([body], [card]), ([medulla], [door]))
  let w = 1.15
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
  ftxt((X(6) - g / 2, 3.27), box(fill: c-bg, inset: (x: 4pt, y: 2pt))[planned · each network starts from its organ's logs], fill: c-label)
  // the bus stays
  let xe = X(9) + w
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
  planned((12.2, 6.6))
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
  planned((12.2, 6.2))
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

// ---- pre-registered result layouts (Figs 5-7) -------------------------------------------------
// No data exists yet: E0 is first scored on 2027-02-06. These figures draw only what the
// preregistrations fix: axes, the predicted direction, the null and control bands, and the
// pass thresholds. Every mark is a prediction or a rule. Nothing here is a measurement.
#let nodata(pos, anchor: "north-east") = cetz.draw.content(pos, anchor: anchor,
  box(stroke: 0.5pt + c-warn, inset: (x: 4pt, y: 2.5pt), text(font: mono-sb, size: s-xs, fill: c-warn, tracking: 0.08em, upper[Prediction / layout · no data yet])))
#let panel(pos, body) = lbl(pos, body, anchor: "west", fill: c-text, font: mono-sb)
#let axes(o, w, h, xl, yl) = {
  import cetz.draw: *
  let (x0, y0) = o
  line((x0, y0 + h), (x0, y0), (x0 + w, y0), stroke: 0.55pt + c-label)
  lbl((x0 + w / 2, y0 - 0.42), xl)
  lbl((x0 - 0.3, y0 + h / 2), yl, angle: 90deg)
}
// a dashed predicted marker: a hollow range with an arrow showing the predicted direction
#let pred-range(x, w, ylo, yhi, paint) = cetz.draw.rect((x, ylo), (x + w, yhi), fill: paint.transparentize(88%), stroke: (paint: paint, thickness: 0.55pt, dash: "dashed"))
#let open-item(body) = text(font: mono-m, size: s-xs, fill: c-warn, tracking: 0.06em)[[OPEN FOR CAM: #body]]

// ---- Fig 5: E0 layout -------------------------------------------------------------------------
// Left: the H1 statistic Δ = median S_self − median S_task for the record and each null.
// Right: H2, the gap over monthly windows. Thresholds from docs/prereg/2026-11-e0-self-probe.md.
#let fig-e0() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  // ---- A: H1 and H3 on one Δ axis
  let (ox, oy, w, h) = (0.6, 0.6, 6.4, 4.0)
  axes((ox, oy), w, h, [], [GAP Δ · SELF − TASK])
  panel((0, 5.25), [A · H1, H3 AND THE NULLS])
  let y0 = oy + 1.0          // Δ = 0
  line((ox, y0), (ox + w, y0), stroke: (paint: c-line-hi, thickness: 0.4pt))
  lbl((ox - 0.08, y0), [0], anchor: "east")
  // shuffle null: a band around 0, its 99th percentile is the pass line
  let p99 = y0 + 1.15
  rect((ox, y0 - 0.55), (ox + w, y0 + 0.55), fill: c-label.transparentize(88%), stroke: none)
  line((ox, p99), (ox + w, p99), stroke: (paint: c-fault, thickness: 0.6pt, dash: "dashed"))
  lbl((ox + 0.08, p99 + 0.55), [SHUFFLE P99 · PASS LINE], anchor: "west", fill: c-fault)
  lbl((ox + 0.08, p99 + 0.3), [+ GROUP TEST p < 0.01], anchor: "west", fill: c-fault)
  lbl((ox + w - 0.05, y0 - 0.43), [shuffle null · behavior labels permuted 10 000×], anchor: "east", font: sans)
  let cols = (
    ([untrained], [network], c-label, false),
    ([hand-written], [organs], c-label, false),
    ([constant-], [behavior sim], c-info, false),
    ([K1], [varied], c-sel, true),
  )
  let cw = 1.0
  let gap = (w - 4 * cw) / 5
  for (j, (a, b, paint, up)) in cols.enumerate() {
    let x = ox + gap + j * (cw + gap)
    if up {
      pred-range(x, cw, p99 + 0.2, oy + h - 0.25, paint)
      line((x + cw / 2, y0 + 0.1), (x + cw / 2, oy + h - 0.3), mark: (end: "stealth", fill: paint, scale: 0.6), stroke: 0.6pt + paint)
      lbl((x + cw / 2, oy + h - 0.05), [?], fill: paint, font: mono-sb)
    } else if j == 2 {
      // H3: a smaller gap than the varied record
      pred-range(x, cw, y0 - 0.1, p99 + 0.6, paint)
      lbl((x + cw / 2, p99 + 0.8), [below K1], fill: paint, font: sans)
    } else {
      pred-range(x, cw, y0 - 0.25, p99 - 0.1, paint)
    }
    lbl((x + cw / 2, oy - 0.2), a, fill: c-text, font: sans)
    lbl((x + cw / 2, oy - 0.48), b, fill: c-text, font: sans)
  }
  lbl((ox + w / 2, oy - 0.85), [nulls predicted below the pass line · K1 above it · H3: sim gap < K1 gap], font: sans)

  // ---- B: H2 over monthly windows
  let (bx, by, bw, bh) = (8.35, 0.6, 3.85, 4.0)
  axes((bx, by), bw, bh, [MONTHLY WINDOW · FIRST 2027-02-06], [GAP Δ])
  panel((7.75, 5.25), [B · H2, GROWTH])
  let yb0 = by + 1.0
  line((bx, yb0), (bx + bw, yb0), stroke: (paint: c-line-hi, thickness: 0.4pt))
  lbl((bx - 0.08, yb0), [0], anchor: "east")
  rect((bx, yb0 - 0.45), (bx + bw, yb0 + 0.45), fill: c-label.transparentize(88%), stroke: none)
  lbl((bx + bw - 0.05, yb0 - 0.3), [no growth · ρ ≤ 0], anchor: "east", font: sans)
  let mx(i) = bx + 0.35 + i * (bw - 0.6) / 5
  for i in range(6) {
    line((mx(i), by), (mx(i), by - 0.08), stroke: 0.5pt + c-label)
    lbl((mx(i), by - 0.2), str(i + 1))
    circle((mx(i), yb0 + 0.45 + i * 0.33), radius: 0.07, fill: none, stroke: (paint: c-sel, thickness: 0.5pt, dash: "dotted"))
  }
  line((mx(0), yb0 + 0.45), (mx(5), yb0 + 0.45 + 5 * 0.33), stroke: (paint: c-sel, thickness: 0.6pt, dash: "dashed"), mark: (end: "stealth", fill: c-sel, scale: 0.6))
  rect((mx(3) - 0.12, by + 0.05), (mx(5) + 0.12, by + bh - 0.05), fill: none, stroke: (paint: c-line-hi, thickness: 0.4pt, dash: "dotted"))
  lbl((mx(4), by + bh + 0.08), [scorable from window 4], font: sans)
  lbl((bx + 0.1, by + bh - 0.25), [PASS · SPEARMAN ρ > 0], anchor: "west", fill: c-fault)
  lbl((bx + 0.1, by + bh - 0.5), [p < 0.05 · ≥ 4 windows], anchor: "west", fill: c-fault)
  nodata((12.2, 6.0))
})

// ---- Fig 6: E1 and E2 layouts -------------------------------------------------------------------
// Left: E1, surprise against the dedicated fall monitor (#785) on the held-out tapes.
// Right: E2, nights in blocks of three and the predicted next-day ordering.
// Thresholds from docs/prereg/2026-11-e1-surprise-vs-detectors.md and 2026-11-e2-sleep-ab.md.
#let fig-e1e2() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  // ---- A: E1 fall, catch rate vs false trips
  let (ox, oy, w, h) = (0.6, 0.6, 4.6, 4.3)
  axes((ox, oy), w, h, [FALSE TRIPS PER AWAKE HOUR], [FALL CATCH RATE])
  panel((0, 5.55), [A · E1, SURPRISE VS DETECTORS])
  let (bx, by) = (ox + 2.6, oy + 2.9)    // the baseline's place on the plot (schematic, unscaled)
  // pass region: catch ≥ baseline − 5 points, false trips ≤ baseline
  rect((ox, by - 0.45), (bx, oy + h), fill: c-ok.transparentize(90%), stroke: (paint: c-ok, thickness: 0.5pt, dash: "dashed"))
  lbl((ox + 0.1, oy + h - 0.2), [PASS H-FALL], anchor: "west", fill: c-ok)
  lbl((ox + 0.1, by - 0.27), [catch ≥ baseline − 5 pts], anchor: "west", fill: c-ok, font: sans)
  line((bx - 0.12, by), (bx + 0.12, by), stroke: 0.7pt + c-text)
  line((bx, by - 0.12), (bx, by + 0.12), stroke: 0.7pt + c-text)
  lbl((bx + 0.15, by + 0.15), [fall monitor], anchor: "west", fill: c-text, font: sans)
  lbl((bx + 0.15, by - 0.13), [baseline, not yet scored], anchor: "west", font: sans)
  // controls: the shifted-alarm 95th percentile and the persistence predictor
  rect((ox, oy), (ox + w, oy + 1.0), fill: c-label.transparentize(88%), stroke: none)
  lbl((ox + w - 0.05, oy + 0.72), [shuffle · alarms shifted 1000×], anchor: "east", font: sans)
  lbl((ox + w - 0.05, oy + 0.45), [surprise must clear its p95], anchor: "east", font: sans)
  pred-range(ox + 2.9, 0.9, oy + 1.25, oy + 2.0, c-info)
  lbl((ox + 3.35, oy + 1.62), [persist.], fill: c-info, font: sans)
  pred-range(ox + 0.7, 0.9, by + 0.3, oy + h - 0.4, c-sel)
  lbl((ox + 1.15, by + 0.82), [?], fill: c-sel, font: mono-sb)
  lbl((ox + 1.15, by + 0.52), [surprise], fill: c-sel, font: sans)
  lbl((ox + w / 2, oy - 0.82), [H-derate and H-drift scored too · 2 of 3 pass], font: sans)

  // ---- B: E2 nights
  let (ex, ey) = (6.3, 0.6)
  panel((6.0, 5.55), [B · E2, SLEEP A/B])
  // the block schedule: 20 blocks of three nights, ≥ 10 complete to score
  let cw = 0.27
  for blk in range(20) {
    let x = ex + blk * cw
    for k in range(3) {
      rect((x + 0.01, 4.35 - k * 0.27), (x + cw - 0.01, 4.6 - k * 0.27), fill: if blk < 10 { c-surface } else { none }, stroke: 0.35pt + c-line-hi)
    }
  }
  line((ex + 10 * cw, 3.75), (ex + 10 * cw, 4.75), stroke: (paint: c-fault, thickness: 0.6pt, dash: "dashed"))
  lbl((ex + 10 * cw + 0.05, 4.92), [≥ 10 BLOCKS TO SCORE], anchor: "west", fill: c-fault)
  lbl((ex, 4.92), [20 BLOCKS · P R N], anchor: "west", fill: c-text)
  lbl((ex, 3.55), [order within each block fixed in advance by a hash], anchor: "west", font: sans)
  // the predicted next-day surprise ordering
  let (ax, ay, aw, ah) = (ex + 0.3, ey, 5.0, 2.45)
  axes((ax, ay), aw, ah, [ARM · NEXT-DAY FIRST 2 H], [SURPRISE (σ)])
  let arms = (([P], [by surprise], c-sel, 0.55), ([R], [random], c-info, 1.0), ([N], [none], c-label, 1.45))
  let colw = 0.9
  for (j, (a, d, paint, y)) in arms.enumerate() {
    let x = ax + 0.4 + j * 1.6
    pred-range(x, colw, ay + y - 0.22, ay + y + 0.22, paint)
    lbl((x + colw / 2, ay + y), a, fill: paint, font: mono-sb)
    lbl((x + colw / 2, ay - 0.2), d, fill: c-text, font: sans)
  }
  line((ax + 0.4 + colw / 2 + 0.55, ay + 0.7), (ax + 1.6 + 0.4 + colw / 2 - 0.55, ay + 0.85), stroke: (paint: c-label, thickness: 0.5pt, dash: "dotted"))
  lbl((ax + aw - 0.05, ay + ah - 0.12), [PASS · MEDIAN (R − P) > 0.1 σ], anchor: "east", fill: c-fault)
  lbl((ax + aw - 0.05, ay + ah - 0.37), [paired Wilcoxon p < 0.05], anchor: "east", fill: c-fault)
  lbl((ax + aw / 2, ay - 0.82), [surprise P < R < N · go home P ≥ R ≥ N], font: sans)
  nodata((12.2, 6.3))
})

// ---- Fig 7: inheritance and the twin prediction ---------------------------------------------------
// Left: what passes from one body to the next. Right: the twin study's predicted divergence (§8.1).
#let fig-inherit() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  panel((0, 5.55), [A · WHAT PASSES])
  fnode((0, 3.3), (2.4, 5.0), [parent], ([K1 · garage],))
  fnode((0, 0.2), (2.4, 1.9), [offspring], ([fresh body],), dashed: true)
  let items = (([genome], true), ([motor skills], true), ([slow latent], false), ([episodic memory], false))
  for (j, (name, pass)) in items.enumerate() {
    let y = 4.5 - j * 1.0
    let paint = if pass { c-ok } else { c-fault }
    rect((3.0, y - 0.32), (5.4, y + 0.32), fill: paint.transparentize(90%), stroke: 0.55pt + paint)
    ftxt((4.2, y), name, fill: c-text)
    if pass {
      farrow((5.45, y), (5.85, y), (5.85, 1.05 + j * 0.25), (2.45, 1.05 + j * 0.25), paint: c-ok)
    } else {
      line((5.45, y), (5.9, y), stroke: 0.55pt + c-fault)
      line((5.8, y - 0.12), (6.0, y + 0.12), stroke: 0.7pt + c-fault)
      line((5.8, y + 0.12), (6.0, y - 0.12), stroke: 0.7pt + c-fault)
    }
    line((2.45, 4.15), (2.95, y), stroke: 0.4pt + c-line-hi)
  }
  ftxt((4.2, -0.15), [green copies · red stays with the individual])

  // ---- B: the twin prediction
  let (ox, oy, w, h) = (7.3, 0.6, 4.9, 4.2)
  axes((ox, oy), w, h, [MONTHS RAISED APART], [BETWEEN-TWIN DIVERGENCE])
  panel((6.7, 5.55), [B · TWINS RAISED APART])
  // ceiling: unrelated genomes; floor: same-world twins
  rect((ox, oy + h - 0.75), (ox + w, oy + h - 0.15), fill: c-label.transparentize(88%), stroke: none)
  lbl((ox + w - 0.05, oy + h - 0.45), [unrelated-genome pairs · ceiling], anchor: "east", font: sans)
  rect((ox, oy + 0.05), (ox + w, oy + 0.55), fill: c-label.transparentize(88%), stroke: none)
  lbl((ox + w - 0.05, oy + 0.3), [same-world twins · noise floor], anchor: "east", font: sans)
  // task components diverge, self-model components stay near the floor
  line((ox + 0.2, oy + 0.75), (ox + w - 0.3, oy + h - 1.05), stroke: (paint: c-info, thickness: 0.7pt, dash: "dashed"), mark: (end: "stealth", fill: c-info, scale: 0.6))
  lbl((ox + 1.55, oy + 1.85), [task group], anchor: "east", fill: c-info, font: sans)
  line((ox + 0.2, oy + 0.75), (ox + w - 0.3, oy + 1.05), stroke: (paint: c-sel, thickness: 0.7pt, dash: "dashed"), mark: (end: "stealth", fill: c-sel, scale: 0.6))
  lbl((ox + w - 1.2, oy + 1.3), [self-model group], fill: c-sel, font: sans)
  for (i, m) in ((0, [0]), (1, [3]), (2, [6]), (3, [12])) {
    let x = ox + 0.2 + i * (w - 0.5) / 3
    line((x, oy), (x, oy - 0.08), stroke: 0.5pt + c-label)
    lbl((x, oy - 0.2), m)
  }
  line((ox + 0.2 + (w - 0.5) / 3, oy), (ox + 0.2 + (w - 0.5) / 3, oy + h - 0.85), stroke: (paint: c-fault, thickness: 0.6pt, dash: "dashed"))
  lbl((ox + 0.3 + (w - 0.5) / 3, oy + h - 1.0), [T1 SCORED · 3 MO], anchor: "west", fill: c-fault)
  nodata((12.2, 6.3))
})

// ---- Self-gap toy: Δ against behavior count at 4000 steps (data/selfgap/summary.txt) ---------
// Mean ± s.e.m. over the seeds where Δ is defined (14 to 19 of 20 per point).
#let fig-selfgap() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let (ox, oy, w, h) = (0.9, 0.6, 7.6, 3.6)
  let (ylo, yhi) = (-0.10, 0.18)
  let X(b) = ox + (b - 1.5) / 6 * w
  let Y(v) = oy + (v - ylo) / (yhi - ylo) * h
  axes((ox, oy), w, h, [], [GAP Δ])
  lbl((ox + w / 2, oy - 0.62), [BEHAVIORS B · STEPS FIXED AT 4000])
  line((ox, Y(0)), (ox + w, Y(0)), stroke: (paint: c-line-hi, thickness: 0.4pt))
  for v in (-0.1, 0, 0.1) { lbl((ox - 0.08, Y(v)), [#v], anchor: "east") }
  for b in range(2, 8) { lbl((X(b), oy - 0.15), [#b], anchor: "north") }
  let series = (
    ("main", c-sel, -0.08, ((.0271, .0437), (.0688, .0396), (.0687, .0386), (.1183, .0348), (-.0159, .0395), (.0602, .0243))),
    ("no shared interoception", c-info, 0.0, ((-.0207, .0372), (-.0485, .0390), (-.0346, .0312), (-.0085, .0298), (-.0119, .0186), (.0120, .0186))),
    ("unlimited capacity", c-label, 0.08, ((.0672, .0356), (.1036, .0307), (.0366, .0302), (.0556, .0269), (.0196, .0229), (.0644, .0245))),
  )
  for (k, (name, paint, dx, pts)) in series.enumerate() {
    let prev = none
    for (i, (m, e)) in pts.enumerate() {
      let x = X(i + 2) + dx
      line((x, Y(m - e)), (x, Y(m + e)), stroke: 0.55pt + paint)
      circle((x, Y(m)), radius: 0.055, fill: paint, stroke: none)
      if prev != none { line(prev, (x, Y(m)), stroke: (paint: paint.transparentize(50%), thickness: 0.45pt)) }
      prev = (x, Y(m))
    }
    lbl((ox + (0, 1.1, 4.4).at(k), oy + h + 0.3), upper(name), anchor: "west", fill: paint)
  }
})
