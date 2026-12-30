// A one-page datasheet on the light stock. Example values throughout.
#import "/design/dist/rhym.typ": *
#let t = rhym-light
#set page(width: 8.5in, height: 11in, margin: 0.5in, fill: t.bg)
#set text(font: rhym-sans, size: rhym-size.body, fill: t.text)
#set par(leading: 0.62em)
#let caps(b) = rhym-caps(b, fill: t.label)
#let note(b) = text(size: rhym-size.sm, fill: t.label, b)
#let glyph(g) = text(font: "DejaVu Sans Mono", size: 7.5pt, g)
#grid(columns: (1fr, auto), caps[Municipal Robotics · Datasheet], caps[Rev 0.1 · December 2026])
#v(20pt)
#text(font: rhym-sans-strong, size: rhym-size.display, weight: 600, tracking: -0.02em)[Limb]
#v(-20pt)
#text(size: rhym-size.lg, fill: t.label)[A six-axis arm for one table.]
#v(16pt)

#let ink = t.text
#let hair = rhym-hairline + t.label
#let at(x, y, b) = place(top + left, dx: x, dy: y, b)
#let seg(a, b, s) = place(top + left, line(start: a, end: b, stroke: s))
#let joint(x, y, r) = at(x - r, y - r, circle(radius: r, fill: t.bg, stroke: 1pt + ink))
#let val(b) = text(font: rhym-mono-medium, weight: 500, size: rhym-size.sm, b)
#block(width: 100%, height: 300pt, {
  // table edge, reach arc, arm
  seg((40pt, 262pt), (500pt, 262pt), 1pt + ink)
  let (bx, by) = (150pt, 200pt)
  let arc = range(0, 41).map(i => { let a = (-78deg + i * 1.95deg); (bx + 300pt * calc.cos(a), by + 190pt * calc.sin(a)) })
  place(top + left, curve(stroke: (paint: t.label, thickness: 0.5pt, dash: (3pt, 3pt)), curve.move(arc.first()), ..arc.slice(1).map(p => curve.line(p))))
  at(bx - 26pt, 250pt, rect(width: 52pt, height: 12pt, stroke: 1pt + ink, fill: t.bg))
  at(bx - 17pt, 200pt, rect(width: 34pt, height: 50pt, stroke: 1pt + ink, fill: t.bg))
  let link(a, b, w) = { place(top + left, line(start: a, end: b, stroke: (paint: ink, thickness: w + 2pt, cap: "round"))); place(top + left, line(start: a, end: b, stroke: (paint: t.bg, thickness: w, cap: "round"))) }
  link((bx, by), (220pt, 88pt), 24pt)
  link((220pt, 88pt), (352pt, 118pt), 18pt)
  link((352pt, 118pt), (386pt, 160pt), 13pt)
  joint(bx, by, 9pt); joint(220pt, 88pt, 7pt); joint(352pt, 118pt, 5pt)
  // the one flame: the ring at the flange
  seg((381pt, 172pt), (397pt, 159pt), 3.2pt + rhym-flame-light)
  seg((398pt, 172pt), (404pt, 212pt), hair)
  at(392pt, 215pt, val[light])
  // dimension
  seg((bx, 268pt), (bx, 286pt), hair); seg((450pt, 204pt), (450pt, 286pt), hair)
  seg((bx, 281pt), (450pt, 281pt), hair)
  at(286pt, 276pt, box(fill: t.bg, inset: (x: 5pt, y: 1pt), val[812 mm]))
  at(116pt, 196pt, val[J2]); at(226pt, 58pt, val[J3]); at(350pt, 92pt, val[J5])
})
#v(-3pt)
#caps[Fig 1] #h(4pt) #note[Reach from the shoulder. Drawn to explain, not to scale.]
#v(16pt)
#let row(k, v, u, g) = (k, align(right, text(font: rhym-mono-medium, weight: 500, v)), text(fill: t.label, u), align(right, glyph(g)))
#let rule = none
#grid(columns: (1fr, 2.7in), gutter: 0.45in,
  [
    #caps[Table 1 · What it can do]
    #table(columns: (1fr, 60pt, 34pt, 16pt), stroke: rule, inset: (x, y) => (left: if x == 2 { 5pt } else { 0pt }, right: 0pt, y: 5.5pt),
      ..row([Reach], [812], [mm], [●]), ..row([Payload], [5.0], [kg], [◐]), ..row([Repeatability], [0.04], [mm], [◐]), ..row([Mass], [11.6], [kg], [◐]), ..row([Supply], [48], [V], [●]))
    #note[Example values. #h(4pt) #glyph[■] measured #h(4pt) #glyph[●] derived #h(4pt) #glyph[◐] modeled]
  ],
  [
    #caps[In short]
    #v(1pt)
    It bolts to a table, plugs into the wall and does one job over and over without complaint. When it is ready, the ring at its wrist breathes.
    #v(4pt)
    #table(columns: (1fr, 1fr), stroke: rule, inset: (x: 0pt, y: 5.5pt),
      [Ready], text(fill: t.label)[breathes], [Moving], text(fill: t.label)[steady], [Failed], text(fill: t.label)[steady, red])
  ])
