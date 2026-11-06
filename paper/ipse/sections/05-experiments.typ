= Experiments
We pre-register every gate in the ipse repo before seeing the data, and each gate
cites its commit.

== E0: the self-probe
After Jhunjhunwala, Goldfeder and Lipson @emergent_self, the self is the part of a
cognitive process that changes least while skills change around it. A run is one
brainstem lifetime on the robot, labeled with its dominant behavior from a fixed set
(stand, policy walk, vendor walk, explore, go home, talk, idle). For each logged
component of organ state we compute the stability $S_c$ defined in §4.

We test three pre-registered hypotheses (ipse `docs/prereg/2026-11-e0-self-probe.md`).
H1: components in the self-model group (insula's residual statistics, vestibular
biases, body-card scalars, hypothalamus set points, amygdala thresholds) are more
stable than components in the task group (cortex goals, cerebellum paths, hippocampus
places), by a one-sided permutation test at $p < 0.01$. H2: the gap grows with
operating time. H3: a simulated K1 that runs only one behavior shows a smaller gap.

*Controls.* The pre-registration fixes a shuffle control, recomputing $S_c$ with
behavior labels permuted 10 000 times, and the constant-behavior control in H3. We add
two nulls, to be filed as amendments before the first scoring. An untrained network
of the same architecture tests whether stability exists before any experience. The
hand-written organs, scored with the same statistic, test whether our own code
already looks like a self. If either null passes H1, the measure reads architecture,
not emergence, and we will report that.

First scoring is on 2027-02-06, and monthly after that, published whatever it shows.
Today most self-group state is hand-set and constant, so E0 may stay inconclusive
until learned components exist. The pre-registration names this risk.

== E1: prediction error versus dedicated detectors
On recorded sessions, we compare catch and false-trip rates for falls, actuator
derating and odometry drift. The baselines are the fall monitor, manual derate
detection and drift measured against AprilTags. Pre-registered in ipse
`docs/prereg/2026-11-e1-surprise-vs-detectors.md`. // Result: TBD.

== E2: sleep helps the next day
Nights alternate between three conditions: replay of the most surprising moments,
random replay, and no replay. The next day we measure surprise, go-home success and
falls. Pre-registered in ipse `docs/prereg/2026-11-e2-sleep-ab.md`.
// Result: TBD; needs about two weeks of robot days.

== E3: inheritance
A fresh body, a K1 or a G1 in simulation, boots either with the epigenome or from
scratch. We measure how long each takes to reach the same competence.
// Prereg and result: TBD.

#import "../figures/figs.typ": placeholder
#figure(
  placeholder[E0 self-probe][The probe that reads a behavior-invariant self
  representation while skills change.],
  caption: [Placeholder. The E0 self-probe.],
) <fig-e0>

#figure(
  placeholder[E2 nights][The nights design: days, sleep conditions and the
  control.],
  caption: [Placeholder. The E2 nights design.],
) <fig-e2>
