# Product image sets

> **2026-12-17, later:** Cam: "match the lighting in kosm/irys, and use it for everything going forward rather
> than blender". irys renders the live viewer and every still; `render/studio.py` (Blender) is the reference look
> only, and `--match viewer` renders through the viewer's camera for side-by-side checks.

Cam, 2026-12-17: "light on light, dark on dark." One image system for every product in the store,
rendered in Blender from the same baked scenes the live 3D viewer shows.

## Decisions

- **Two baked sets, one per theme.** Dark pictures sit on `#0b0907`, light on `#f3eee4`. Each is lit
  for its background (bounce, shadow and rim are right for the page it sits on). Transparent cut-outs
  only for overlays (configurator, exploded diagrams).
- **Same geometry as the live viewer.** `render/studio.py` decodes `public/scenes/<family>/<size>/`
  (triangle slab, links, joints, colourways, tools) and poses it the way the viewer does. A product
  looks the same in a still and in 3D, and a re-bake updates both.
- **One locked rig, turned with the camera.** Key softbox 50 deg off the lens and 38 deg up, a top
  softbox, two strip rims behind, the room filled in the page colour. A studio turns the product, not
  the lights, so every view is lit the same. Only the theme changes the rig's powers.
- **Cameras by rule.** Angles are measured from the product's heading (an arm: its base yaw), so
  "side" is the reach profile on every arm.

  | shot   | round | up   | lens   | fits        |
  |--------|-------|------|--------|-------------|
  | hero   | -30   | 18   | 85 mm  | product     |
  | front  | 0     | 4    | 135 mm | product     |
  | side   | -90   | 4    | 135 mm | product     |
  | top    | -90   | 89.5 | 135 mm | product     |
  | detail | -15   | 22   | 100 mm | tool end    |

  The product fills 84% of the frame's limiting side, centred on its projected box.
- **Exact page colour at the edge.** The film is transparent; the floor is a shadow catcher whose
  shadow fades out round the base (so there's no horizon); the picture is laid over the page hex in
  sRGB afterwards, the way the browser would.
- **Colour.** AgX, fixed exposure per theme. Brand orange `#ff6a00` on the J7 ring.
- **CAD edges.** A 0.6 mm bevel shader and a little roughness variation on every material.
- **Delivery.** 6:5 at 1800 px for the product stage (and 1:1 tiles, to add), WebP q88; a 16-bit
  RGBA PNG master is kept beside each.

## Shot list per product

1. Hero 3/4 (catalog and stage).
2. Front, side, top.
3. Close-ups: the tool end; ports and sockets where they matter.
4. In use (arm on a bench, gripper holding a part). Not yet scripted.
5. Exploded view for the arm, the tool changer and the battery. Not yet scripted.
6. The family together at true scale. Not yet scripted.

Within a family, the scale rule (one camera distance for all sizes) applies to the family shot; each
product's own shots fill the frame.

## Not decided / not done

- Boards (Nerv, Nogn) and products without a baked scene need their own source (KiCad or CAD export)
  and the PCB lighting recipe: big soft light from above, 10-25 deg tilt so the soldermask doesn't
  mirror the key.
- Tiles at 1:1, srcset sizes (640, 1280, 2048) and AVIF.
- How the page swaps the theme's picture (`<picture>` with `prefers-color-scheme`, or the site's
  theme class).

## Run

```bash
/Applications/Blender.app/Contents/MacOS/Blender -b -P render/studio.py -- \
  public/scenes/lymb/pro out/lymb-pro --samples 128 --width 1800
```
