# Self-gap toy: pre-statement

Written and committed before any scored run. Later changes go at the end, dated, and
never edit what is above them. Code: `selfgap.rs`, run against `ipse-world` at ipse
`origin/main` 788eb757.

## Question

§4 of the paper conjectures that the E0 gap Delta = median S_self - median S_task grows
with behavior diversity H(b). The real robot cannot separate diversity from operating
time. This model can.

## Model

The real `ipse_world::Mtrssm`, not a new network. One agent, trained on one episode per
gradient step (T = 48, slow window K = 16, Adam lr 2e-3, reparameterized sampling). Fast
latent 6, deterministic 24, embed 16, slow hidden 24. Behaviors are uniform and iid per
episode, so H(b) = ln B.

Loss: reconstruction of the whole observation from (h, z, s), the MTRSSM KL terms, and two
auxiliary heads that read only (s, window-mean action), as in arm D of
`tests/mtrssm_arms.rs`. The head inputs include the action because the body's forward
model has the efference copy. Each head's loss is its per-channel mean, weight 1.

- Intero head: the 3 interoceptive window means.
- Task head: the 14 exteroceptive window means.

## World (all drawn from the seed, nested in B)

Per run: body theta in R^2 and task context u in R^2, both N(0,1), constant over the run.

- Actions: a_t = l_b + 0.3 sin(0.11 t + phase), l_b a per-behavior load.
- Interoception, 3 channels: A y_t (1 + 0.5 theta_1) + c theta_2 + 0.05 noise, with y a
  first-order filter of a (pole 0.8). A and c are shared by all behaviors.
- Task, 14 channels: W_b (m_b + u) + 0.05 noise, with W_b a random 14x2 orthonormal
  frame per behavior.

The shared part is the dynamics, not the distribution: behaviors load the body
differently, so interoceptive observations differ across behaviors.

## Assumptions, stated so they can be blamed

1. Interoceptive dynamics are shared across behaviors. We built this in.
2. The latent has limited capacity: slow_dim 8, beta_slow 0.01, free bits 0.02. Demand is
   2 + 2B dimensions, so 8 is enough at B = 3 and short from B = 4.
3. Task structure differs by behavior. The *level* of Delta therefore partly reflects the
   generator. Only its dependence on B is a test of the conjecture.
4. A "run" is one evaluation episode of the frozen trained model, with the posterior mean
   of s at the last step as the run-end value. This differs from E0, where state evolves
   between runs. Slow latent dimensions are not comparable between independently trained
   models, so each seed is one agent with many runs, and seeds give the error bars.

## Statistics (E0 §3, amendments 2 and 3)

30 scoring runs per behavior (60 at B = 2, the E0 minimum). Components are the elements of
s. x_{r,c} is the run-end value.

- D_c = median over behavior pairs of |mu_b,c - mu_b',c| / s_c, with s_c the pooled
  within-behavior std. S_c = 1 / (1 + D_c). Components with s_c = 0 or zero variance are
  excluded.
- Grouping, fixed here. On a separate set of 30 runs per behavior, replace s_c with its
  mean and measure the R^2 drop of each head (increase in MSE over target variance),
  r_I and r_T. A component is *other* if max(r_I, r_T) < 0.01, *self* if r_I > r_T, and
  *task* otherwise. No scoring run is used for grouping.
- Delta = median S_self - median S_task. It is undefined if a group is empty; the share of
  undefined cells is reported.
- Shuffle: 10 000 permutations of behavior labels over runs. A seed passes if Delta
  exceeds the 99th percentile.
- H4 exactly per amendment 3: Spearman over runs, average linkage on 1 - |rho|, k in
  2..min(10, n/2) with best mean silhouette, ties to the smaller k, core = cluster of at
  least 3 with highest median S_c, stability against the shuffle p99 with clusters fixed,
  one-sided Fisher enrichment of self in core at p < 0.05, Jaccard reported.

## Experiment

20 seeds per cell. Seeds 1000..1019 are the only ones scored.

- Grid: B in 2..7 crossed with steps in {0, 500, 1000, 2000, 4000, 8000}. Variety at fixed
  steps and steps at fixed variety both come from this grid. Steps = 0 is amendment 1's
  untrained network.
- Controls, at steps = 4000 and B in 2..7:
  - `noshare`: A and c drawn per behavior. No shared interoception.
  - `unlimited`: slow_dim 32, beta_slow 0, free bits 0.
  - shuffled behavior labels: the E0 null, computed from the main-condition runs.

## Prediction and bar

Prediction: in the main condition, Delta rises with ln B at fixed steps.

Slopes are OLS of Delta on ln B over seeds, with 95% intervals from 10 000 paired
bootstrap resamples of seeds. All four must hold at steps = 4000:

- P1: main slope has lower bound > 0.
- P2: (main - noshare) slope has lower bound > 0.
- P3: (main - unlimited) slope has lower bound > 0.
- P4: (main - shuffled-mean) slope has lower bound > 0.

If any fails, the paper says the gap did not grow in this model for that reason, and the
conjecture is demoted. Delta against log2 steps at fixed B (steps >= 500) is reported
alongside as the operating-time arm; no direction is predicted for it. The precision clause
of the conjecture is not tested.

## Pilot

Seeds 9000+, B = 4, used only to check that training converges and to fix bugs. The pilot
prints losses and head R^2. It does not compute Delta. Model settings may change only at the
pilot stage and any change is logged below.

## Deviations (append only)

- 2026-11-09, after the pilot, before the scored run: no setting changed. The pilot
  printed head R^2 of about 0.9 for interoception and 0.5 for the task at B = 4. Scored
  run: ipse e42528d2, one run, result in `summary.txt`.
