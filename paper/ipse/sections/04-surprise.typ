= Prediction error and precision
== Surprise
Medulla publishes an efference copy, a record of what it commanded. A one-step
forward model, initially the phyz simulator, predicts the next interoceptive and
exteroceptive observation. The difference from what was sensed is published as a
typed surprise stream for each organ. Surprise is the simplest form of the
free-energy signal, and it is available before any world model is learned.
Insula, the first organ that computes it, is merged (ipse \#797).

== Precision as global modulators
Arousal, fatigue and curiosity are latched scalar streams. They set precision, the
weight each prediction error carries. Fujii and Murata showed on a real robot that
preference precision trades exploration against goal-seeking @fujii_murata, which
makes it the temperament parameter. // TBD: not built.

== Toward expected free energy
The robot will select actions by expected free energy over the slow latent, using
vector-quantized abstract actions to keep the search tractable @fujii_murata.
// Phase 2.

== A conjecture on self-emergence
We state the claim behind the title as a conjecture, so that it can fail.

Let an agent minimize variational free energy over observations $o = (o^"int", o^"ext")$,
where $o^"int"$ is interoception, across a distribution of behaviors $b tilde p(b)$.
Let $z$ be its learned latent state, and split $z$ into components $z_c$.
For each component, define cross-behavior drift $D_c$ as the median distance between
its behavior-conditional means, scaled by its within-behavior spread, and stability
$S_c = 1 slash (1 + D_c)$, as pre-registered for E0.

*Conjecture.* The interoceptive dynamics of the body are shared by every behavior,
while the task dynamics are not. An agent that predicts interoception well across
behaviors therefore gains from encoding the body once, in components that every
behavior reuses. The stability gap between components that predict interoception and
components that predict the task grows with the diversity of behaviors, measured as
the entropy $H(b)$, and with the precision on interoceptive error.

*Prediction.* With the brain build held fixed, the E0 gap
$Delta = "median" S_"self" - "median" S_"task"$ increases monotonically with $H(b)$.
A robot that only stands has $Delta approx 0$. We test the dose response in
simulation by varying the number of behaviors per month from one to seven, with the
same logger as the robot, before reading the robot's first scoring.
// Not yet formalized as a theorem. The assumptions (shared interoceptive dynamics,
// capacity limits on z) need stating precisely; a theorist's pass is wanted.

#import "../figures/figs.typ": fig-surprise
#figure(
  fig-surprise(),
  caption: [The surprise loop. Medulla sends a command to the body and an efference copy
  to a one-step forward model, at first the phyz simulator. The comparator subtracts the
  prediction from what was sensed, and the difference is the surprise stream, one for
  each organ. Precision, set by arousal, fatigue and curiosity, weights each error.
  Surprise drives attention, chooses what sleep replays, and is the signal E0 reads.],
) <fig-surprise>
