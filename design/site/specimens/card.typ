// Business card, light stock, front and back.
#import "/design/dist/rhym.typ": *
#let t = rhym-light
#set page(width: 3.5in, height: 2in, margin: 0.22in, fill: t.bg)
#set text(font: rhym-sans, size: rhym-size.body, fill: t.text)
#let mark = read("/design/assets/logos/muni-logo-dark.svg").replace("#ff6600", "#d45500")
#align(left + horizon, image(bytes(mark), width: 1.3in))
#pagebreak()
#place(top + left, text(font: rhym-sans-strong, weight: 600)[Your Name])
#place(top + left, dy: 14pt, text(font: rhym-mono, size: rhym-size.sm, fill: t.label)[what you do])
#place(bottom + left, text(font: rhym-mono, size: rhym-size.sm, fill: t.label)[you\@muni.works #linebreak() muni.works])
