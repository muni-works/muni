// A research page on the dark stock, set only with rhym.typ.
#import "/design/dist/rhym.typ": *
#let t = rhym-dark
#set page(width: 8.5in, height: 11in, margin: (x: 1.85in, top: 1.1in, bottom: 1.05in), fill: t.bg,
  header: grid(columns: (1fr, auto), rhym-caps[How a machine says it is awake], rhym-caps[Municipal Robotics]),
  footer: grid(columns: (1fr, 1fr, 1fr), rhym-caps[Rev 1.0 · December 2026], align(center, rhym-caps[02 / 08]), align(right, rhym-caps[Specimen])))
#set text(font: rhym-sans, size: rhym-size.body, fill: t.text)
#set par(leading: 0.62em + 2pt, spacing: 1.4em)
#v(6pt)
#grid(columns: (24pt, 1fr), text(font: rhym-mono, size: rhym-size.sm, fill: t.label)[#v(3pt)2], text(font: rhym-sans-strong, size: rhym-size.lg, weight: 600)[A light you can read from across the room])
A machine at rest and a machine with no power look the same. That is a problem for the person about to reach into its workspace, and a word on a screen does not help someone who is not at the screen.

So the arm carries one light, at the end that moves. While it is ready, the light breathes. While it is moving, the light holds steady. When something is wrong it turns red and stays red, because a warning that fades in and out can be missed by anyone who looks at the wrong moment.
#v(4pt)
#rhym-caps[Table 1] #h(4pt) #text(size: rhym-size.sm, fill: t.label)[What the light means. Color is never alone: each state has a pattern and a word.]
#v(-4pt)
#set text(size: rhym-size.sm)
#let dot(c) = box(baseline: -0.1em, circle(radius: 2.4pt, fill: c))
#table(columns: (20pt, 1fr, 1fr, 1fr), stroke: (x, y) => if y == 1 { (top: rhym-hairline + t.line-hi) }, inset: (x: 0pt, y: 5pt),
  [], rhym-caps[State], rhym-caps[Pattern], rhym-caps[Word on screen],
  [], [Ready], [breathes, 3.2 s], [ready],
  [], [Moving], [steady], [moving],
  dot(t.warn), [Needs a look], [steady], [needs a look],
  dot(t.fault), [Failed], [steady], [failed])
#set text(size: rhym-size.body)
#v(6pt)
#grid(columns: (24pt, 1fr), text(font: rhym-mono, size: rhym-size.sm, fill: t.label)[#v(1pt)2.1], text(font: rhym-sans-medium, size: rhym-size.md, weight: 500)[Why it breathes])
A blink asks for attention. A breath does not: at about 19 a minute it sits near a resting person’s own pace, so it reads as alive and is easy to ignore.
#v(12pt)
#align(center, box(width: 100%, height: 78pt, {
  let n = 60
  place(bottom, line(length: 100%, stroke: rhym-hairline + t.line-hi))
  for i in range(n) {
    let x = i / (n - 1)
    let v = 0.7 + 0.3 * calc.cos(x * 4 * calc.pi)
    place(bottom + left, dx: x * 98.6%, rect(width: 2.4pt, height: v * 60pt, fill: if i == 30 { rhym-flame } else { t.line-hi }))
  }
}))
#rhym-caps[Fig 1] #h(4pt) #text(size: rhym-size.sm, fill: t.label)[Glow over two breaths. The orange bar is the moment the arm is ready to be told what to do.]

#v(8pt)
#grid(columns: (24pt, 1fr), text(font: rhym-mono, size: rhym-size.sm, fill: t.label)[#v(1pt)2.2], text(font: rhym-sans-medium, size: rhym-size.md, weight: 500)[When it stops])
Three things stop the breath. The arm starts to move, and the light holds. Someone presses the stop, and it turns red. Or the power goes, and it goes dark.

Only the last one is ambiguous, because a dark light and a broken light look alike. So the arm checks its own lamp each time it wakes, and says so in words if the check fails.
