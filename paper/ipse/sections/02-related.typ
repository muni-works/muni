= Related work
*Modular versus end-to-end.* Autonomous driving moved from rule-based pipelines to
large networks @e2e_era_2026. UniAD kept separate modules but trained them jointly
@uniad. IPSE keeps typed modules as the interface and intends their internals to
become learned.

*Fast and slow humanoid systems.* GR00T N1 @gr00t_n1 pairs a slow vision-language
model with a fast motor policy. UniFS @unifs trains a fast-to-slow hierarchy jointly.
NeuroVLA @neurovla adds a reflex layer. FrankenBot @frankenbot and Agentic Robot
@agentic_robot arrange hand-built modules after brain regions.

*Predictive coding and active inference.* Rao and Ballard proposed prediction error as
the signal cortex passes upward @rao_ballard. Friston's free-energy principle
generalizes that into one objective for perception and action @friston_2010
@parr_2022, and the interoceptive reading of it is the direct source of our design
@seth_2013 @pezzulo_2015 @allen_friston_2018. Robots have used prediction error for a
long time. Ciria and colleagues review predictive processing in cognitive robotics
@ciria_2021. Lanillos and Cheng used predictive coding for robot body learning and
estimation @lanillos_cheng_2018, and Oliver, Lanillos and Cheng ran active inference on
a humanoid @oliver_2021. Fujii and Murata ran deep active inference with a hierarchical
world model on a real robot @fujii_murata. IPSE's narrower aim is to publish
per-organ prediction error as a typed stream on a humanoid's bus and to test it against
dedicated fault detectors. We do not claim this is the first shared use of prediction
error in a robot.

*Homeostasis in robots.* Man and Damasio proposed homeostasis as a design principle for
feeling machines @man_damasio_2019. Yoshida and colleagues showed integrated behaviors
emerging from direct optimization for homeostasis @yoshida_2024. We take from this
line the idea that interoception enters as observation.

*Neuromodulation.* Doya framed neuromodulators as setting the metaparameters of
learning @doya_2002, and Krichmar's group has built neuromodulated robot controllers
for years @cox_krichmar_2009 @patience_2019. Differentiable plasticity extends the idea
to spiking networks @spikepropamine. Our planned precision signals descend from this
work. We ran no systematic search, so we make no claim about how much of it reaches
humanoids.

*Safety around learned controllers.* Recent work encloses learned legged navigation in
barrier-certified constraints @caging_vln. IPSE puts safety in the anatomy instead, as
an innate brainstem and frozen reflexes (§3).

*World models.* LeCun's blueprint @lecun_ami has a world model, a cost module, an actor
and short-term memory. Our planned MTRSSM corresponds to the world model, preferred
interoceptive states to the intrinsic cost, cerebellum and the walk policy to the
actor, and memory to short-term memory. His configurator has no counterpart here, and
his blueprint does not treat interoception as observation. JEPA-style predictors are
candidates for learned organs.
