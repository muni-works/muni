= Related work
*Modular versus end-to-end.* Autonomous driving moved from rule-based pipelines to
large networks @e2e_era_2026. UniAD kept separate modules but trained them jointly
@uniad. IPSE keeps typed modules as the interface while their internals become learned.

*Fast and slow humanoid systems.* GR00T N1 @gr00t_n1 pairs a slow vision-language
model with a fast motor policy. UniFS @unifs trains a fast-to-slow hierarchy jointly.
NeuroVLA @neurovla adds a reflex layer. FrankenBot @frankenbot and Agentic Robot
@agentic_robot arrange hand-built modules after brain regions.

*Predictive coding and active inference.* Rao and Ballard proposed prediction error
as the signal cortex passes upward @rao_ballard. A recent robot video codec saves
bandwidth by predicting the robot's own motion @khc_2026. We found no robot that uses
prediction error as a signal shared across modules.

*Neuromodulation in robots.* We found little work since a neuromodulated patience
model for navigation @patience_2019 and learned plasticity in spiking networks
@spikepropamine. Our survey found no humanoid work on it from 2025 or 2026.

*Safety around learned controllers.* Recent work encloses learned legged navigation
in barrier-certified constraints @caging_vln. IPSE builds safety into the anatomy
instead, as an innate brainstem and frozen reflexes (§3).

*World models.* LeCun's modular blueprint @lecun_ami maps closely onto IPSE's organs.
JEPA-style predictors are candidates for learned organs.
