= Experiments
Each pre-registration is frozen on its filing date (@tab-prereg) as a timestamped
commit in a public repository. We did not file with an external registry. Later
changes are dated amendments that never edit the original protocol. The
pre-registrations will be released with the code and data.

#figure(
  table(
    columns: (0.5fr, 1fr, 3fr),
    align: left,
    table.header([*ID*], [*Filed*], [*State*]),
    [E0], [2026-11-06], [Amendment 1 on 2026-11-06 and amendments 2 to 4 on 2026-11-09, before any scoring. First scoring 2027-02-06.],
    [E1], [2026-11-06], [Held-out recordings made. None scored.],
    [E2], [2026-11-06], [Power note 2026-11-09. None scored.],
  ),
  caption: [Pre-registrations.],
) <tab-prereg>

== E0: the self-probe <sec-e0>
After Jhunjhunwala, Goldfeder and Lipson @emergent_self, we take the self to be the part
of a cognitive process that changes least while skills change around it. A run is one
period from the start of the robot's processes to their stop, and its recording is the
log of every message in it. A fixed rule labels a run with its dominant behavior from
cortex's goal log and medulla's lease holder, in a fixed set (stand, policy walk,
vendor walk, explore, go home, talk, idle). A run with no label covering at least half
its awake time is mixed. We will file how mixed runs are scored as a dated amendment
before the first scoring. No one relabels by hand. _Go home_ means cortex's
goal of returning to a stored home position. For each logged component of organ state,
at run end, we compute the stability $S_c$ defined in §4. Runs without an organ-state
log do not count, which excludes the robot's first 35 recorded days. Vectors are flattened, so each element is one component.

Components are grouped before any data by the filed table. The self group is
insula's σ table and residual statistics, vestibular biases and gains, body-card
scalars, hypothalamus set points, the arousal state that build step 3 adds, and
amygdala thresholds. Hypothalamus's set points and amygdala's thresholds are constants
today, so the exclusion rule below removes them. The task
group is cortex goal state and rule counters, cerebellum paths, hippocampus places, and
memory's named-spot count. Everything else is reported and not tested.

*Limits.* We assigned those groups by hand. Jhunjhunwala and colleagues
discover their invariant subnetwork, and we name ours in advance. A pass shows that
our named self group is more stable than our named task group. It does not show that a
self emerged. The behavior labels come from cortex's goal log, and cortex's goal state
is in the task group, so part of the task group's drift follows from the labelling and
favors H1. The noise weakness of $S_c$ stated in §4 applies to every component.
Amendment 3 adds H4. Average-linkage clustering on $1 - |rho|$ of run-end values finds
groups without using our labels. The number of groups, from 2 to the smaller of 10 and
half the component count, is the one with the best mean silhouette. The most stable
group is the discovered core. H4 asks whether that core beats the behavior shuffle and
whether our named self components are enriched in it (one-sided Fisher exact test,
$p < 0.05$). A core that beats the shuffle but is not ours is reported as that. Today's
hand-set self-group constants are excluded, and the state that remains is mostly
filtered statistics. E0's first scorings are therefore the hand-written baseline. They
speak only to the components that vary, and they are not evidence about learned
representations, since none exist.

*Hypotheses, as filed.* H1: the median $S_c$ of the self group exceeds that of the task
group. H2: the gap grows with operating time, Spearman $rho > 0$ at $p < 0.05$ between
month index and the gap, over at least four monthly windows. The monthly scorings
repeat this test with no correction. H3: the simulated robot running a constant
behavior, stand in some runs and policy walk in the others, shows a smaller gap than
the varied record.

*Blinding.* Under amendment 4, the scoring script replaces group names with random
codes until every statistic is computed.

*Tests.* H1 uses a one-sided permutation over _component group labels_ at
$p < 0.01$. A separate control permutes _behavior labels across runs_ 10 000 times and
recomputes $S_c$, and the observed H1 statistic must exceed that null's 99th percentile.
E0 is supported only if both pass. @fig-e0 draws the second as its line. The first has a
floor. With $n$ tested components and $k$ in one group, the smallest attainable $p$ is
$1 slash binom(n, k)$. Four against four components gives 0.014 and cannot pass, and
five against five gives 0.004. The group sizes depend
on what the logger records and which components survive exclusion, and each scoring reports them. Flattened vector
elements are also not independent, which makes this test optimistic.

*Exclusions, as filed.* A component is excluded if it has zero variance over all runs,
is present in fewer than 20 runs, or changed log version mid-window. Amendment 2, filed
2026-11-09 before any scoring, also excludes components with zero within-behavior
deviation, for which $D_c$ is undefined, and components only code or configuration can
change. Each scoring names them. Learned state and state updated from data at run time are scored. A run is excluded
only if it is shorter than 60 s awake, has a torn log, or came from a dirty build.
Falls and aborts are not exclusions. Learned activations will be scored by CKA
@kornblith_2019 per layer on a frozen probe set.

*Nulls.* Beyond the shuffle and H3, amendment 1 adds two nulls before any scoring. An
untrained network of the same architecture tests whether stability exists before any
experience. The hand-written organs, scored alone with the same statistic, test whether
our own code already looks like a self. If the hand-written organs pass H1, the paper
reports that, and H2 becomes the claim that carries E0.

*Outcomes.* E0 is supported if H1 passes and the shuffle is beaten, strongly supported
if H2 and H3 also pass, and not supported if H1 fails or the shuffle is not beaten. It
is inconclusive with fewer than 60 robot runs, or fewer than 3 behaviors with 10 runs
each, at the first scoring. First scoring is 2027-02-06 and monthly after that. Each is
published whatever it shows. Most self-group state today is hand-set, and the filing names the risk that E0 stays
inconclusive until learned components exist.

== E1: prediction error versus dedicated detectors <sec-e1>
We test whether surprise catches three fault classes at a false-trip rate no worse than
detectors built for each. @fig-e1e2 (A) shows the fall case.

- *H-fall.* Catch rate at least amygdala's
  minus 5 points, at no more false trips per awake hour.
- *H-derate.* A silent actuator derate is a motor that keeps reporting normally while
  it delivers less torque than commanded. Surprise flags it before the manual detection
  time on at least two thirds of events, with at most one false derate flag per awake
  hour.
- *H-drift.* Trunk-velocity surprise is the difference between the velocity integrated
  by vestibular and the velocity the body card expects for the command. The room
  carries AprilTag markers @olson_2011 at surveyed positions. Surprise integrated over
  each interval between tag sightings correlates with tag-measured drift growth,
  Spearman $rho >= 0.5$, and flags at least 50% of intervals whose drift grows by more
  than 0.25 m.

E1 is supported if two of the three pass. An alarm is any joint alarm of §4, or the
body scalar above 4 for more than 100 ms. A catch is an alarm within 0.5 s before to
1.0 s after a labelled event. A false trip is an alarm more than 2 s from any labelled
event. Thresholds are the σ table at filing and the surprise constants at filing,
not tuned on E1 data. A labeller who does not see surprise output commits event labels
before any scoring run. The held-out set is every recording made after the filing.

*Controls.* A shifted-alarm shuffle moves alarm times within each recording by a uniform
random offset, 1000 draws, and the observed catch rate must exceed the 95th percentile.
A persistence control runs the same alarm rules on next-equals-current through the same
σ machinery. Surprise must beat persistence on catch rate at equal or lower false-trip
rate, or the physics model contributes nothing.

*Data.* Sixteen pushes were recorded and labelled before surprise was computed on
them. Two are void, and three of the remaining fourteen ended in a fall. None has been
scored. The development data in §4 predict that H-fall fails. The σ table changed after
filing, so E1 will be scored with the frozen table, as its protocol requires. H-derate
has no held-out event yet, because both known derates happened before the filing.

== E2: sleep helps the next day <sec-e2>
Nights run in blocks of three, one per arm: P replays the day's windows sampled in
proportion to surprise, R replays uniformly random windows, and N does nothing. A
fixed script sets the order in each block from a hash of the block index,
and 20 blocks are assigned before night 1 (@fig-e1e2, B). The arms have the same window
count, update rule and step budget.

No learned network exists, so what a night can update today is the body card's residual
model and the σ statistics. If replay changes nothing measurable, H1 fails. No
learnable parts are added mid-experiment.

*Outcomes, as filed.* On the first 2 h of awake time after a night: H1 is median
next-day body surprise on matched behaviors, P < R < N, primary. H2 is go-home success,
P ≥ R ≥ N. H3 is falls per awake hour, P ≤ R ≤ N. H2 and H3 are secondary and cannot
rescue a failed H1. To avoid circularity, next-day surprise uses the σ table frozen at
filing.

*Pass rule.* Over at least ten complete blocks, a paired one-sided Wilcoxon signed-rank
test on per-block R − P next-day median surprise gives $p < 0.05$, and the median paired
difference exceeds 0.1 in σ units of the body surprise. E2 is not supported if it misses
after 20 blocks, and inconclusive with fewer than ten complete blocks by 2027-03-01.
A day needs at least 30 min awake, no build change between night and day, and no logged
hardware change.

*Limits.* The pass rule tests P against R only, so it does not test the filed ordering
against N. The arms alternate on one robot with no washout between nights, so an effect
of one night can carry into the next block position, and the hashed order is the only
protection against that. Ten blocks need at least 30 nights and 20 blocks need 60.
The robot has 35 days with a record in its first 93. At that rate ten blocks take 80
days and 20 take 160. The test is also small. The filed bar is in σ units of the signal, not in
units of the spread of block differences, and that spread is unknown. We simulated the
pass rule. For a true 0.1 difference, power at ten blocks is 8% if
the block difference has standard deviation 1, 28% at 0.25, and 25% with the median
condition included at 0.25. At 0.1 it is 49% with the median condition. The two-day
shift in §4 points to large block noise. E2 as filed is underpowered for a
small effect. We will measure the spread of block differences on the first blocks, with the sign of
$R - P$ hidden, and file the block count as a dated amendment before 2027-03-01.

#import "../figures/figs.typ": fig-e0, fig-e1e2
#figure(
  fig-e0(),
  caption: [E0 layout, before any data. No point is a measurement. (A) The H1 statistic
  $Delta$, median self-group stability minus median task-group stability. The dashed line
  is the 99th percentile of the behavior-label shuffle. The predictions are the robot's record
  above it and both nulls below it, with the constant-behavior simulation below the robot
  (H3). (B) H2 over monthly windows from the first scoring.],
) <fig-e0>

#figure(
  fig-e1e2(),
  caption: [E1 and E2 layouts, before any data. (A) E1 for falls. The axes carry no scale
  because neither detector has been scored on held-out recordings. (B) E2 blocks and the
  predicted next-day ordering. The rules are in §5.],
) <fig-e1e2>
