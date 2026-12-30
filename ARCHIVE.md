# Archive

Muni began with the BVR, a sidewalk rover for snow removal. The plan has since moved to arms, pairs and humanoids (see the [vision](paper/vision/vision.typ)), and the rover-era code left this repository in October 2026.

| What | Where it is now |
|---|---|
| `bvr/`: rover firmware (bvrd, the `muni` CLI), training, CAD, docs | tag [`archive/bvr-2026-10`](https://github.com/muni-works/muni/tree/archive/bvr-2026-10/bvr) |
| `mcu/`: LED and tool-attachment boards on the rover's CAN bus | tag [`archive/bvr-2026-10`](https://github.com/muni-works/muni/tree/archive/bvr-2026-10/mcu) |
| `depot/`: fleet services and the console | [ecto/depo](https://github.com/ecto/depo) (private), with its history |

A later BVR2 design note, `bvr/docs/plans/2026-02-22-bvr2-gantry-power-washer-design.md`, is at commit `3e10804`.

To get the rover code back:

```bash
git checkout archive/bvr-2026-10 -- bvr mcu
```

## Rover hardware still in this repository

These stay as a record. The rover is not shipping, so don't build, print or order from them.

| What | Where |
|---|---|
| Datasheet and manuals | `paper/bvr0-*`, `paper/bvr1-manual.*`, `paper/manual-bvr1/`, `web/public/docs/bvr0-*` |
| Parts list, rack, drive motors, battery pack, blower | `docs/hardware/bom.md`, `docs/hardware/rover-rack.md`, `docs/hardware/motors.md`, `docs/battery-pack.md`, `docs/blower-*.md` |
| Display models for the website and videos | the rover models in `web/models/` and `web/public/models/` (`bvr*`, `uumotor_*`, `base_tray`, `access_panel`, `drop_fork_kn6104`) |

[`hardware/`](hardware) is not rover hardware. It holds concept mockups for the current vision, and nothing in it has been built.
