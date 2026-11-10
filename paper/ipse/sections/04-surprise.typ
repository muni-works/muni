= Prediction error and precision
== Surprise
Medulla publishes an efference copy, a record of what it commanded, a term from von
Holst and Mittelstaedt @von_holst_1950. A one-step forward model, the fitted phyz K1,
predicts the next joint state. Insula publishes the difference as a typed surprise
stream (@fig-surprise). For the IMU, battery and
temperature, phyz has no model, so insula uses a persistence or one-step integration
predictor and labels the channel that way. Surprise is the simplest form of the
free-energy signal, and it is available before any world model is learned.

*Definition of z.* For each joint and each of three channels (position, velocity,
torque), $z = (x_"measured" - x_"predicted") slash sigma$, with $sigma$ the per-joint,
per-channel standard deviation of the model's own residuals on six fit walks recorded
2026-11-03. A joint's surprise is its largest $|z|$ across channels. The body scalar is
the RMS of that over joints. The fitted parameters come from a CEM and contact-adjoint
fit on walks. That fit did not beat its control on held-out walks,
so the forward model is known to be imperfect.

*Development data, not a result.* We replayed all 39 recorded tapes through insula.
@tab-dev lists the 8 tapes with joint prediction. The rest
ran under the vendor walk, which publishes no joint targets, and insula reports no
joint prediction for them. Without labels, joint surprise picks up the jolt when our
policy takes over a stand, at body z about 20 on each of these tapes, and the jolt on
exit on the one tape that has one (calib-vx010-d, z 20.8 at about 15 s). A human catch
during a walk does not separate from walking. On the one catch tape, calib-vx020, the
per-second peak body z from 5 to 9 s is 2.6 to 3.5. On the four clean calibration walks
the same window reads 3.0 to 4.8, and those walks ran at a lower commanded speed, so
even this comparison is loose. This is a negative pilot for E1. We report it because
it lowers our expectations for the fall hypothesis.

Two causes are likely. The body stream on these tapes is sampled at 50 Hz. That is
above the Nyquist rate for the left ankle's 10 to 20 Hz ringing, so the ringing is not
aliased, but a 20 ms tick spans 72 to 144 degrees of each cycle and a one-step
predictor cannot follow it. Box-averaging velocity over the tick cut that joint's
velocity $sigma$ from 13.1 to 3.70 rad/s at 50 Hz.
At 500 Hz it is 1.42. Quiet walking also reads a body z of 1.6 to 1.8 instead of 1. We
attribute that to a shift between the fit walks (2026-11-03) and these tapes
(2026-11-05): within a day, held-out walks score 0.83 and 0.92 on the median body z,
and across days 1.35. None of these tapes counts
toward E1, which scores only recordings made after its filing.

#figure(
  table(
    columns: (1.5fr, 1fr, 1fr, 1.1fr),
    align: left,
    table.header([*Tape*], [*Joint ticks*], [*Alarmed ticks*], [*Median body z*]),
    [F-ladder], [629], [6], [0.84],
    [straight], [568], [0], [0.92],
    [calib-vx010], [1221], [13], [0.84],
    [calib-vx010-b], [570], [0], [0.95],
    [calib-vx010-c], [581], [0], [1.03],
    [calib-vx010-d], [584], [10], [0.92],
    [turn-wz030], [586], [8], [0.93],
    [calib-vx020 (catch)], [377], [5], [left out],
  ),
  caption: [Development tapes with joint prediction, all from 2026-11-05. Median body z is the
  leave-one-walk-out figure on the same day, with the first and last
  second of commanded ticks trimmed. Our session notes count 9 of 39 tapes under our policy. The replay log shows
  8 with joint prediction, and we use the log.],
) <tab-dev>

== Precision as global modulators
Arousal, fatigue and curiosity will be latched scalar streams. They will set precision,
the weight each prediction error carries. None of them exists yet. Fujii and Murata set
preference precision by hand to two values on a real robot arm and observed a switch
between exploratory and goal-directed behavior @fujii_murata. They note that the switch
still needs a manually tuned hyperparameter. We take from this only that precision can
change behavior. Our own use of the word temperament is our extension: in §3 it is the
priors over preferred interoceptive states together with their precision.

== Toward expected free energy
The robot will select actions by expected free energy over the slow latent, using
vector-quantized abstract actions to keep the search tractable @fujii_murata.

== A conjecture on self-emergence, tested in a toy and not supported
The intuition behind the title is that an agent which predicts its body across many
behaviors gains from encoding the body once, in components every behavior reuses. We
wrote it down so that it could fail, and then tested it.

Let an agent minimize variational free energy over observations $o = (o^"int", o^"ext")$,
where $o^"int"$ is interoception, across a distribution of behaviors $b tilde p(b)$.
Let $z$ be its learned latent state, and split $z$ into components $z_c$. For each
component, E0 defines cross-behavior drift $D_c$ as the median over behavior pairs of
the absolute distance between behavior-conditional means, divided by the pooled
within-behavior standard deviation. Stability is $S_c = 1 slash (1 + D_c)$. E0 excludes
components with zero variance over all runs, and components with zero within-behavior
deviation or whose value only code or configuration can change, so a hand-set
value cannot count as stable. The gap is $Delta = "median" S_"self" - "median" S_"task"$.
$D_c$ needs at least two behaviors, so $Delta$ is undefined for a robot with only one.

*Conjecture.* The gap between components that predict interoception and components
that predict the task grows with the diversity of behaviors, measured as the entropy
$H(b)$, and with the precision on interoceptive error. On the robot, diversity and
operating time grow together, so E0's H2 cannot tell them apart. A model can. We wrote
down its assumptions, its prediction and its pass bar before any scored run, and ran
the scored grid once.

*Model.* The agent is the world model of §3, trained on one synthetic episode per step.
Each run draws a hidden body state $theta$ and a task context $u$. Interoception (3
channels) is a fixed linear plant driven by the action, scaled by $theta$. The plant is
shared by all behaviors, but each behavior loads it differently, so interoceptive
readings still differ by behavior. Task observations (14 channels) are $u$ seen through
a frame specific to each behavior. Two heads read only the slow latent $s$ and the
window's mean action: one predicts interoception, the other the task. The latent is
limited to 8 dimensions under a KL penalty, against a demand of $2 + 2B$ for $B$
behaviors. A run is one episode of the frozen model, and its run-end value is the
posterior mean of $s$. A dimension is self or task by which head loses more $R^2$ when
it is set to its mean, measured on runs not used for scoring. We then compute $S_c$,
$Delta$, the 10 000-permutation behavior shuffle and E0's discovered-core test as E0
defines them, with 30 runs per behavior. The grid crosses $B = 2$ to 7 with 0 to 8000
training steps, 20 seeds per cell. At 4000 steps there are two controls: no shared
interoception (a separate plant per behavior) and unlimited capacity (32 dimensions, no
KL penalty).

*Result.* The gap does not grow with variety. At 4000 steps, the slope of $Delta$ on
$ln B$ is $+0.006$ (95% bootstrap interval $-0.062$ to $+0.076$). None of the four
pre-stated tests passes: the slope alone, or its excess over no sharing, unlimited
capacity or the shuffle (@fig-selfgap). The slope is indistinguishable from zero at every
training length from 500 to 8000 steps, and so is $Delta$ against $log_2$ steps at every
$B$. Sharing does change the level. Pooled over $B$, $Delta$ is $+0.054$ with a shared
plant and $-0.018$ without, and with a shared plant 31 of 120 seeds beat the shuffle's 99th
percentile, against 10 of 120 without. Unlimited capacity gives the same level, $+0.059$, so in
this model the effect comes from shared dynamics, not from the bottleneck. The
discovered-core test found no core above the shuffle in any of 960 agents. The self
group was also small, one or two of eight dimensions on average, so its median $S$ is noisy.

*What we conclude.* We demote the claim. In the one model we built, the self components
are a little more stable when the body is shared, but the advantage does not grow with the number of
behaviors, and capacity pressure does not create it. This is one synthetic world, one
grouping rule and one architecture. It does not show that the robot will behave the same way.
It does remove the reason we had to expect E0's H2 to rise with behavior diversity, so a
rise on the robot would need another explanation, operating time among them.

#import "../figures/figs.typ": fig-selfgap
#figure(
  fig-selfgap(),
  caption: [The self-gap toy at 4000 training steps. $Delta$, median self stability minus
  median task stability, against the number of behaviors, mean and standard error over
  the seeds where $Delta$ is defined (14 to 19 of 20). The pre-stated prediction was a
  rising main series and flatter controls. It is not met.],
) <fig-selfgap>

#import "../figures/figs.typ": fig-surprise
#figure(
  fig-surprise(),
  caption: [The surprise loop. The command, efference copy, forward model and comparator
  exist. Precision, set by arousal, fatigue and curiosity, is planned. Medulla sends a
  command to the body and an efference copy to a one-step forward model. The comparator
  subtracts the prediction from what was sensed, and the difference is the surprise
  stream. In the planned system surprise drives attention, chooses what sleep replays,
  and is logged for E0.],
) <fig-surprise>
