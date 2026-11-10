# Self-gap toy

Tests §4's conjecture that the E0 stability gap grows with behavior variety, on the real
MTRSSM. `PREREG.md` was committed (muni 260f233) before any scored run.

- `selfgap.rs`: copy of ipse `crates/ipse-world/examples/selfgap.rs` at commit e42528d2
  (branch `claude/selfgap-toy`, based on origin/main 788eb757).
- `results.csv`: one row per trained agent (960). Columns are in the source's `HEADER`.
- `summary.txt`: the tables, slopes and pre-stated bar, printed by `selfgap summary`.

Reproduce (about 10 minutes on 24 cores, 3.6 CPU-hours):

    cargo run --release -p ipse-world --example selfgap -- run results.csv
    cargo run --release -p ipse-world --example selfgap -- summary results.csv

Result: bar not met. The gap does not grow with variety (slope +0.006, 95% interval
-0.062 to +0.076 at 4000 steps).
