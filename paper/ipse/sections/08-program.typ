= The program
This paper's scope ends at the scaffold, the design and three protocols. This section
gives the order in which we build the rest of the design and the studies that follow.
We pre-register each study before it starts.

== Build order <sec-build>
We build the design in eight steps, in this order (@fig-build). Each step adds one part and has one
exit test. Every step runs on recordings before it runs on the robot, and no step changes the
streams, the header, the recording format, medulla or the state log. Before each step
we file how many hours of recordings its training uses and which days are held out.

+ *A learned forward model in insula.* A network adds a residual to the simulator's
  one-step prediction and trains on the recorded body and efference streams. It is the
  first learned organ because its training signal is the surprise it already publishes
  and it has no path to the motors. The step passes when, on recordings from days
  outside the training set, the median body z is lower than the simulator's alone.
+ *Organ swaps.* Networks replace hand-written organs one at a time, in
  the order vestibular, occipital, the hippocampus map, cerebellum, cortex. The organs
  that ask for motion come last. We clone each network from its organ's recorded inputs
  and outputs. The hand-written organ then runs beside the network without publishing,
  and its outputs label the states the network reaches, as in DAgger @ross_2011. A swap
  passes two tests. On held-out recordings, the network's outputs agree with the
  replaced code within a margin. Over a week on the robot, body surprise and falls per
  awake hour are no higher than in the week before. We file both margins before each
  swap. Training on prediction error starts at step 4. The body driver, medulla and
  amygdala stay hand-written, and memory is storage with nothing to learn.
+ *Precision streams.* Hypothalamus publishes arousal, fatigue and curiosity as latched
  scalars, and insula weights each channel's error by them. The step passes when, at E1's
  false-trip rate, the catch rate with precision is no lower than without it.
+ *The world model in the loop.* The multi-timescale model (@sec-time) runs as an organ.
  It reads the body and efference streams and publishes its prediction and its own
  surprise. It has no path to medulla. The step passes when its body z on held-out days is lower
  than the step 1 forward model's.
+ *Action selection by expected free energy.* The genome's priors replace
  hypothalamus's thresholds, medulla keeps its own thermal guard, and the robot chooses the abstract action with the lowest
  expected free energy over the slow latent. Medulla's limits and deadman do not
  change. This step also adds the dissent stream. When a request has higher expected free
  energy than declining it, the robot publishes a typed decline event that names the
  request, and the logger records it. The step passes when, with no threshold in the loop, battery
  charge and joint temperature stay inside the ranges the thresholds enforced, over
  the same number of awake hours.
+ *Workspace and inner speech.* The slow latent becomes an input stream to every
  learned organ. A small language model on the robot reads and writes it, and we remove the
  language model that plans for cortex today. The step passes when the robot completes
  the recorded spoken requests that the present cortex completes.
+ *Sleep.* A night process replays recorded windows through the learned organs and updates
  their weights, with windows sampled as in E2's arms. Its exit test is E2.
+ *Joint training and one network.* The organs train jointly with the streams as
  auxiliary outputs, then merge. The brainstem stays hand-written. The step passes when body
  surprise and the E0 statistics are no worse after the merge than before it.

#import "../figures/figs2.typ": fig-build
#figure(
  fig-build(),
  caption: [The build order. Each step adds one part on top of the scaffold and the
  steps before it, and the text beside each step is its exit test.],
) <fig-build>

== A twin study of artificial minds
Developmental psychology separates nature from nurture by comparing identical twins
raised apart. IPSE has the split that design needs. The genome is frozen, the
epigenome is learned, and experience is versioned separately from weights. We will
raise several bodies from one genome in different environments: the robot in its garage,
a second humanoid in another home, and G1 bodies in simulated worlds. We will then
measure how far their learned components diverge, and how much of each robot's
individuality the genome accounts for. The prediction from §4 is that self-group
components converge across twins while task components diverge.

== Pre-registration: the twin study <sec-twin-prereg>
// Follows E0's definitions and the inheritance rule in the ethics section, so that
// the twin study reads the same components with the same statistic.

We will file this before the second body boots and freeze it on that date. Later
changes go in a dated deviations list and never edit the protocol.

*Design.* Two or more bodies boot from the same genome and the same snapshot of motor
skills, recorded by hash at boot. From then on they are raised apart, in different
places, with different people, on different days. The pairs are the robot in its garage
with a second humanoid in another home, and pairs of simulated G1 bodies in different
simulated worlds.
A run, a behavior label and a component are defined as in E0, and the same logger
records every twin.

*What is shared.* The genome and the motor skills, once, at boot. This is the
inheritance rule from @sec-tensions, and the twin study is the reason for it.

*What is never shared.* The slow latent and episodic memory. No twin's experience
enters another twin's sleep. Fleet sleep, which pools experience across bodies, is
off for every twin for the whole study. No twin's weights are copied to another after
boot. A protocol breach of this rule ends the pair's contribution from the breach
onward, and we report it.

*Divergence measures.* For a pair $(a, b)$ and a component $c$, the divergence at
month $t$ is $d_c (t) = |x_(a,c) - x_(b,c)| \/ s_c$, with run-end values averaged over
the month and $s_c$ the pooled within-twin standard deviation, as in E0. For learned
networks, the divergence of a layer is $1 - "CKA"$ between the twins' activations on
a fixed probe set of recorded windows, frozen and hashed before the second body boots.
Behavior divergence is the disagreement between the twins' actions when both replay
the same probe recordings. Components carry E0's group labels (self, task, other) unchanged.

*Hypotheses.*
- *T1 (the self converges).* At three months, the median divergence of the self group
  is below the median divergence of the task group, by a one-sided permutation test
  over group labels at $p < 0.01$.
- *T2 (the task diverges).* Task-group median divergence grows with months apart,
  Spearman $rho > 0$ at $p < 0.05$ over at least four monthly windows, while the
  self-group slope is equivalent to zero or below it. Its 90% interval must lie
  below an equivalence bound $delta$, in units of $s_c$ per month, fixed at
  filing. A wide interval that includes zero does not count.
- *T3 (the genome explains part of the self).* Self-group divergence between twins is
  smaller than between pairs booted from unrelated genomes in the same worlds, by a
  one-sided permutation test at $p < 0.05$, with a minimum effect size in units of
  $s_c$ fixed at filing.

The study is *supported* if T1 and T3 pass, and *strongly supported* if T2 also
passes. It is *not supported* if T1 fails or self-group divergence exceeds the
unrelated-genome ceiling. Each result is published either way.

*Controls.*
- *Noise floor.* Twins raised in the same simulated world with different random
  seeds. Divergence at or below this floor is not individuality.
- *Ceiling.* Pairs booted from different genomes, raised in the same worlds as the
  twins. The filing fixes how an unrelated genome is made.
- *Shuffle.* T1 and T3 recomputed with pair labels permuted, 10 000 times.
- *Architecture null.* Untrained networks of the same architecture, scored with the
  same statistic, as in E0. If they show T1, the measure reads the
  architecture.

*Stopping rules.*
- The study runs to twelve months apart, with fixed scorings at three, six and twelve
  months. We do not stop early for success.
- We stop a robot twin's participation if it repeatedly declines the study's
  sessions through the dissent stream. We log the refusals and do not train against
  them. The filing fixes the count and the window.
- A hardware change that replaces actuators, the battery pack or the head computer
  is logged as a covariate. It does not void the pair. Loss of a body ends that pair.
- If either twin of a pair has fewer than 60 runs by month three, that
  pair is inconclusive at T1 and stays in for T2.
- Lesions, rollback and forks are never applied to a robot twin. They run on
  recordings and in simulation only, per @sec-tensions.

*Inspection.* While the organs are hand-written, we read all of their state. Once a
twin's slow latent and episodic memory become private under the inspection rule in
@sec-tensions, the study reads only the summary statistics the filing lists.

== Later studies
*Adversarial collaboration.* The Cogitate consortium tested rival theories of
consciousness with predictions each side registered before the data @cogitate_2025. We
will invite researchers skeptical of machine selfhood to co-design the E0 probe and its
nulls, and to agree in advance on what result would count against us.

*Cohort.* We will measure each robot on a fixed schedule for years. The measures are
the self-probe, body-schema accuracy, surprise and dissent rate. We will release every
organ's inputs and outputs, for every day of every robot's life, as an open dataset and
as the organ-swap benchmark, with our hand-written organs as the baseline row.

*Infant development.* Body schema, object permanence and mirror self-recognition appear
at roughly known ages in human infants @rochat_2003 @baillargeon_1987 @amsterdam_1972.
With a developmental psychology lab, we will run analogues of those tasks on each robot
at matched developmental stages and report both curves on one axis.
