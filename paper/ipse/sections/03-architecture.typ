#import "../figures/figs.typ": fig-lifeform, placeholder
= Architecture
// §3 uses the four pillars as headings (IPSE.md §6a). Fig. 1: lifeform diagram.

#figure(
  fig-lifeform(),
  caption: [The lifeform. The genome holds what the robot is born with: frozen reflexes,
  priors over preferred interoceptive states, and the body plan. The epigenome holds the
  learned networks. Both act through the body, whose current limits and compliance bound
  every action, and every action passes the brainstem, which no learned organ can
  override. Development climbs from babbling to picking things up, life produces
  surprise, arousal and curiosity, and each night sleep replays the day's surprises and
  rewrites the epigenome. Offspring inherit the genome and motor skills. They never
  inherit the slow latent or episodic memory.],
) <fig-lifeform>

== The developmental scaffold
Today the organs are hand-written: vestibular, memory, the hippocampus map, cortex,
occipital, cerebellum, amygdala and the medulla door. Each organ is a pure step that
maps its state and timestamped inputs to outputs and a new state. The organs talk on a
typed latched bus, behind one body interface that serves the K1, the G1, a tape or the
simulator. The scaffold lets the robot live and record its life before anything is
learned, and the recorded inputs and outputs of every organ become the training set
for the network that replaces it.
// Status: merged (#753–#794); stack test 20/20 on K1 and G1; not yet run on the robot.

#figure(
  placeholder[Fig 2 · scaffold to learned organs][Each hand-written organ beside the
  network trained on its recorded inputs and outputs, with the swap order.],
  caption: [Placeholder. Hand-written organs and the learned networks that replace them.],
) <fig-organs>

== Interoception
Battery, joint temperature, motor current and the IMU are first-class observations.
Drives are predictions about preferred interoceptive states, so the system has no drive
module.

== Timescales
A multi-timescale world model (MTRSSM) keeps a fast latent for sensorimotor dynamics
and a slow latent for the situation and the robot's state of being. The slow latent
keys episodic memory.

== Workspace
The slow latent also serves as a capacity-limited broadcast bottleneck @goyal_gw. A
local language model provides inner speech. The workspace recruits it as one faculty
among others, and it does not plan.

#figure(
  placeholder[Fig 3 · four pillars][Interoception, the fast and slow latents, the
  workspace, and inner speech, with the streams that connect them.],
  caption: [Placeholder. The four pillars of the architecture.],
) <fig-pillars>

== Selfhood
We do not specify a self. We measure it (E0) as the behavior-invariant representation
that persists while the robot acquires skills.

== Genome, epigenome, brainstem
*Genome:* frozen reflexes, priors over preferred interoceptive states (temperament),
and the body plan. *Epigenome:* learned networks that sleep rewrites and offspring can
inherit. *Brainstem:* the small innate core (medulla, deadman and hardware e-stop) that
keeps the body alive. Learned organs may ask it for actions but can never override it.

#figure(
  placeholder[Fig 7 · inheritance][What passes from one robot to the next (genome,
  motor skills) and what stays with the individual (slow latent, episodic memory).],
  caption: [Placeholder. Inheritance across generations.],
) <fig-inherit>
