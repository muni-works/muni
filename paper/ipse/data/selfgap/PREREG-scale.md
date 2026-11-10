# Self-gap toy, part 2: scale and precision

Written and committed before any scored run of part 2. Part 1 (`PREREG.md`) found no growth
of the E0 gap with behavior variety for B = 2..7, an 8-dimensional slow latent and at most
8000 steps. This asks whether the effect appears at a scale part 1 did not reach, and tests
the precision clause part 1 left out. Everything not named here is as in part 1: the
MTRSSM, the losses, the statistics, the grouping rule, 30 scoring runs per behavior, the
shuffle and amendment 3.

## What changes

- **Behaviors up to 32.** The world for B behaviors is still a prefix of the world for more.
- **Body size P.** The hidden body state has P dimensions, half gains and half offsets,
  read through max(3, P/2) interoceptive channels. Total interoceptive variance is held
  roughly constant by a 1/sqrt(P/2) scale. P = 2 is exactly part 1's world.
- **Latent size.** slow_dim = P + 6, so the room left over for task state is the same at
  every P. P = 2 gives part 1's 8.
- **Overload** is demand over capacity, (P + 2B) / (P + 6).
- **Precision lambda** multiplies the interoceptive error everywhere it enters the loss:
  the interoceptive channels of the reconstruction and the interoceptive head.
- **One agent, several checkpoints.** An agent is trained once to its longest length and
  scored at each checkpoint, so training-length comparisons are within agent.

## Sweeps (20 seeds each, seeds 2000..2019)

- `overload`: P = 2, B in {2, 4, 8, 16, 32} (overload 0.75x to 8.25x), scored at 4000,
  10 000, 30 000 and 100 000 steps.
- `body`: P in {8, 16}, B in {2, 4, 8, 16, 32}, scored at 4000 and 30 000 steps.
- `precision`: P = 2, B in {2, 4, 7}, lambda in {0.25, 0.5, 1, 2, 4}, 4000 steps.

## Predictions and bar

Intervals are paired bootstraps over seeds, 10 000 resamples.

- **S1, overload.** In `overload` at 100 000 steps, the OLS slope of Delta on ln B has a 95%
  lower bound above 0.
- **S2, late reorganization.** In `overload`, Delta at 100 000 steps minus Delta at 4000
  steps, averaged over cells with B in {8, 16, 32} where both are defined, has a 95% lower
  bound above 0.
- **S3, body size.** In `body` at 30 000 steps, the slope of Delta on ln B has a lower bound
  above 0 for P = 8 or for P = 16, each at 97.5% (two tests).
- **S4, precision.** In `precision`, the slope of Delta on log2 lambda, pooled over B, has a
  95% lower bound above 0.

How each outcome is reported:

- S1 or S3 holds: the variety effect appears at scale. The paper says at which scale, and
  §4's demotion is revised to match.
- Only S2 holds: the gap grows with training, not variety. That is operating time.
- Only S4 holds: precision widens the gap, variety does not.
- None holds: the paper says the effect is absent at every scale this model reached, up to
  8x overload, 16 body dimensions and 100 000 steps.

Also reported, with no bar: the slope at every checkpoint, the share of seeds beating the
shuffle's 99th percentile, the share of cells where Delta is defined, head R^2, and the H4
outcomes.

## Pilot

Seeds 9000+. Used only to time the larger models and check that training converges. It
prints head R^2 and wall time. It does not compute Delta.

## Deviations (append only)
