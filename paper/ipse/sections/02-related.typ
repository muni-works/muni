= Related work
*Modular versus end-to-end.* Autonomous driving moved from rule-based pipelines to
large networks @e2e_era_2026. UniAD kept separate modules but trained them jointly
@uniad. IPSE keeps typed modules as the interface and replaces their internals
with learned networks one at a time.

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
dedicated fault detectors.

*Homeostasis in robots.* Man and Damasio proposed homeostasis as a design principle for
feeling machines @man_damasio_2019. Keramati and Gutkin showed that reward can be
defined as the reduction of a homeostatic deficit @keramati_2014. Yoshida and
colleagues showed integrated behaviors emerging from direct optimization for
homeostasis @yoshida_2024. We take from this line the idea that interoception enters as
observation.

*Neuromodulation.* Doya framed neuromodulators as setting the metaparameters of
learning @doya_2002, and Krichmar's group has built neuromodulated robot controllers
for years @cox_krichmar_2009 @patience_2019. Differentiable plasticity extends the idea
to spiking networks @spikepropamine. Our precision signals descend from this
work.

*Safety around learned controllers.* The Simplex architecture pairs a complex
controller with a simple one that can take over @sha_simplex, and medulla has that
role here. Momentum observers detect collisions from the residual between expected and
measured joint torque @haddadin_2017, and insula's surprise is a residual of the same
kind computed for every channel. Recent work encloses learned legged navigation in
barrier-certified constraints @caging_vln. IPSE puts safety in the anatomy instead, as
an innate brainstem and frozen reflexes (§3).

*World models.* LeCun's blueprint @lecun_ami has a world model, a cost module, an actor
and short-term memory. Our world model corresponds to the world model, preferred
interoceptive states to the intrinsic cost, cerebellum and the walk policy to the
actor, and memory to short-term memory. His configurator has no counterpart here, and
his blueprint does not treat interoception as observation. Yamashita and Tani trained a
recurrent network with fast and slow units on a humanoid and found that the slow units
came to encode sequences of movements @yamashita_tani_2008. Our world model uses the
same separation of timescales. DayDreamer learned a world model on physical robots
without a simulator @daydreamer.

*Replay and sleep.* The complementary learning systems account holds that the
hippocampus replays recent experience to train the neocortex slowly @mcclelland_1995.
Prioritized experience replay samples the transitions with the largest error more often
@schaul_2016. E2's prioritized arm applies that rule to one night of a robot's
recordings.

*Developmental robotics.* Cognitive developmental robotics studies how a robot can
acquire abilities in stages @asada_2009. Oudeyer, Kaplan and Hafner drove exploration
with learning progress @oudeyer_2007, and Bongard, Zykov and Lipson had a robot learn a
model of its own body and recover from damage with it @bongard_2006. IPSE adds a fixed
interface between parts and a recording format, so each stage can be compared with the
one before it.

*Robot middleware.* ROS 2 @ros2, LCM @lcm and YARP @yarp connect robot software with
typed publish and subscribe messages. The scaffold uses the same pattern and adds one
constraint. An organ's step reads no clock and no device, so a recording replays
through the same code.
