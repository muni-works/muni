# IPSE: data behind the cover

`days.csv` holds one row per local day (America/New_York) of the K1's life, from
2026-08-05, the day it arrived, through 2026-11-05. The title page draws one growth
ring per row (`figures/figs.typ`, `rings`). No value in it was estimated or filled in.
An empty cell means the measurement does not exist on this machine.

## Columns

| column | meaning | source |
|---|---|---|
| `date` | local day, America/New_York | from the unix time of each boot or trace segment |
| `state` | `trace`, `digest`, `noted` or `none` (see below) | |
| `dist_m` | odometer path that day, metres | trace days: sum of consecutive odometer deltas within each segment, dropping any single delta of 0.5 m or more as a jump; digest days: sum of `distance_m` over the day's boots |
| `gyro_rms` | RMS of the IMU angular rate magnitude over every LowState sample that day, rad/s | traces only |
| `temp_c` | the day's sample-weighted mean of each segment's median hottest-motor case temperature (`LowState.parallel[].temperature`; serial is always 0) | traces only |
| `up_h` | hours of recording that day | digests only (`span_ns`) |
| `falls` | `rt/fall_down` edges that day | digests only (`fall_edges`) |

## Where each day came from

- **`trace`** (7 days): raw hippocampus bus traces, read by `extract/` (a 50-line Rust
  reader over `ipse-deploy`'s `trace.rs` format; build it with `trace.rs` copied beside
  `main.rs`). Segments with the same file name in two folders were counted once; 53
  torn segments were skipped.
  - 2026-08-07, 2026-08-08: `~/Developer/ipse-k1-traces/walk/walk-*.trace` (9 segments of vendor walking).
  - 2026-10-31, 2026-11-02 to 2026-11-05: `ipse-captures/robot-stream-archive-2026-11-06/`
    and the dated session folders `ipse-captures/2026-11-0{4,5,6}-*/` (521 segments).
- **`digest`** (20 days, 2026-08-11 to 2026-10-20): the nightly per-boot digests in
  `ipse-captures/archive-2026-10-20/digest-*.json` (126 boots), written by
  `crates/ipse-deploy/src/night.rs` in the ipse repo. The raw traces behind them live
  on snorlax and are not on this machine, so these days have no IMU or temperature
  and are drawn as plain, smooth rings in the neutral label color.
- **`noted`** (8 days): the memory notes record a robot session but no data file
  survives here. These are drawn as thin dark rings with zero walked distance.
  - 08-05 arrival (`k1-hardware-arrival.md`), 08-06 battery discharge runs
    (`k1-battery-truth.md`), 08-09 first stand on our own policy, on the hoist
    (`k1-first-own-stand.md`), 08-17 hoist limp test (`k1-odometer-type-mismatch.md`),
    10-09 first walk on our own policy (`k1-first-hw-walk.md`), 10-10 plastics-off
    session (`k1-motion-board-recon.md`), 10-21 and 10-22 audio on the robot
    (`broca.md`, `k1-raw-audio-map.md`).
- **`none`** (58 days): no record in any source. The robot may have been off or
  simply unrecorded. These days take a sliver of width and draw no line, so the long
  stretch from 08-27 to 10-07 reads as an empty band.

Totals: 93 days, 35 with a record, 27 with measurements (7 trace, 20 digest; the other 8 are from memory notes only), 470 m of odometer path.

## How the rings are drawn

- Width: 0.07 + 0.30 ln(1 + d/3) for a day with distance d metres; 0.07 for a noted
  day; 0.03 for a day with no record. The sum is scaled to the trunk radius.
- Wobble: a trace day adds a new irregularity with amplitude proportional to its
  `gyro_rms` (clamped below the ring's own width so rings never cross). Its phases are
  fixed per day by a deterministic formula, a rendering choice with no data behind
  it. Later rings keep the low-frequency part of it, as a trunk keeps its old growth.
- Color: label color at 25 °C, orange (`c-sel`) at 50 °C, mixed linearly.
- Bark: one outline just outside the last day, in the same shape.
