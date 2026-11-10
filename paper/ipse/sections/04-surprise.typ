#import "../figures/figs2.typ": fig-stability
= Prediction error and precision
== Surprise
Medulla publishes an efference copy, a record of what it commanded, a term from
von Holst and Mittelstaedt @von_holst_1950. A one-step forward model, a rigid-body
simulator fitted to the robot, predicts the next joint state. Insula publishes the difference as a typed surprise
stream (@fig-surprise). For the IMU, battery and
temperature, the simulator has no model, so insula uses a persistence or one-step integration
predictor and labels the channel that way. Under a Gaussian observation model with
fixed variance, squared z is the free-energy term for that channel, and it is
available before any world model is learned.

*Definition of z.* For each joint and each of three channels (position, velocity,
torque), $z = (x_"measured" - x_"predicted") slash sigma$, with $sigma$ the per-joint,
per-channel standard deviation of the model's own residuals on six fit walks. A joint's surprise is its largest $|z|$ across channels. The body scalar is
the RMS of that over joints. The fitted parameters come from a sampling-based search
followed by a gradient fit through contact, both on walks. That fit did not beat its
control on held-out walks, so the forward model is known to be imperfect.

*Development data.* We replayed all 39 recordings through insula.
@tab-dev lists the 8 recordings with joint prediction. The rest
ran under the vendor walk, the walking controller the manufacturer ships, which
publishes no joint targets, and insula reports no joint prediction for them. A joint
raises an alarm in three cases. Its motor reports all zeros. It rings, with $|z|$ above
4 for more than 100 ms and raised power in the 10 to 20 Hz band. Or it departs
suddenly, with $|z|$ above 4 for more than 0.26 s. Without labels, joint surprise picks
up the jolt when our policy, the walk policy we trained, takes over a stand. The body z
there is about 20 on each of these recordings, five times the alarm level. It also
picks up the jolt on exit on the one recording that has one (walk 6, z 20.8 at about
15 s). A human catch during a walk does not separate from walking. On the catch walk,
the per-second peak body z from 5 to 9 s is 2.6 to 3.5. On the four clean calibration
walks the same window reads 3.0 to 4.8, and those walks ran at a lower commanded speed.
This predicts that E1's fall hypothesis fails.

We identify two causes. The body stream on these recordings is sampled at 50 Hz. That is
above the Nyquist rate for the left ankle's 10 to 20 Hz ringing, so the ringing is not
aliased, but a 20 ms tick spans 72 to 144 degrees of each cycle and a one-step
predictor cannot follow it. That joint's velocity $sigma$ is 13.1 rad/s when the
predictor compares single samples at 50 Hz. It is 3.70 when velocity is box-averaged
over the tick, 1.54 when the stream runs at 200 Hz, and 1.42 on the motor bus's full
500 Hz traces. Quiet walking also reads a body z of 1.64 to 1.84 instead of 1 when
scored with the $sigma$ table of the fit walks. We attribute that to a shift between
the fit walks and these recordings, which were made two days later. Within a day,
held-out walks score 0.83 and 0.92 on the median body z, and across days 1.35 and 0.63.
None of these recordings counts toward E1, which scores only recordings made after its
filing.

#figure(
  table(
    columns: (1.5fr, 1fr, 1fr, 1.1fr),
    align: left,
    table.header([*Recording*], [*Joint ticks*], [*Alarmed ticks*], [*Median body z*]),
    [walk 1], [629], [6], [0.84],
    [walk 2], [568], [0], [0.92],
    [walk 3], [1221], [13], [0.84],
    [walk 4], [570], [0], [0.95],
    [walk 5], [581], [0], [1.03],
    [walk 6], [584], [10], [0.92],
    [walk 7], [586], [8], [0.93],
    [catch walk], [377], [5], [left out],
  ),
  caption: [Development recordings with joint prediction, all from one day. Median body z is the
  leave-one-walk-out figure on the same day, with the first and last
  second of commanded ticks trimmed.],
) <tab-dev>

== Precision and action selection
Arousal, fatigue and curiosity will be latched scalar streams, added at build step 3
(@sec-build). They will set precision, the weight each prediction error carries. Fujii and Murata set
preference precision by hand to two values on a real robot arm and observed a switch
between exploratory and goal-directed behavior @fujii_murata. They note that the switch
still needs a manually tuned hyperparameter. We take from this only that precision can
change behavior. Our use of the word temperament is our extension. In §3 it is the
priors over preferred interoceptive states together with their precision.

The robot will select actions by expected free energy over the slow latent, using
vector-quantized abstract actions to keep the search tractable @fujii_murata. This is
build step 5 (@sec-build).

== The stability measure
Take any vector of organ state $x$ logged over runs, and split it into components
$x_c$. Each run has one behavior label. For each component, E0 defines cross-behavior
drift $D_c$ as the median over behavior pairs of the absolute distance between
behavior-conditional means, divided by the pooled within-behavior standard deviation.
Stability is $S_c = 1 slash (1 + D_c)$ (@fig-stability). E0 excludes components with
zero variance over all runs, and components with zero within-behavior deviation or
whose value only code or configuration can change, so a hand-set value cannot count as
stable. The measure has one known weakness. A component that is mostly noise has a
large within-behavior deviation, so it scores as stable.

#figure(
  fig-stability(),
  caption: [The stability measure, drawn with invented values. Each dot is the mean of
  one behavior and each bar is the spread within it. On the left the means agree across behaviors, so
  $D_c$ is small and $S_c$ is near 1. On the right the means differ by many
  within-behavior deviations, so $D_c$ is large and $S_c$ is near 0.],
) <fig-stability>

== A conjecture on self-emergence
We write down the intuition behind the title so that it can fail. It is a conjecture
without a proof. We assume that the interoceptive dynamics are shared
across behaviors and that the latent has limited capacity. Both are assumptions.

Let an agent minimize variational free energy over observations $o = (o^"int", o^"ext")$,
where $o^"int"$ is interoception, across a distribution of behaviors $b tilde p(b)$.
Let $x$ be its learned latent state, with components $x_c$ scored as above.

*Conjecture.* An agent that predicts interoception well across behaviors gains from
encoding the body once, in components every behavior reuses. The stability gap between
components that predict interoception and components that predict the task grows with
the diversity of behaviors, measured as the entropy $H(b)$, and with the precision on
interoceptive error.

*Prediction.* With the brain build held fixed, the E0 gap
$Delta = "median" S_"self" - "median" S_"task"$ increases with $H(b)$. $D_c$ needs at
least two behaviors, so $Delta$ is undefined for a robot with only one. We test
the dose response in simulation with two to seven behaviors per month, with the same
logger as the robot, before reading the robot's first scoring.

The conjecture concerns a learned latent. The first scorings of E0 score the state of
hand-written organs, which no objective has shaped, so they give the baseline that
later scorings are compared with.

*Confound.* On a real robot, behavior diversity and
operating time grow together. E0's H2 tests growth with operating time and cannot
separate the two. Only the simulation can, by holding time fixed while varying diversity.

#import "../figures/figs.typ": fig-surprise
#figure(
  fig-surprise(),
  caption: [The surprise loop. Medulla sends a
  command to the body and an efference copy to a one-step forward model. The comparator
  subtracts the prediction from what was sensed, and the difference is the surprise
  stream, which is logged for E0. This loop runs on the robot. Precision, set by arousal,
  fatigue and curiosity, enters at build step 3, and from step 7 surprise chooses what
  sleep replays.],
) <fig-surprise>
