= Experiments
We file each pre-registration in the ipse repository, and a filing is frozen at the
commit that adds it. Later changes are dated entries in that file's deviations section.
@tab-prereg gives the hashes. The repository is `github.com/muni-works/ipse`. It is
private as of this draft, so a reader cannot yet resolve these hashes, and no frozen
snapshot exists on a third-party service. Both are gaps. E3 and the lesion study are
planned and are not pre-registered.

#figure(
  table(
    columns: (0.5fr, 1.5fr, 1.3fr, 1.8fr),
    align: left,
    table.header([*ID*], [*File in* `docs/prereg/`], [*Commit*], [*State*]),
    [E0], [`2026-11-e0-self-probe.md`], [`18267ee5` (PR \#796, 2026-11-06)], [Filed. Amendment 1 at `75282f87` (\#802). Amendments 2 and 3 at `658c4ff6` (\#833) and `00a7f47a` (\#834). Logger at `a4a0bcf9`. First scoring 2027-02-06.],
    [E1], [`2026-11-e1-surprise-vs-detectors.md`], [`18267ee5` (PR \#796)], [Filed. Held-out tapes recorded, none scored. The σ table hash in §10 is not yet appended.],
    [E2], [`2026-11-e2-sleep-ab.md`], [`18267ee5` (PR \#796)], [Filed. Replay arms not merged, so no night has run.],
    [E3], [none], [none], [Planned. Not pre-registered.],
  ),
  caption: [Pre-registrations. Two supporting experiments are filed, one is planned.],
) <tab-prereg>

== E0: the self-probe <sec-e0>
After Jhunjhunwala, Goldfeder and Lipson @emergent_self, we take the self to be the part
of a cognitive process that changes least while skills change around it. A run is one
brainstem lifetime on the robot. A fixed rule labels it with its dominant behavior from
cortex's goal log and medulla's lease holder, in a fixed set (stand, policy walk,
vendor walk, explore, go home, talk, idle). A run with no label covering at least half
its awake time is mixed. No one relabels by hand (E0 §1, §9). _Go home_ means cortex's
goal of returning to a stored home position. For each logged component of organ state,
at run end, we compute the stability $S_c$ defined in §4. Runs before the logger
landed have no organ-state log and do not count (E0 §4). The 35 days on the cover
predate it. Vectors are flattened, so each element is one component.

Components are grouped before any data by the filed table (E0 §3). The self group is
insula's σ table and residual statistics, vestibular biases and gains, body-card
scalars, hypothalamus set points and arousal state, and amygdala thresholds. The task
group is cortex goal state and rule counters, cerebellum paths, hippocampus places, and
memory's named-spot count. Everything else is reported and not tested.

*A limit we state plainly.* We assigned those groups by hand. Jhunjhunwala and colleagues
discover their invariant subnetwork, and we name ours in advance. A pass would show that
our named self group is more stable than our named task group. It would not show that a
self emerged. Amendment 3 therefore adds H4. Clustering on the co-variation of run-end values
finds groups without using our labels, and the most stable group is the discovered core. H4 asks
whether that core beats the behavior shuffle and whether our named self components are enriched
in it (one-sided Fisher exact test, $p < 0.05$). A core that beats the shuffle but is not ours
is reported as that. Today's hand-set self-group constants are excluded (§3 and amendment 2), and
the state that remains is mostly filtered statistics. E0's first scorings can therefore
speak only to the components that vary. They are not evidence about learned representations,
since none exist.

*Hypotheses, as filed.* H1: the median $S_c$ of the self group exceeds that of the task
group. H2: the gap grows with operating time, Spearman $rho > 0$ between month index
and the gap, over at least four monthly windows. H3: a simulated K1 running a constant
behavior, one of stand or policy walk per run, shows a smaller gap than the varied record.

*Blinding.* Under amendment 4 (\#835), the scoring script replaces group names with random
codes until every statistic is computed.

*Two tests, not one.* H1 uses a one-sided permutation over _component group labels_ at
$p < 0.01$. A separate control permutes _behavior labels across runs_ 10 000 times and
recomputes $S_c$, and the observed H1 statistic must exceed that null's 99th percentile.
E0 is supported only if both pass. @fig-e0 draws the second as its line. The first has a
floor: with $n$ tested components and $k$ in one group, the smallest attainable $p$ is
$1 slash binom(n, k)$. Four against four components gives 0.014 and cannot pass, and
five against five gives 0.004. We do not yet know the group sizes, because those depend
on what the logger records and which components survive exclusion. Flattened vector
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
published whatever it shows. Most self-group state today is hand-set, so E0 may stay
inconclusive until learned components exist, and the filing names this risk.

== E1: prediction error versus dedicated detectors <sec-e1>
We test whether surprise catches three fault classes at a false-trip rate no worse than
detectors built for each. @fig-e1e2 (A) shows the fall case.

- *H-fall.* Catch rate at least the fall monitor's (amygdala at \#785, merge `e1140fcd`)
  minus 5 points, at no more false trips per awake hour.
- *H-derate.* A silent actuator derate is flagged before the manual detection time on at
  least two thirds of events, with at most one false derate flag per awake hour.
- *H-drift.* Integrated trunk-velocity surprise over each interval between AprilTag
  sightings correlates with tag-measured drift growth, Spearman $rho >= 0.5$, and flags
  at least 50% of intervals whose drift grows by more than 0.25 m.

E1 is supported if two of the three pass. A catch is an alarm within 0.5 s before to
1.0 s after a labelled event. A false trip is an alarm more than 2 s from any labelled
event. Thresholds are the σ table at filing and the constants in `ipse_intero::surprise`,
not tuned on E1 data. A labeller who does not see surprise output commits event labels
before any scoring run. The held-out set is every tape recorded after the filing.

*Controls.* A shifted-alarm shuffle moves alarm times within each tape by a uniform
random offset, 1000 draws, and the observed catch rate must exceed the 95th percentile.
A persistence control runs the same alarm rules on next-equals-current through the same
σ machinery. Surprise must beat persistence on catch rate at equal or lower false-trip
rate, or the physics model contributes nothing.

*Status.* Sixteen pushes were recorded on 2026-11-07 and labelled in E1 §10 before any
insula run over them, with two void. None has been scored. The development tapes in §4
suggest the fall hypothesis may fail. We also note that the σ tables changed after
filing (\#799, \#800), so E1 must be rescored with the frozen table as its §3 requires.

== E2: sleep helps the next day <sec-e2>
Nights run in blocks of three, one per arm: P replays the day's windows sampled in
proportion to surprise, R replays uniformly random windows, and N does nothing. A
committed script fixes the order in each block from `sha256(block_index || "e2-2026-11")`,
and 20 blocks are assigned before night 1 (@fig-e1e2, B). The arms have the same window
count, update rule and step budget.

No learned network exists, so what a night can update today is the body card's residual
model and the σ statistics (E2 §1, §9). If replay changes nothing measurable, H1 fails
honestly. No learnable parts are added mid-experiment.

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

*Limits.* Ten blocks need at least 30 nights and 20 blocks need 60, and no night has run.
The robot has 35 days with a record in its first 93, so this will be hard to reach by
that date. The test is also small. The filed bar is in σ units of the signal, not in
units of the spread of block differences, and that spread is unknown. We simulated the
pass rule (`data/e2_power.py`). For a true 0.1 difference, power at ten blocks is 8% if
the block difference has standard deviation 1, 28% at 0.25, and 25% with the median
condition included at 0.25. At 0.1 it is 49% with the median condition. The two-day
shift in §4 suggests that block noise could be large. E2 as filed is underpowered for a
small effect. We will measure the spread of block differences on the first blocks, with the sign of
$R - P$ hidden, and file the block count as a dated amendment before 2027-03-01.

== E3: inheritance
A fresh body, a K1 or a G1 in simulation, will boot either with the epigenome or from
scratch. We will measure how long each takes to reach the same competence. E3 is planned
and needs the first learned organ. It has no pre-registration.

== Lesion study <sec-lesion>
We will remove one organ, for example vestibular, on replayed recordings and measure how
much the remaining organs recover and how surprise changes in each organ. This has not
started. Live lesions on a robot with a history are an open question (§6).

#import "../figures/figs.typ": fig-e0, fig-e1e2
#figure(
  fig-e0(),
  caption: [E0 layout, before any data. No point is a measurement. (A) The H1 statistic
  $Delta$, median self-group stability minus median task-group stability. The dashed line
  is the 99th percentile of the behavior-label shuffle. The predictions are the K1 record
  above it and both nulls below it, with the constant-behavior simulation below the K1
  (H3). (B) H2 over monthly windows from the first scoring.],
) <fig-e0>

#figure(
  fig-e1e2(),
  caption: [E1 and E2 layouts, before any data. (A) E1 for falls. The axes carry no scale
  because neither detector has been scored on held-out tapes. (B) E2 blocks and the
  predicted next-day ordering. The rules are in §5.],
) <fig-e1e2>
