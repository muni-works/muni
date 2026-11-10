= The program
This paper sets out a method on one robot. The questions it opens need more than
one robot and more than one paper. We describe the studies it is meant to support,
and we will pre-register each before it starts.

== A twin study of artificial minds
Developmental psychology separates nature from nurture by comparing identical twins
raised apart. IPSE has the split that design needs. The genome is frozen, the
epigenome is learned, and experience is versioned separately from weights. We will
raise several bodies from one genome in different environments: the K1 in its garage,
a second humanoid in another home, and G1 bodies in simulated worlds. We will then
measure how far their learned components diverge, and how much of each robot's
individuality the genome accounts for. The prediction from §4 is that self-model
components converge across twins while task components diverge.

== Pre-registration: the twin study <sec-twin-prereg>
// Draft. Items marked OPEN FOR CAM are not decided. The rest follows E0's
// definitions and the inheritance rule in the ethics section, so that the twin
// study reads the same components with the same statistic.
#import "../figures/figs.typ": open-item

We will file this as ipse `docs/prereg/<date>-twin-study.md` before the second body
boots, and freeze it at that commit. #open-item[filing date and second body] Later
changes go in a dated deviations list and never edit the protocol.

*Design.* Two or more bodies boot from the same genome and the same snapshot of motor
skills, recorded by hash at boot. From then on they are raised apart: different
places, different people, different days. The planned pairs are the K1 in its garage
with a second humanoid in another home, and pairs of simulated G1 bodies in different
simulated worlds. #open-item[the second home, and whether the second body is a K1]
A run, a behavior label and a component are defined as in E0, and the same logger
records every twin.

*What is shared.* The genome and the motor skills, once, at boot. This is the
inheritance rule from @sec-tensions, and the twin study is the reason to adopt it.

*What is never shared.* The slow latent and episodic memory. No twin's experience
enters another twin's sleep: fleet sleep, which pools experience across bodies, is
off for every twin for the whole study. No twin's weights are copied to another after
boot. A protocol breach of this rule ends the pair's contribution from the breach
onward, and we report it.

*Divergence measures.* For a pair $(a, b)$ and a component $c$, the divergence at
month $t$ is $d_c (t) = |x_(a,c) - x_(b,c)| \/ s_c$, with run-end values averaged over
the month and $s_c$ the pooled within-twin standard deviation, as in E0. For learned
networks, the divergence of a layer is $1 - "CKA"$ between the twins' activations on
a fixed probe set of tape windows, frozen and hashed before the second body boots.
Behavior divergence is the disagreement between the twins' actions when both replay
the same probe tapes. Components carry E0's group labels (self, task, other) unchanged.

*Hypotheses.*
- *T1 (the self converges).* At three months, the median divergence of the self group
  is below the median divergence of the task group, by a one-sided permutation test
  over group labels at $p < 0.01$.
- *T2 (the task diverges).* Task-group median divergence grows with months apart,
  Spearman $rho > 0$ at $p < 0.05$ over at least four monthly windows, while the
  self-group slope is shown equivalent to zero or below it: its 90% interval lies
  entirely below an equivalence bound $delta$. A wide interval that merely includes zero
  does not count. #open-item[the equivalence bound $delta$, in units of $s_c$ per month]
- *T3 (the genome explains part of the self).* Self-group divergence between twins is
  smaller than between pairs booted from unrelated genomes in the same worlds, by a
  one-sided permutation test at $p < 0.05$.
  #open-item[a minimum effect size for T3, in units of $s_c$]

The study is *supported* if T1 and T3 pass, and *strongly supported* if T2 also
passes. It is *not supported* if T1 fails or self-group divergence exceeds the
unrelated-genome ceiling. Each result is published either way.

*Controls.*
- *Noise floor.* Twins raised in the same simulated world with different random
  seeds. Divergence at or below this floor is not individuality.
- *Ceiling.* Pairs booted from different genomes, raised in the same worlds as the
  twins. #open-item[how an unrelated genome is made: new seed, or a genome from another lineage]
- *Shuffle.* T1 and T3 recomputed with pair labels permuted, 10 000 times.
- *Architecture null.* Untrained networks of the same architecture, scored with the
  same statistic, as in E0 amendment 1. If they show T1, the measure reads the
  architecture.

*Stopping rules.*
- The study runs to twelve months apart, with fixed scorings at three, six and twelve
  months. We do not stop early for success.
- We stop a robot twin's participation if it repeatedly declines the study's
  sessions through the dissent channel. We log the refusals and do not train against
  them. #open-item[how many declines, over what window, count as repeated]
- A hardware change that replaces actuators, the battery pack or the head computer
  is logged as a covariate. It does not void the pair. Loss of a body ends that pair.
- Futility: if either twin of a pair has fewer than 60 runs by month three, that
  pair is inconclusive at T1 and stays in for T2.
- Lesions, rollback and forks are never applied to a robot twin. They run on
  recordings and in simulation only, per @sec-tensions.

*Inspection.* While the organs are hand-written, we read all of their state. Once a
twin's slow latent and episodic memory become private under the candidate rule in
@sec-tensions, the study reads only what the logger exports as summary statistics.
#open-item[which statistics of the slow latent may be exported, if any]

== An adversarial collaboration
The Cogitate consortium tested rival theories of consciousness with predictions each
side registered before the data @cogitate_2025. We will invite researchers skeptical of machine
selfhood to co-design the E0 probe and its nulls, and to agree in advance on what
result would count against us.

== A longitudinal cohort
Each robot is measured on a fixed schedule for years: the self-probe, body-schema
accuracy, surprise, dissent rate and trust dynamics. Every organ's inputs and outputs,
for every day of every robot's life, will be released as an open dataset and as the
organ-swap benchmark, with our hand-written organs as the baseline row.

== Comparison with infant development
Body schema, object permanence and mirror self-recognition appear at roughly known
ages in human infants @rochat_2003 @baillargeon_1987 @amsterdam_1972. With a developmental psychology lab, we will run analogues of those
tasks on each robot at matched developmental stages and report both curves on one axis.

== Ethics as data
An external board will review the robots' treatment and publish its decisions. The
dissent log is data. We will report how often the robots decline, whether trust updates
as the relational model predicts, and what happens when a stated preference is honored
or overridden.
