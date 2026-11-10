# Self-gap model

Tests §4's conjecture that the E0 stability gap grows with behavior variety, on the real
MTRSSM. Each part's pre-statement was committed before that part's scored runs.

| part | pre-statement | data | summary |
|---|---|---|---|
| 1: B 2..7, 0..8000 steps, controls at 4000 | `PREREG.md` | `results.csv` (960 rows) | `summary.txt` |
| 2: B 2..32 to 100k steps, body size, precision | `PREREG-scale.md` | `scale.csv` (1100 rows) | `scale-summary.txt` |
| 3: noshare and unlimited controls at 100k | `PREREG-controls.md` | `controls.csv` (400 rows) | `controls-summary.txt` |

One row per scored checkpoint of a trained agent. Columns are in the source's `HEADER`.

`selfgap.rs` is a copy of ipse `crates/ipse-world/examples/selfgap.rs` at commit b7f99170
(branch `claude/selfgap-toy`, based on origin/main 788eb757; parts 1 and 2 ran at e42528d2
and 7a3e4227). Four part 1 rows re-run from the part 2 source matched exactly.

Reproduce (24 cores: about 10 min, 75 min, 90 min):

    cargo run --release -p ipse-world --example selfgap -- run results.csv
    cargo run --release -p ipse-world --example selfgap -- summary results.csv
    cargo run --release -p ipse-world --example selfgap -- scale scale.csv
    cargo run --release -p ipse-world --example selfgap -- scale-summary scale.csv
    cargo run --release -p ipse-world --example selfgap -- controls controls.csv
    cargo run --release -p ipse-world --example selfgap -- controls-summary scale.csv controls.csv

Result: conjecture not supported.

- Part 1: bar not met. Slope of Delta on ln B at 4000 steps +0.006 [-0.062, +0.076].
- Part 2: S1 and S2 pass (slope at 100k +0.042 [+0.007, +0.074]); S3 body and S4
  precision fail.
- Part 3: C1 and C2 fail, C3 passes. Main minus noshare slope +0.024 [-0.018, +0.060],
  main minus unlimited +0.017 [-0.029, +0.060]. Post hoc, B = 2 left out: main slope
  +0.012 [-0.023, +0.043]. Pooled level at 100k: main +0.062, noshare -0.040,
  unlimited +0.054.
