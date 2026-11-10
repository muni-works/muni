#import "../figures/figs.typ": fig-lifeform, fig-organs, fig-pillars
= Architecture
@fig-lifeform shows the design we are aiming at. Most of it does not exist yet.
@tab-status separates what is built from what is planned, as of ipse main at commit
`ae382460` (2026-11-07). In this section the present tense describes the built parts
and the future tense describes the rest.

#figure(
  table(
    columns: (1.55fr, 0.78fr, 2.4fr),
    align: left,
    table.header([*Part*], [*Status*], [*Evidence or note*]),
    [Typed latched bus], [Built], [Stage 1 of `docs/architecture.md`, \#753 to \#793.],
    [Medulla door, deadman], [Built, on robot], [Ran in the 2026-11-07 sessions recorded in E1 §10.],
    [Insula surprise stream], [Built, on robot], [Ran on the K1 on 2026-11-07 (E1 §10). Scored so far only on development tapes.],
    [Eight other step organs], [Built], [Binaries call the step runtime. Exercised in the stack test and on tape.],
    [Hypothalamus], [Built, on robot], [Hand-written. Outside the step runtime.],
    [Body interface], [Built], [Real K1, phyz simulator, tape, and a _simulated_ G1. There is no physical G1.],
    [Organ-state logger], [Built], [`ORGAN_STATE_VERSION = 1`, commit `a4a0bcf9`.],
    [Walk policy], [Built, on robot], [Learned by reinforcement. It is a controller, not a learned organ.],
    [Sleep on step organs], [Planned], [Dream replays bodies. It does not yet drive the step organs. E2's arms are not merged.],
    [MTRSSM], [Replay only], [`ipse-world` library and offline studies. Not in the robot stack.],
    [Learned organs], [Planned], [None exist. Every organ is hand-written.],
    [Precision modulators], [Planned], [No arousal, fatigue or curiosity stream exists.],
    [Expected free energy], [Planned], [No action selection uses it.],
    [Workspace, inner speech], [Planned], [Today's cortex calls a language model as a planner for requests its rules cannot parse. The design below removes that role.],
    [Relational model, dissent], [Planned], [No per-person trust state or dissent channel exists.],
    [E0, E1, E2], [Filed], [@tab-prereg. None scored.],
    [E3, lesion study, release], [Planned], [No pre-registration. Not started.],
  ),
  caption: [What is built, replayed only, or planned, as of ipse main `ae382460`.],
) <tab-status>

#figure(
  fig-lifeform(),
  caption: [The planned lifeform. Only the body, the medulla and deadman, and the recording
  of surprise exist today. The genome holds what the robot would be born with: frozen
  reflexes, priors over preferred interoceptive states, and the body plan. The epigenome
  would hold the learned networks. Both act through the body, whose current limits and
  compliance bound every action, and every action passes the brainstem, which no learned
  organ can override. Development would climb from babbling to picking things up, life
  would produce surprise, arousal and curiosity, and each night sleep would replay the
  day's surprises and rewrite the epigenome. Offspring would inherit the genome and motor
  skills. Under the candidate rule in @sec-tensions they would never inherit the slow
  latent or episodic memory.],
) <fig-lifeform>

== The developmental scaffold
An _organ_ is one process in the brain, named after the brain region it loosely plays
the part of. Today ten organs are hand-written as step functions: vestibular (state
estimation from the IMU and joints), occipital (vision), memory, the hippocampus map,
cortex (goals), cerebellum (paths and motion requests), amygdala (the fall monitor),
insula (surprise, §4), the body card (a running estimate of body parameters such as
turn drift and yaw gain) and the medulla door. The medulla door is the one path to the
motors. It holds the _deadman_, a watchdog that stops motion if its controller goes
quiet, and the _lease_, the grant that says which organ may command motion. Hypothalamus,
which reads temperature and battery and can end a walk, is also hand-written and is the
one organ still outside the step runtime.

Each step organ is a pure step that maps its state and timestamped inputs to outputs
and a new state. The organs talk on a typed bus. _Latched_ means a late subscriber gets
the newest message on connect. One body interface sits behind the bus. A _tape_ is a
recording of a session's bus traffic, which the same organ code can replay
deterministically. Phyz is our differentiable physics simulator. The scaffold lets the
robot live and record before anything is learned. The recorded inputs and outputs are
intended as data for the networks that would replace the organs (@fig-organs). Copying
an organ from its logs only initializes its network, because a policy learned from logged
data drifts away from the data once it acts on the world @ross_2011. Each network then
trains on surprise while it runs.

#figure(
  fig-organs(),
  caption: [From the scaffold to learned organs. The top row exists. The bottom row is
  planned. The typed latched bus stays the interface throughout, so a learned organ would
  read and write the same streams as the code it replaces. The brainstem is never learned.],
) <fig-organs>

== Interoception
Battery, joint temperature, motor current and the IMU are first-class observations on
the bus. In the planned system, drives are predictions about preferred interoceptive
states, so the system would have no drive module @pezzulo_2015.

== Timescales
A multi-timescale world model (MTRSSM), a stack of recurrent state-space models
@hafner_rssm_2019 with separate clocks in the spirit of @saxena_cwvae_2021, will keep a
fast latent for sensorimotor dynamics and a slow latent for the situation and the
robot's state of being. The slow latent will key episodic memory. The code exists as a
library and has been used only offline (@fig-pillars).

== Workspace
The slow latent will also serve as a capacity-limited broadcast bottleneck @goyal_gw. A
local language model will provide inner speech. The workspace will recruit it as one
faculty among others, and it will not plan.

== Selfhood
We do not write a self module. We try to measure a self (E0) as the behavior-invariant
representation that persists while the robot acquires skills.

== Genome, epigenome, brainstem
These are design terms. The *genome* will be frozen reflexes, priors over preferred
interoceptive states, and the body plan. _Temperament_ means those priors together with
their precision (§4). The *epigenome* will be learned networks that sleep rewrites and
offspring can inherit. The *brainstem* is the small innate core (medulla, deadman and
hardware e-stop) that keeps the body alive. A _brainstem lifetime_ is one boot of that
core, and it is E0's unit of analysis. Learned organs will be able to ask the brainstem
for actions and will never override it.

#figure(
  fig-pillars(),
  caption: [The four pillars, as planned. Interoception enters as observation and would
  feed a fast and a slow latent (MTRSSM). The slow latent would be the capacity-limited
  workspace and the key for episodic memory. The workspace would recruit inner speech, a
  local language model, as one faculty. Inner speech would not plan.],
) <fig-pillars>
