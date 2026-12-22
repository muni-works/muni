# Configurator: design (2026-12-16)

Cam: "make the configurator epic - better than apple". Chosen direction: **live 3D + build your setup**,
shipped as a ladder. First release stops at **rung 1**; a tracer spike runs alongside to decide rungs 3-4.

## Decisions (Cam, 2026-12-16)

- Tool prices locked: Gryp $399, Gryp Mini $299, Knub $49 for a spare or another size.
- One Knub, sized to the arm, ships in the box with every Lymb (also rose @ d9276b0).
- Gryp preorders ship with the arm, 6-8 weeks after purchase. Gryp Mini is priced, not orderable until drawn.
- Nerv is an optional add-on; Lymb's box has no controller or power supply.
- 3D engine: vcad's WebGPU path tracer with baked scenes, not three.js and not frames only.
- Every configurable product gets the configurator, Rose included (try-on only until priced).

## The ladder

| Rung | What ships | Engine work |
|---|---|---|
| 1 | Setup builder with photoreal stills: steps from data, fit rules, payload gauge, one multi-item checkout, batch slot per item, share link | none |
| 2 | Photoreal 360° turntables per size × color (also the permanent no-WebGPU fallback) | none (vcad `render_sequence`) |
| 3 | Live 3D in one pose: orbit, live colors, draft while dragging, settles when still | bake + viewer package |
| 4 | Joint sweeps on tap; tools snap onto the chuk | tracer instance transforms (unknown) |
| 5 | Rose configurator, dance loop, reach ring, share cards | builds on 4 |

## Rung 1 in detail

**Data.** A family's YAML gains a `configure:` block. The page, the checkout and (later) the stage read it.

```yaml
configure:
  steps:
    - { id: size,   pick: one,  from: family }
    - { id: color,  pick: one,  from: colorways }
    - { id: end,    pick: one,  from: [knub, gryp, gryp-mini], default: knub }
    - { id: brain,  pick: one,  from: [nerv, none], default: nerv, recommend: nerv }  # nogn tiers join once priced
    - { id: extras, pick: many, from: [knub] }
```

- Add-ons carry `fits: [sku, ...]`, and the engine offers only what fits: Gryp fits Lymb Pro and Max;
  Gryp Mini fits Lymb Mini. A part that doesn't fit is shown dimmed with the one that does.
- Readouts are sourced claims, never computed in the browser: payload left comes from the tool's
  `left_<size>_kg` spec, already quoted from rose. A pick with no sourced figure shows none.
- A product with one option and nothing to add keeps the plain buy box.
- **Brain step on Lymb: push Nerv hard** (Cam, 2026-12-16: "we should strongly encourage it in the
  configurator"). Nerv ($249, locked) is preselected and marked Recommended, with one line on why:
  hardware e-stop input, a watchdog that cuts motor power, regen braking, gentle power-on, and teleop
  built in, all as designed (Nerv isn't safety-rated, and the page says so). It stays optional because a
  Lymb can replace a Rose limb, which already has its controller. The opt-out reads plainly: "Skip Nerv
  if this arm replaces a Rose limb or you have your own controller." Choosing None opens a short
  "you'll need" list, sourced from rose arm/V10.9.md @ 3633044 ("In the box, and what you need to run
  it", kind derived): USB-to-CAN at 1 Mbit/s; a 48 V, 600 W supply; a supply that sinks current or a
  3-10 Ω, 50 W+ bleed resistor; a hardware e-stop that cuts the 48 V; your own controller software.
  Plus: without Nerv there's no hardware watchdog, and a software stop is not a safety stop.

**Page.** The stage on the left shows the vcad still for the current pick (size × color × end). The
steps rail sits on the right, or in a bottom sheet on phones. Review shows what's in the box, the
line items, the total due today, ships 6-8 weeks after you order, and a batch slot per item. Preorder
goes to one Stripe Checkout. Pay by invoice or PO sits below it, with the same line items.

**Share.** `?size=lymb-pro&color=white&end=gryp&brain=none` restores the setup.

**Checkout.** `/api/checkout` takes several `item` fields (sku, colorway, quantity). The Worker
re-checks each sku against `buyable()` and the fit rules, rebuilds prices from the product JSON (never
from the form), and sends one Checkout Session with one line item per sku. Gryp Mini and anything
in design are refused. `/api/quote` takes the same items.

**Stills.** Rendered once per size × color × end with `vcad-render --photoreal`, from the rose CAD at
the commit the product's sources cite. Every still is labelled a render.

## Change of plan (Cam, 2026-12-16, later): straight to 3D

"lets go straight to 3d, kill the stills." Composite stills and rung 2 turntables are dropped. The stage
goes live as soon as the viewer and scenes exist; pictures remain the fallback where WebGPU is missing.

- The page looks for `public/viewer/viewer.js` and `public/scenes/<family>/<size>/scene.json` at build
  time. With both, it loads the viewer after first paint, and swaps the picture for the canvas on the
  first settled frame.
- Contract with the viewer: `supported()`, `createViewer(canvas, { scene, orbit })`, then `loadScene`,
  `setColorway`, `setTool`, `resize`, `on("settled" | "error")`. `setJoint` exists for rung 4.
- Size changes the scene, color sets the colorway, the End step sets the tool (and later steps keep it
  on). Options with no 3D (Nerv, Nogn) still show their picture.
- Built in vcad (PR to come); nothing measured on a phone yet.

## Rungs 3-4: the tracer

- Bake each product into rigid links (base, J1-J6, chuk) holding the surface array and flattened BVH
  that `vcad-kernel-raytrace` already uploads. The scene file lists links, joint axes, modelled ranges,
  materials per colorway, and add-on mount frames.
- Ship `@vcad/viewer`: the WGSL tracer and a small loader, no kernel WASM. Scenes are static files,
  1-3 MB each, lazy-loaded over the still.
- Runtime: quarter-res, 1 sample per pixel while dragging; accumulate to ~64 when still. Capped on
  phones; paused off screen.
- **Spike first (2 days, vcad repo):** do instance transforms over a top-level BVH work in the tracer,
  and what frame time does a Lymb get on a mid-range phone?

## Risks

- Tracer instance transforms may be real work (gates rung 4).
- No denoiser yet: stills are noisy until they settle.
- Phones heat up on long sessions.
- A design change means re-rendering stills and re-baking scenes: run both in rose's CI on CAD changes.
- Selling Gryp with the arm adds a second item to every arm's 6-8 week promise.
