// Municipal Robotics — Assembly Manual House Template ("Pilot Light" / rhym)
// Unifies the Muni Research Blog Typst system (paper/vision, paper/irys, design/dist/rhym.typ)
// with clean visual assembly spreads.
//
// Compile (dark research-blog edition, default):
//   typst compile --root . --font-path fonts --ignore-system-fonts <product>.typ
// Compile (light bench-print edition, toner-free warm stock):
//   typst compile --root . --font-path fonts --ignore-system-fonts --input stock=light <product>.typ <product>-print.pdf
// Compile (web HTML post):
//   typst compile --features html --format html --input target=html --root . --font-path fonts --ignore-system-fonts <product>.typ

#import "@preview/cetz:0.4.2"

#let web = sys.inputs.at("target", default: "pdf") == "html"
#let stock = sys.inputs.at("stock", default: "dark")
#let is-light = stock == "light"

// ---- rhym tokens (from design/dist/rhym.typ & design/media/print.md) --------
#let palette = if is-light {
  (
    bg: rgb("#f3eee4"),
    surface: rgb("#fbf8f2"),
    raised: rgb("#e9e2d5"),
    hover: rgb("#ddd4c5"),
    line: rgb("#d9cfbf"),
    line-hi: rgb("#8a7a64"),
    edge: rgb("#857560"),
    text: rgb("#1a140e"),
    label: rgb("#655644"),
    faint: rgb("#8a7a64"),
    sel: rgb("#d45500"),
    sel-ink: rgb("#ffffff"),
    ok: rgb("#1b7840"),
    warn: rgb("#7d5c00"),
    fault: rgb("#c42020"),
    info: rgb("#1d6a80"),
  )
} else {
  (
    bg: rgb("#0b0907"),
    surface: rgb("#15110d"),
    raised: rgb("#1e1813"),
    hover: rgb("#2a2119"),
    line: rgb("#2a2119"),
    line-hi: rgb("#4a3a2a"),
    edge: rgb("#8c7d69"),
    text: rgb("#e8e1d2"),
    label: rgb("#a08d70"),
    faint: rgb("#6b5a44"),
    sel: rgb("#ff6600"),
    sel-ink: rgb("#000000"),
    ok: rgb("#4fd88a"),
    warn: rgb("#e9c84a"),
    fault: rgb("#ff5a4a"),
    info: rgb("#4cc8e0"),
  )
}

#let c-bg      = palette.bg
#let c-surface = palette.surface
#let c-raised  = palette.raised
#let c-line    = palette.line
#let c-line-hi = palette.line-hi
#let c-edge    = palette.edge
#let c-text    = palette.text
#let c-label   = palette.label
#let c-faint   = palette.faint
#let c-sel     = palette.sel     // The ONE flame per page — use strictly at most once per page!
#let c-sel-ink = palette.sel-ink
#let c-ok      = palette.ok
#let c-warn    = palette.warn
#let c-fault   = palette.fault
#let c-info    = palette.info

// Product family hues (research-blog brand-re)
#let fam-colors = if is-light {
  (
    make: rgb("#1b7840"),
    world: rgb("#1d6a80"),
    body: rgb("#b81d48"),
    power: rgb("#8a6500"),
    mind: rgb("#d45500"),
    silicon: rgb("#655644"),
    tang: rgb("#8a6500"),
    vcad: rgb("#b81d48"),
    phyz: rgb("#1d6a80"),
    irys: rgb("#a81c8c"),
    frog: rgb("#1b7840"),
    ribt: rgb("#6b3fa0"),
  )
} else {
  (
    make: rgb("#39ff14"),
    world: rgb("#00f0ff"),
    body: rgb("#ff2052"),
    power: rgb("#ffd400"),
    mind: rgb("#ff6600"),
    silicon: rgb("#a08d70"),
    tang: rgb("#ffd400"),
    vcad: rgb("#ff2052"),
    phyz: rgb("#00f0ff"),
    irys: rgb("#ff2bd6"),
    frog: rgb("#39ff14"),
    ribt: rgb("#b388ff"),
  )
}

#let brand-map = (
  ("loon", "make"),
  ("tang", "tang"),
  ("vcad", "vcad"),
  ("kosm", "world"),
  ("phyz", "phyz"),
  ("irys", "irys"),
  ("rook", "body"),
  ("lymb", "body"),
  ("chuk", "body"),
  ("gryp", "body"),
  ("knub", "body"),
  ("skul", "body"),
  ("kywy", "body"),
  ("frog", "frog"),
  ("nerv", "power"),
  ("nogn", "power"),
  ("hart", "power"),
  ("torc", "body"),
  ("ipse", "mind"),
  ("muon", "mind"),
  ("ribt", "ribt"),
)

#let brand-re = regex("(?i)\\b(" + brand-map.map(p => p.at(0)).sorted(key: s => -s.len()).join("|") + ")\\b")
#let brand-color(name) = {
  let m = brand-map.find(p => p.at(0) == lower(name))
  if m != none { fam-colors.at(m.at(1)) } else { c-text }
}

// ---- Typography (IBM Plex Sans + IBM Plex Mono, design/media/print.md) ------
#let sans    = ("IBM Plex Sans",)
#let sans-m  = ("IBM Plex Sans Medm", "IBM Plex Sans")
#let sans-sb = ("IBM Plex Sans SmBld", "IBM Plex Sans")
#let mono    = ("IBM Plex Mono", "IBM Plex Sans")
#let mono-m  = ("IBM Plex Mono Medm", "IBM Plex Sans Medm")
#let mono-sb = ("IBM Plex Mono SmBld", "IBM Plex Sans SmBld")

#let track = 0.12em
#let s-xs = 6.5pt
#let s-sm = 7.5pt
#let body-size = 9pt
#let s-md = 10.5pt
#let s-lg = 13pt
#let s-xl = 16pt
#let s-display = 40pt
#let nb = sym.space.nobreak.narrow

#let caps(body, size: s-xs, fill: c-label, font: mono-m) = text(
  font: font,
  size: size,
  tracking: track,
  fill: fill,
  upper(body),
)

#let lead(body) = text(font: sans-m, fill: c-text, body)

// Maturity / Difficulty pips (1..4)
#let pips(n, total: 3) = box(baseline: 0.08em, {
  for k in range(total) {
    let on = k < n
    box(
      width: 0.56em,
      height: 0.56em,
      radius: 50%,
      fill: if on { c-text } else { none },
      stroke: if on { none } else { 0.6pt + c-line-hi },
    )
    if k < total - 1 { h(0.24em) }
  }
})

// Warm status chip (ok / warn / fault / info / label)
#let status-chip(role, word) = {
  let col = (ok: c-ok, warn: c-warn, fault: c-fault, info: c-info, label: c-label).at(role)
  box(text(font: mono-m, fill: col, tracking: track, size: s-xs)[#box(width: 0.52em, height: 0.52em, fill: col, baseline: -0.05em) #upper(word)])
}

// Instrument readout (tracked caps label above tabular mono value)
#let readout(label, value) = stack(
  spacing: 0.45em,
  caps(label),
  text(font: mono-m, size: body-size, fill: c-text, number-width: "tabular", value),
)

// Crisp inline SVG check & cross icons (zero font-glyph dependency under --ignore-system-fonts)
#let icon-check(col: c-ok, size: 7.5pt) = box(baseline: 0.12em, image(
  bytes("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 12 12\" fill=\"none\"><path d=\"M2 6.4L4.7 9.1L10.2 2.9\" stroke=\"" + col.to-hex() + "\" stroke-width=\"1.9\" stroke-linecap=\"square\"/></svg>"),
  format: "svg",
  width: size,
  height: size,
))

#let icon-cross(col: c-fault, size: 7.5pt) = box(baseline: 0.12em, image(
  bytes("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 12 12\" fill=\"none\"><path d=\"M2.5 2.5L9.5 9.5M9.5 2.5L2.5 9.5\" stroke=\"" + col.to-hex() + "\" stroke-width=\"1.8\" stroke-linecap=\"square\"/></svg>"),
  format: "svg",
  width: size,
  height: size,
))

// Square Pilot Light frame (radius: 0pt)
#let frame(body, inset: 8pt, stroke: 0.6pt + c-line-hi, fill: c-surface, width: 100%) = block(
  width: width,
  stroke: stroke,
  inset: inset,
  fill: fill,
  radius: 0pt,
  body,
)

// Wide breakout block for full-measure visual assembly spreads (expands into left margin)
#let wide-spread(body) = if web { body } else {
  pad(left: -0.90in, body)
}

// Muni vector wordmark rendered directly as inline SVG bytes (stems in ink; optional flame i-dot)
#let muni-wordmark(width: 0.92in, flame-dot: false) = {
  let stem-hex = c-text.to-hex()
  let dot-hex = if flame-dot { c-sel.to-hex() } else { c-text.to-hex() }
  let svg-str = (
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"-60 -60 880 400\" fill=\"none\">",
    "<g stroke=\"" + stem-hex + "\" stroke-width=\"40\" stroke-linecap=\"round\" stroke-linejoin=\"round\" fill=\"none\">",
    "<path d=\"M 20 240 L 20 100 C 20 50, 80 50, 100 50 C 140 50, 160 70, 160 100\"/>",
    "<path d=\"M 160 240 L 160 100\"/>",
    "<path d=\"M 160 100 C 160 50, 220 50, 240 50 C 280 50, 300 70, 300 100 L 300 240 C 300 270, 330 280, 370 280 C 410 280, 440 270, 440 240 L 440 100\"/>",
    "<path d=\"M 440 100 C 440 50, 500 50, 520 50 C 560 50, 600 70, 600 100 L 600 240 C 600 270, 630 280, 670 280 C 710 280, 740 270, 740 240 L 740 100\"/>",
    "</g>",
    "<circle cx=\"740\" cy=\"30\" r=\"28\" fill=\"" + dot-hex + "\"/>",
    "</svg>",
  ).join("")
  image(bytes(svg-str), format: "svg", width: width)
}

// Aside (uses the page's single flame ONLY when use-flame: true)
#let aside(title, body, use-flame: false) = if web {
  html.elem("aside", attrs: (class: "aside"), {
    html.elem("div", attrs: (class: "aside-title"), title)
    body
  })
} else {
  pad(left: 0.2in, right: 0.2in, block(
    width: 100%,
    inset: (left: 11pt, y: 3pt),
    stroke: (left: 0.8pt + (if use-flame { c-sel } else { c-line-hi })),
    above: 1.6em,
    below: 1.6em,
    breakable: false,
    {
      set text(size: s-sm, fill: c-label)
      set par(spacing: 0.9em, leading: 0.65em)
      show strong: set text(fill: c-text)
      block(below: 0.6em, text(
        font: mono-m,
        size: s-xs,
        fill: if use-flame { c-sel } else { c-info },
        tracking: track,
        upper([Note · ] + title),
      ))
      body
    },
  ))
}

// ---- Main Assembly Manual Show Rule -----------------------------------------
#let assembly-manual(
  sku: "PRODUCT",
  title: "Product Name",
  subtitle: "Assembly, Wiring & Commissioning Manual",
  revision: "1.0",
  date: "December 2026",
  doc-type: "Assembly Manual",
  maturity: ("info", "DESIGNED · PRE-FAB VERIFIED"),
  readouts: (),
  cover-art: none,
  safety-gate: (),
  doc-body,
) = {
  set document(
    title: title + " — " + doc-type,
    author: "Municipal Robotics",
  )

  show math.equation: it => if web and it.alt != "in-frame" {
    html.elem("span", attrs: (class: "math"), html.frame(it))
  } else { it }
  show math.equation: set text(font: "New Computer Modern Math", fallback: true)
  show math.equation: it => { show regex("[A-Za-z0-9]"): set text(font: "IBM Plex Sans"); it }

  let left-m = 1.65in
  let right-m = 0.75in
  let calc-hf-out() = {
    let m = page.margin
    let l = if type(m) == dictionary { m.at("left", default: m.at("x", default: 0.75in)) } else { 0.75in }
    calc.max(0in, l - 0.75in)
  }

  set page(
    paper: "us-letter",
    fill: c-bg,
    margin: (left: left-m, right: right-m, top: 0.95in, bottom: 0.9in),
    header-ascent: 0.4in,
    footer-descent: 0.4in,
    numbering: "1",
    header: context {
      if counter(page).get().first() > 1 {
        pad(left: -calc-hf-out(), grid(
          columns: (1fr, auto),
          caps[#sku · #title],
          caps[Municipal Robotics],
        ))
      }
    },
    footer: context {
      if counter(page).get().first() > 1 {
        let p = counter(page).get().first()
        let tot = counter(page).final().first()
        let pstr = if p < 10 { "0" + str(p) } else { str(p) }
        let tstr = if tot < 10 { "0" + str(tot) } else { str(tot) }
        pad(left: -calc-hf-out(), grid(
          columns: (1fr, auto, 1fr),
          caps[Rev #revision · #date],
          text(font: mono-m, size: s-xs, fill: c-label, number-width: "tabular")[#pstr / #tstr],
          align(right, caps[#doc-type]),
        ))
      }
    },
  )

  set text(
    font: sans,
    weight: 400,
    size: body-size,
    fill: c-text,
    fallback: false,
    lang: "en",
    region: "us",
    hyphenate: false,
    number-width: "tabular",
    costs: (runt: 1000%, widow: 200%, orphan: 200%),
  )
  set par(justify: false, leading: 0.78em, spacing: 1.2em, linebreaks: "optimized")

  metadata(brand-map)

  let web-num(pattern) = if web {
    (..n) => html.elem("span", attrs: (class: "sec-num"), numbering(pattern, ..n))
  } else { pattern }
  set heading(numbering: web-num("1.1"))

  show strong: set text(font: sans-sb)
  show link: set text(fill: c-text)
  show link: it => if web or type(it.dest) != str { it } else {
    underline(stroke: 0.5pt + c-label, offset: 2pt, it)
  }

  let numlabel(it) = text(font: mono-m, size: s-xs, fill: c-label, tracking: track, counter(heading).display(it.numbering))

  show heading.where(level: 1): it => if web { it } else {
    block(above: 1.9em, below: 0.85em, sticky: true, width: 100%, {
      if it.numbering != none {
        place(left, dx: -0.90in, dy: 0.28em, box(width: 0.78in, align(right, numlabel(it))))
      }
      text(font: sans-sb, size: s-lg, tracking: -0.01em, fill: c-text, it.body)
    })
  }

  show heading.where(level: 2): it => if web { it } else {
    block(above: 1.4em, below: 0.5em, sticky: true, width: 100%, {
      if it.numbering != none {
        place(left, dx: -0.90in, dy: 0.2em, box(width: 0.78in, align(right, numlabel(it))))
      }
      text(font: sans-m, size: s-md, fill: c-text, it.body)
    })
  }

  show heading.where(level: 3): it => if web { it } else {
    block(above: 1.1em, below: 0.4em, sticky: true, text(font: sans-sb, size: body-size, fill: c-text, it.body))
  }

  show raw: set text(font: mono, size: s-sm)
  show raw.where(block: true): it => frame(inset: 9pt, fill: c-surface, stroke: 0.5pt + c-line-hi, it)

  // Keep numbers bound to units
  let unit-re = "(mm|cm|m|kg|g|N·m|N·s|N|kN|W|kW|Hz|kHz|MHz|ms|s|V|mV|A|mA|Ah|Wh|Ω|kΩ|MΩ|°C|°)\\b"
  show regex("\\d " + unit-re): it => it.text.replace(" ", "\u{a0}")

  // Register-mark square list markers
  set list(
    marker: box(baseline: -0.07em, rect(width: 0.36em, height: 0.36em, fill: c-label, stroke: none)),
    indent: 0em,
    body-indent: 0.8em,
    spacing: 0.85em,
  )
  set enum(
    numbering: n => text(font: mono-m, size: s-sm, fill: c-label, number-width: "tabular", str(n) + "."),
    indent: 0em,
    body-indent: 0.85em,
    spacing: 0.85em,
  )

  // Tables: Muni research-blog grid (hairlines, mono caps header, tabular numbers)
  set table(
    stroke: (x, y) => (
      top: if y == 0 { 0.6pt + c-line-hi } else if y == 1 { 0.6pt + c-line-hi } else { 0.35pt + c-line },
      bottom: 0.6pt + c-line-hi,
    ),
    inset: (x: 6pt, y: 4.5pt),
  )
  show table: set text(font: sans, size: s-sm, number-width: "tabular", hyphenate: false)
  show table: set par(leading: 0.58em, justify: false)
  show table.cell.where(x: 0): it => if it.y == 0 { it } else { set text(font: sans-m, fill: c-text); it }
  show table.cell.where(y: 0): it => {
    set text(font: mono-m, size: s-xs, fill: c-label, tracking: track)
    show strong: s => upper(s.body)
    it
  }

  set figure(placement: none, gap: 0.85em)
  show figure: set block(above: 1.3em, below: 1.3em)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => {
    set par(leading: 0.6em, justify: false)
    set align(left)
    block(width: 100%, text(font: sans, size: s-sm, fill: c-label, hyphenate: false)[
      #caps(if it.kind == table [Table] else [Fig] + nb + it.counter.display(), font: mono-sb, fill: c-text)#h(0.65em)#it.body
    ])
  }

  // ---- COVER PAGE (Research-blog layout + Isometric Blueprint Art + Readouts) ----
  if not web {
    page(margin: (x: 0.75in, top: 0.7in, bottom: 0.68in), header: none, footer: none)[
      #if cover-art != none {
        // Cover art carries the cover page's ONE flame; wordmark stays pure ink.
        place(
          top + left,
          dx: -0.75in,
          dy: -0.7in,
          box(
            width: 8.5in,
            height: 11in,
            clip: true,
            place(center + horizon, dy: 1.25in, cover-art),
          ),
        )
      }
      #set par(leading: 0.48em)
      #grid(
        columns: (auto, 1fr, auto),
        column-gutter: 0.8em,
        align: horizon,
        caps(fill: c-text)[Municipal Robotics · #doc-type],
        line(length: 100%, stroke: 0.5pt + c-line-hi),
        caps[Rev #revision · #date],
      )
      #v(1.4em)
      #muni-wordmark(width: 0.92in, flame-dot: cover-art == none)
      #v(1.0em)
      #move(dx: -0.04 * s-display, text(font: sans-sb, size: s-display, tracking: -0.02em, fill: c-text)[#title])
      #v(0.45em)
      #line(length: 22%, stroke: 2pt + c-label)
      #v(0.6em)
      #text(size: s-lg, fill: c-label)[#subtitle]
      #v(0.75em)
      #status-chip(maturity.at(0), maturity.at(1))

      #v(1fr)

      #if readouts.len() > 0 {
        block(
          width: 100%,
          inset: (top: 10pt, bottom: 2pt),
          stroke: (top: 0.6pt + c-line-hi),
          grid(
            columns: readouts.map(_ => 1fr),
            column-gutter: 12pt,
            ..readouts.map(r => readout(r.at(0), r.at(1))),
          ),
        )
        v(0.55em)
      }
      #grid(
        columns: (1fr, auto),
        caps[Cleveland, Ohio · muni.works],
        caps[SKU · #sku],
      )
    ]
  }

  // ---- PAGE 2: CONTENTS & PRE-ASSEMBLY GATE ---------------------------------
  if not web {
    page(margin: (x: 0.75in, top: 0.95in, bottom: 0.9in))[
      #grid(
        columns: (1.05fr, 0.95fr),
        column-gutter: 0.45in,
        [
          #caps(fill: c-text, size: s-sm)[Contents]
          #v(0.8em)
          #line(length: 100%, stroke: 0.6pt + c-line-hi)
          #v(0.6em)
          #set text(font: sans, weight: 400, size: 8.5pt, number-width: "tabular")
          #set outline.entry(fill: none)
          #show outline.entry: it => {
            let l1 = it.level == 1
            let num = if it.prefix() != none { it.prefix() } else { [] }
            let pg = text(font: mono, size: s-xs, fill: c-label, number-width: "tabular", it.page())
            set text(top-edge: "cap-height", bottom-edge: "baseline")
            block(
              above: if l1 { 1.05em } else { 0.5em },
              below: 0em,
              breakable: false,
              link(
                it.element.location(),
                if l1 {
                  grid(
                    columns: (2.2em, 1fr, 2.2em),
                    align: (left + top, left + top, right + bottom),
                    text(font: mono-m, size: s-xs, fill: c-label, tracking: track, num),
                    text(font: sans-m, size: 9pt, fill: c-text, it.body()),
                    pg,
                  )
                } else {
                  grid(
                    columns: (2.2em, 1.4em, 1fr, 2.2em),
                    align: (left + top, left + top, left + top, right + bottom),
                    [],
                    text(font: mono, size: s-xs, fill: c-label, num),
                    text(size: 8pt, fill: c-label, it.body()),
                    pg,
                  )
                },
              ),
            )
          }
          #outline(title: none, depth: 2)
        ],
        [
          #caps(fill: c-text, size: s-sm)[Before You Begin · Rules of the Bench]
          #v(0.8em)
          #line(length: 100%, stroke: 0.6pt + c-line-hi)
          #v(0.8em)
          #frame(inset: 10pt, fill: c-surface, stroke: 0.6pt + c-line-hi)[
            #stack(
              spacing: 0.85em,
              grid(
                columns: (auto, 1fr),
                column-gutter: 8pt,
                box(width: 7pt, height: 7pt, radius: 50%, fill: c-sel, baseline: 1pt),
                text(size: s-sm, fill: c-text)[*Dry-fit before threadlocker.* Assemble each joint finger-tight, verify full free travel by hand, then apply medium-strength threadlocker (Loctite 243) and torque in a cross pattern.],
              ),
              ..(if safety-gate.len() > 0 {
                safety-gate.map(item => grid(
                  columns: (auto, 1fr),
                  column-gutter: 8pt,
                  rect(width: 6pt, height: 6pt, stroke: 0.7pt + c-info, fill: none),
                  text(size: s-sm, fill: c-label)[#item],
                ))
              } else {
                (
                  grid(
                    columns: (auto, 1fr),
                    column-gutter: 8pt,
                    rect(width: 6pt, height: 6pt, stroke: 0.7pt + c-info, fill: none),
                    text(size: s-sm, fill: c-label)[*Power stays disconnected* until the Commissioning resistance check passes.],
                  ),
                )
              }),
            )
          ]
          #v(1.1em)
          #caps[Visual Conventions]
          #v(0.5em)
          #table(
            columns: (auto, 1fr),
            [*Symbol*], [*Meaning*],
            [#text(font: mono-sb, fill: c-text)[01 · 02]], [Assembly step or callout sequence order],
            [#text(font: mono-m, fill: c-info)[243]], [Apply 1 drop blue medium threadlocker (Loctite 243)],
            [#icon-check() #text(font: mono-m, fill: c-ok)[DO]], [Correct orientation, bend radius, or seating],
            [#icon-cross() #text(font: mono-m, fill: c-fault)[DO NOT]], [Pinch, polarity, or interference hazard],
            [#pips(2)], [Step mechanical complexity (1 = easy, 3 = precision)],
          )
        ],
      )
    ]
  }

  // Color Muni product names in body prose (skip ALL-CAPS part codes like CHUK-ARM)
  show brand-re: it => if web or it.text == upper(it.text) { it } else {
    text(fill: brand-color(it.text), it)
  }

  doc-body
}
