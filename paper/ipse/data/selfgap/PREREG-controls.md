# Self-gap toy, part 3: controls for the part 2 pass

Written after reading part 2's result and before any part 3 run. Part 2's S1 passed: in
the `overload` sweep at 100 000 steps the slope of Delta on ln B is +0.042 (95% interval
+0.007 to +0.074). S2 also passed, S3 and S4 failed. Part 2 ran no control at that
training length, so the pass cannot yet be attributed to shared interoception or to the
capacity limit. Part 1's bar required both. This adds them.

## Runs

Same world seeds as part 2's `overload` sweep (2000..2019), so each control agent is paired
with a main agent on the same world, initial weights and training stream. P = 2,
B in {2, 4, 8, 16, 32}, scored at 4000 and 100 000 steps.

- `noshare`: a separate interoceptive plant per behavior.
- `unlimited`: 32 slow dimensions, no KL penalty on the slow latent.

## Bar, at 100 000 steps

Paired bootstrap over seeds, 10 000 resamples, 95%. Slopes are Delta on ln B.

- C1: (main - noshare) slope has a lower bound above 0.
- C2: (main - unlimited) slope has a lower bound above 0.
- C3: (main - shuffled-mean) slope has a lower bound above 0.

How each outcome is reported:

- C1 fails: the slope that appears with long training does not need a shared body. The
  paper says the conjecture's mechanism is not supported, whatever S1 showed.
- C1 passes, C2 fails: sharing matters, the bottleneck does not.
- All pass: the conjecture holds in this model at this scale. The paper says so, with the
  scale and the size of the effect.

## Post hoc, labelled as such in any report

Chosen after seeing part 2: the main slope with B = 2 left out. At 100 000 steps the B = 2
cell is the only negative one and its interoceptive head R^2 fell to 0.35, so part of the
slope may be that one cell.

## Deviations and result (append only)

- 2026-11-10: no setting changed. One scored run at ipse b7f99170, result in
  `controls-summary.txt`. C1 FAIL, C2 FAIL, C3 PASS. Reported under the first outcome
  rule: the mechanism is not supported.
