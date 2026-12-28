// IKEA-Clarity Technical Illustration & Step-Layout Library for Muni Manuals
// Built on CeTZ 0.4.2 + Pilot Light (rhym) tokens from pilot-manual.typ.
// Strictly respects Pilot Light Principle 1: at most ONE orange flame (`c-sel`) per page.

#import "pilot-manual.typ": *

// =============================================================================
// 1. ISOMETRIC & BLUEPRINT DRAWING PRIMITIVES (CeTZ 0.4.2)
// =============================================================================

// True 30-degree isometric projection: (x, y, z) -> (u, v)
#let iso(x, y, z) = {
  let c = 0.8660254
  let s = 0.5
  ((x - y) * c, (x + y) * s + z)
}

// Subtle register-dot blueprint background grid (as in paper/vision/vision.typ art-what)
#let blueprint-grid(xmin, xmax, ymin, ymax, step: 1.0) = {
  import cetz.draw: *
  let nx = int(calc.floor((xmax - xmin) / step))
  let ny = int(calc.floor((ymax - ymin) / step))
  for ix in range(nx + 1) {
    for iy in range(ny + 1) {
      let gx = xmin + ix * step
      let gy = ymin + iy * step
      circle((gx, gy), radius: 0.018, fill: c-line-hi, stroke: none)
    }
  }
}

// Isometric rectangular plate / block / PCB / housing
#let iso-block(
  origin,
  size,
  top-fill: c-raised,
  right-fill: c-surface,
  left-fill: c-bg,
  stroke-col: c-text,
  stroke-w: 0.75pt,
  hidden: false,
) = {
  import cetz.draw: *
  let (ox, oy, oz) = origin
  let (sx, sy, sz) = size
  let p0 = iso(ox, oy, oz)
  let p1 = iso(ox + sx, oy, oz)
  let p2 = iso(ox + sx, oy + sy, oz)
  let p3 = iso(ox, oy + sy, oz)
  let p4 = iso(ox, oy, oz + sz)
  let p5 = iso(ox + sx, oy, oz + sz)
  let p6 = iso(ox + sx, oy + sy, oz + sz)
  let p7 = iso(ox, oy + sy, oz + sz)

  // Visible faces in isometric (+x front-right, +y back-left, +z up):
  // Left-front face (x=ox..ox+sx at y=oy), right-front? Wait:
  // iso(x,y,z) = ((x-y)*cos30, (x+y)*sin30 + z):
  // Minimum v is at (ox, oy, oz) = p0 (front-most bottom corner!).
  // Front-right face: p0 -> p1 -> p5 -> p4
  // Front-left face:  p0 -> p3 -> p7 -> p4
  // Top face:         p4 -> p5 -> p6 -> p7
  line(p0, p3, p7, p4, close: true, fill: left-fill, stroke: stroke-w + stroke-col)
  line(p0, p1, p5, p4, close: true, fill: right-fill, stroke: stroke-w + stroke-col)
  line(p4, p5, p6, p7, close: true, fill: top-fill, stroke: stroke-w + stroke-col)

  if hidden {
    let hs = (paint: c-line-hi, thickness: 0.45pt, dash: "dashed")
    line(p1, p2, stroke: hs)
    line(p3, p2, stroke: hs)
    line(p2, p6, stroke: hs)
  }
}

// Isometric vertical cylinder (RobStride actuator drum, bearing, standoff, Chuk ring, button)
#let iso-drum(
  center,
  radius,
  height,
  body-fill: c-surface,
  top-fill: c-raised,
  stroke-col: c-text,
  stroke-w: 0.75pt,
  bore: 0,
  bolt-circle: 0,
  bolt-count: 0,
) = {
  import cetz.draw: *
  let (cx, cy, cz) = center
  let rx = radius * 1.2247
  let ry = radius * 0.7071
  let bot = iso(cx, cy, cz)
  let top = iso(cx, cy, cz + height)

  // Side walls + bottom front arc
  let n = 28
  let bot-front = range(n + 1).map(k => {
    let a = 180deg + 180deg * k / n
    (bot.at(0) + rx * calc.cos(a), bot.at(1) + ry * calc.sin(a))
  })
  let poly = ((top.at(0) - rx, top.at(1)), ..bot-front, (top.at(0) + rx, top.at(1)))
  line(..poly, close: true, fill: body-fill, stroke: none)
  line((top.at(0) - rx, top.at(1)), (bot.at(0) - rx, bot.at(1)), stroke: stroke-w + stroke-col)
  line((top.at(0) + rx, top.at(1)), (bot.at(0) + rx, bot.at(1)), stroke: stroke-w + stroke-col)
  line(..bot-front, stroke: stroke-w + stroke-col)

  // Top ellipse
  circle(top, radius: (rx, ry), fill: top-fill, stroke: stroke-w + stroke-col)

  // Optional center bore / pilot boss
  if bore > 0 {
    circle(top, radius: (bore * 1.2247, bore * 0.7071), fill: c-bg, stroke: 0.55pt + stroke-col)
  }

  // Optional M3/M4 bolt circle on top face
  if bolt-circle > 0 and bolt-count > 0 {
    let brx = bolt-circle * 1.2247
    let bry = bolt-circle * 0.7071
    for i in range(bolt-count) {
      let a = 360deg * i / bolt-count + 20deg
      let hp = (top.at(0) + brx * calc.cos(a), top.at(1) + bry * calc.sin(a))
      circle(hp, radius: (0.07, 0.042), fill: c-bg, stroke: 0.45pt + stroke-col)
    }
  }
}

// Isometric hole on a top face at (x, y, z)
#let iso-hole(pos, r: 0.08, countersunk: false) = {
  import cetz.draw: *
  let p = iso(..pos)
  if countersunk {
    circle(p, radius: (r * 1.9, r * 1.1), fill: none, stroke: 0.4pt + c-label)
  }
  circle(p, radius: (r * 1.22, r * 0.71), fill: c-bg, stroke: 0.55pt + c-text)
}

// Exploded fastener insertion axis (dashed guide line from screw to target hole)
#let explode-line(from-3d, to-3d, col: c-info) = {
  import cetz.draw: *
  line(
    iso(..from-3d),
    iso(..to-3d),
    stroke: (paint: col, thickness: 0.6pt, dash: (2.2pt, 2pt)),
  )
}

// Isometric socket-head or countersunk screw floating above its hole
#let iso-fastener(pos-3d, target-3d: none, len: 0.38, countersunk: false, hex-tool: false) = {
  import cetz.draw: *
  if target-3d != none {
    explode-line(pos-3d, target-3d)
  }
  let (x, y, z) = pos-3d
  let bot = iso(x, y, z)
  let top = iso(x, y, z + len)
  // Threaded shank
  line(bot, top, stroke: 1.5pt + c-text)
  if countersunk {
    let htop = (top.at(0), top.at(1) + 0.11)
    line((top.at(0) - 0.13, htop.at(1)), (top.at(0) + 0.13, htop.at(1)), (top.at(0), top.at(1) - 0.02), close: true, fill: c-raised, stroke: 0.6pt + c-text)
  } else {
    rect((top.at(0) - 0.11, top.at(1)), (top.at(0) + 0.11, top.at(1) + 0.13), fill: c-raised, stroke: 0.6pt + c-text)
  }
  if hex-tool {
    let kx = top.at(0)
    let ky = top.at(1) + 0.25
    line((kx, ky), (kx, ky + 0.55), (kx + 0.38, ky + 0.72), stroke: (paint: c-label, thickness: 1.2pt, cap: "round", join: "round"))
  }
}

// Primary motion / insertion arrow (`flame: true` ONLY once per page!)
#let motion-arrow(from, to, flame: false, label: none, label-anchor: auto) = {
  import cetz.draw: *
  let col = if flame { c-sel } else { c-text }
  line(from, to, stroke: (paint: col, thickness: 1.4pt), mark: (end: ">", fill: col, size: 0.2))
  if label != none {
    let dx = to.at(0) - from.at(0)
    let dy = to.at(1) - from.at(1)
    let horiz = calc.abs(dx) >= calc.abs(dy)
    let pos = if horiz {
      ((from.at(0) + to.at(0)) / 2, (from.at(1) + to.at(1)) / 2 + 0.26)
    } else {
      ((from.at(0) + to.at(0)) / 2 + 0.18, (from.at(1) + to.at(1)) / 2)
    }
    let anc = if label-anchor != auto { label-anchor } else if horiz { "south" } else { "west" }
    content(pos, anchor: anc, text(font: mono-m, size: s-xs, fill: col)[#label])
  }
}

// Curved rotation / torque arrow
#let turn-arrow(center, radius, start-a, stop-a, col: c-info, label: none) = {
  import cetz.draw: *
  arc(center, start: start-a, stop: stop-a, radius: radius, anchor: "origin", stroke: 1.1pt + col, mark: (end: ">", fill: col, size: 0.16))
  if label != none {
    let ry = if type(radius) == array { radius.at(1) } else { radius }
    content((center.at(0), center.at(1) + ry + 0.28), text(font: mono-m, size: s-xs, fill: col)[#label])
  }
}

// Crisp monochrome callout bubble (inverted ink circle + tabular number + optional leader & text)
#let callout-tag(pos, n, from: none, text-label: none, side: "right") = {
  import cetz.draw: *
  if from != none {
    line(from, pos, stroke: 0.55pt + c-edge)
    circle(from, radius: 0.05, fill: c-text, stroke: none)
  }
  circle(pos, radius: 0.24, fill: c-text, stroke: none)
  content(pos, text(font: mono-sb, size: s-xs, fill: c-bg)[#n])
  if text-label != none {
    let dx = if side == "left" { -0.34 } else { 0.34 }
    let anc = if side == "left" { "east" } else { "west" }
    content((pos.at(0) + dx, pos.at(1)), anchor: anc, text(font: mono-m, size: s-xs, fill: c-text)[#text-label])
  }
}

// Dimension line in CeTZ coordinates
#let dim-line(p1, p2, label, offset: (0, -0.35)) = {
  import cetz.draw: *
  let q1 = (p1.at(0) + offset.at(0), p1.at(1) + offset.at(1))
  let q2 = (p2.at(0) + offset.at(0), p2.at(1) + offset.at(1))
  line(p1, q1, stroke: 0.4pt + c-line-hi)
  line(p2, q2, stroke: 0.4pt + c-line-hi)
  line(q1, q2, stroke: 0.55pt + c-label, mark: (start: "|", end: "|", size: 0.12))
  let mid = ((q1.at(0) + q2.at(0)) / 2, (q1.at(1) + q2.at(1)) / 2)
  rect((mid.at(0) - 0.55, mid.at(1) - 0.14), (mid.at(0) + 0.55, mid.at(1) + 0.14), fill: c-surface, stroke: none)
  content(mid, text(font: mono-m, size: s-xs, fill: c-text)[#label])
}

// IKEA Magnifying Detail Loupe (circular inset with leader from target detail)
#let detail-loupe(target, center, radius, title: none, draw-fn) = {
  import cetz.draw: *
  circle(target, radius: 0.22, fill: none, stroke: (paint: c-info, thickness: 0.65pt, dash: "dashed"))
  line(target, center, stroke: 0.55pt + c-info)
  circle(center, radius: radius, fill: c-bg, stroke: 0.9pt + c-info)
  scope({
    translate(center)
    draw-fn()
  })
  if title != none {
    content((center.at(0), center.at(1) - radius - 0.24), text(font: mono-m, size: s-xs, fill: c-info, tracking: 0.06em)[#upper(title)])
  }
}

// =============================================================================
// 2. 1:1 HARDWARE IDENTIFICATION GAUGE & TOOL BAR (True millimeter geometry!)
// =============================================================================

// `fasteners`: array of `(label, diameter_mm, length_mm, kind, qty)`
// where `kind` is `"shcs"` | `"fhcs"` | `"bhcs"` | `"pin"` | `"insert"` | `"standoff"`
#let hardware-gauge-1to1(fasteners) = wide-spread(
  frame(inset: 10pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      align: horizon,
      caps(fill: c-text)[1:1 Hardware Identification Gauge — Hold Fastener Against Silhouette],
      caps(fill: c-info)[Print at 100% · Do Not Scale],
    )
    #v(0.6em)
    #cetz.canvas(length: 1mm, {
      import cetz.draw: *
      // 100.0 mm calibration ruler along top
      line((0, 0), (100, 0), stroke: 0.8pt + c-text)
      for mm in range(0, 101, step: 5) {
        let h = if calc.rem(mm, 10) == 0 { 3.2 } else { 1.8 }
        line((mm, 0), (mm, h), stroke: 0.5pt + c-text)
        if calc.rem(mm, 10) == 0 {
          content((mm, 5.2), text(font: mono, size: 5.5pt, fill: c-label)[#mm])
        }
      }
      content((104, 1.5), anchor: "west", text(font: mono-m, size: 6pt, fill: c-label)[MM RULER (100.0 MM)])

      // Draw each fastener in exact 1:1 mm silhouette
      let cols = 3
      let col-w = 54
      let row-h = 16
      for (idx, f) in fasteners.enumerate() {
        let (lbl, d, len, kind, qty) = f
        let cx = calc.rem(idx, cols) * col-w + 2
        let cy = -11 - calc.div-euclid(idx, cols) * row-h

        if kind == "shcs" {
          // Socket head cap screw: head height = d, head dia = 1.65*d, shank = len
          let hd = d * 1.65
          let hh = d
          rect((cx, cy - hd / 2), (cx + hh, cy + hd / 2), fill: c-raised, stroke: 0.6pt + c-text)
          rect((cx + hh, cy - d / 2), (cx + hh + len, cy + d / 2), fill: c-bg, stroke: 0.6pt + c-text)
          // Thread ticks
          let nticks = calc.max(2, int(calc.floor(len / 1.6)))
          for t in range(1, nticks) {
            let tx = cx + hh + t * 1.6
            line((tx, cy - d / 2), (tx, cy + d / 2), stroke: 0.3pt + c-line-hi)
          }
        } else if kind == "fhcs" {
          // 90-deg countersunk flat head: total length includes head!
          let hd = d * 2.0
          let hh = d * 0.6
          line((cx, cy - hd / 2), (cx, cy + hd / 2), (cx + hh, cy + d / 2), (cx + hh, cy - d / 2), close: true, fill: c-raised, stroke: 0.6pt + c-text)
          rect((cx + hh, cy - d / 2), (cx + len, cy + d / 2), fill: c-bg, stroke: 0.6pt + c-text)
        } else if kind == "pin" {
          rect((cx, cy - d / 2), (cx + len, cy + d / 2), fill: c-raised, stroke: 0.6pt + c-text)
        } else {
          // Heat-set insert or standoff
          rect((cx, cy - d * 0.75), (cx + len, cy + d * 0.75), fill: c-raised, stroke: 0.6pt + c-info)
        }

        content((cx, cy - 5.8), anchor: "west", text(font: mono-m, size: 6pt, fill: c-text)[#lbl #text(fill: c-label)[×#qty]])
      }
    })
  ],
)

// Visual Bench Tools Strip (`tools`: array of `(name, spec, note)`)
#let tools-strip(tools) = wide-spread(
  frame(inset: 9pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #caps(fill: c-text)[Required Bench Tools & Consumables]
    #v(0.55em)
    #grid(
      columns: (1fr, 1fr, 1fr),
      column-gutter: 10pt,
      row-gutter: 8pt,
      ..tools.map(t => block(
        width: 100%,
        inset: 6pt,
        stroke: 0.45pt + c-line,
        fill: c-bg,
        stack(
          spacing: 0.3em,
          grid(
            columns: (1fr, auto),
            text(font: sans-m, size: s-sm, fill: c-text)[#t.at(0)],
            text(font: mono-m, size: s-xs, fill: c-info)[#t.at(1)],
          ),
          text(size: s-xs, fill: c-label)[#t.at(2)],
        ),
      )),
    )
  ],
)

// =============================================================================
// 3. VISUAL PARTS MANIFEST ("IN THE BOX")
// =============================================================================

// `parts`: array of `(code, name, material, qty, note)`
#let parts-manifest(parts, title: "Parts in the Box") = wide-spread(
  frame(inset: 10pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
    #grid(
      columns: (1fr, auto),
      caps(fill: c-text)[#title],
      caps[#parts.len() Line Items],
    )
    #v(0.6em)
    #table(
      columns: (auto, 1.5fr, auto, auto, 1.4fr),
      [*Code*], [*Part / Subassembly*], [*Material / Spec*], [*Qty*], [*Inspection / Fit Note*],
      ..parts.map(p => (
        text(font: mono-m, size: s-xs, fill: c-info)[#p.at(0)],
        p.at(1),
        text(font: mono, size: s-xs, fill: c-label)[#p.at(2)],
        text(font: mono-sb, size: s-sm, fill: c-text)[×#p.at(3)],
        text(size: s-xs, fill: c-label)[#p.at(4)],
      )).flatten(),
    )
  ],
)

// =============================================================================
// 4. IKEA STEP SPREAD, SAFETY CALLOUTS & DO / DO NOT PANELS
// =============================================================================

#let safety-callout(kind, title, body) = {
  let (col, tag) = if kind == "danger" {
    (c-fault, "DANGER")
  } else if kind == "warn" {
    (c-warn, "CAUTION")
  } else if kind == "ok" {
    (c-ok, "CHECK")
  } else {
    (c-info, "NOTE")
  }
  block(
    width: 100%,
    breakable: false,
    above: 0.9em,
    below: 0.9em,
    inset: (left: 10pt, right: 9pt, y: 7pt),
    fill: c-surface,
    stroke: (left: 2.2pt + col, top: 0.45pt + c-line, right: 0.45pt + c-line, bottom: 0.45pt + c-line),
    stack(
      spacing: 0.35em,
      caps(fill: col)[#tag · #title],
      text(size: s-sm, fill: c-text)[#body],
    ),
  )
}

// IKEA Side-by-Side ✔ DO vs ✖ DO NOT Visual Check
#let do-dont(do-art, do-caption, dont-art, dont-caption) = wide-spread(
  block(breakable: false, above: 1.0em, below: 1.1em,
    grid(
      columns: (1fr, 1fr),
      column-gutter: 10pt,
      frame(inset: 8pt, fill: c-surface, stroke: 0.7pt + c-ok)[
        #grid(
          columns: (auto, 1fr),
          column-gutter: 6pt,
          [#icon-check() #text(font: mono-sb, size: s-sm, fill: c-ok)[DO]],
          text(size: s-xs, fill: c-text)[#do-caption],
        )
        #v(0.45em)
        #align(center, do-art)
      ],
      frame(inset: 8pt, fill: c-surface, stroke: 0.7pt + c-fault)[
        #grid(
          columns: (auto, 1fr),
          column-gutter: 6pt,
          [#icon-cross() #text(font: mono-sb, size: s-sm, fill: c-fault)[DO NOT]],
          text(size: s-xs, fill: c-text)[#dont-caption],
        )
        #v(0.45em)
        #align(center, dont-art)
      ],
    ),
  ),
)

// Main IKEA-style Step Spread
#let build-step(
  num,
  title,
  time: none,
  difficulty: 1,
  parts: (),
  tools: (),
  torque: none,
  loctite: none,
  art: none,
  actions: (),
  check: none,
) = wide-spread(
  block(
    width: 100%,
    breakable: false,
    above: 1.35em,
    below: 1.35em,
    stroke: 0.6pt + c-line-hi,
    fill: c-surface,
    inset: 0pt,
    {
      let nstr = if num < 10 { "0" + str(num) } else { str(num) }
      // Step Header Strip
      block(
        width: 100%,
        fill: c-raised,
        inset: (x: 11pt, y: 7pt),
        stroke: (bottom: 0.5pt + c-line-hi),
        grid(
          columns: (auto, 1fr, auto),
          column-gutter: 10pt,
          align: horizon,
          text(font: mono-sb, size: s-xl, fill: c-text)[#nstr],
          stack(
            spacing: 0.25em,
            text(font: sans-sb, size: s-md, fill: c-text)[#title],
            if parts.len() > 0 {
              text(font: mono, size: s-xs, fill: c-label)[Parts: #parts.join(" · ")]
            },
          ),
          stack(
            spacing: 0.3em,
            align(right, stack(dir: ltr, spacing: 6pt,
              if time != none { text(font: mono-m, size: s-xs, fill: c-label)[#("~" + time)] },
              pips(difficulty),
            )),
            if tools.len() > 0 or torque != none or loctite != none {
              let meta = ()
              if tools.len() > 0 { meta.push(tools.join(", ")) }
              if torque != none { meta.push(torque) }
              if loctite != none { meta.push("Loctite " + loctite) }
              align(right, text(font: mono-m, size: s-xs, fill: c-info)[#meta.join(" · ")])
            },
          ),
        ),
      )

      // Visual Exploded / Isometric Diagram Area
      if art != none {
        block(
          width: 100%,
          fill: c-bg,
          inset: (x: 10pt, y: 9pt),
          stroke: (bottom: 0.5pt + c-line),
          align(center, art),
        )
      }

      // Concise Numbered Sub-Actions + Verification Gate
      block(
        width: 100%,
        inset: (x: 11pt, y: 9pt),
        if check != none {
          grid(
            columns: (1.45fr, 0.85fr),
            column-gutter: 14pt,
            [
              #set text(size: s-sm)
              #enum(
                tight: true,
                spacing: 0.55em,
                ..actions,
              )
            ],
            frame(inset: 7pt, fill: c-bg, stroke: 0.5pt + c-ok)[
              #caps(fill: c-ok)[Verify Before Next Step]
              #v(0.35em)
              #text(size: s-xs, fill: c-text)[#check]
            ],
          )
        } else {
          set text(size: s-sm)
          enum(tight: true, spacing: 0.55em, ..actions)
        },
      )
    },
  ),
)
