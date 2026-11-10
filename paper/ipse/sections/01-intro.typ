= Introduction
Most robot software is configured. Engineers choose the modules, the thresholds and
the goals, and the robot's character is whatever those choices add up
to. We want to know whether a robot can instead grow into an individual through what
happens to its body over months, with as few hand-designed modules as possible.
This is a claim about development, so we wrote the measurement down before collecting
data.

The name comes from Ricœur @ricoeur_1992, who separates _idem_ identity, the sameness
of a thing, from _ipse_ identity, selfhood kept through time. A rock has the first. We
are after the second. The measure we compute today, a
representation that stays stable across behaviors, is closer to the first. It is
a necessary sign of selfhood and not a sufficient one. E0 and the first hypothesis of
the twin study measure this sameness. The twin study measures individuality
separately, as how far two robots raised apart diverge on task components
(@sec-twin-prereg).

Interoception is the starting point, for a reason from neuroscience and robotics. The
interoceptive inference account holds that the brain predicts its own body and that
feeling is partly the result @seth_2013, and homeostatic regulation can be cast as
active inference over bodily states @pezzulo_2015 @allen_friston_2018. Man and Damasio
argued that robots built around homeostasis may have feelings in a functional sense
@man_damasio_2019. Jhunjhunwala, Goldfeder and Lipson then reported a subnetwork that
stayed stable while a robot learned varied tasks @emergent_self, which gives us a
statistic to borrow.

Before any of this can be tested, three practical things must be true. The robot must
live safely with whatever mind it has today. Its life must be recorded in a form that
mind can replay. And any part of the mind must be replaceable by a learned part
without the rest changing. We built that first, and we call it the developmental
scaffold. Each part of the mind is a function of its state and timestamped inputs,
so a robot's day can be recorded and replayed through the same code. That makes the
robot's life a dataset and makes before-and-after comparisons possible. The cost is
that we start with hand-written parts and little data.

This paper makes three contributions.
+ *A developmental scaffold* (@sec-scaffold). Seven rules for how the parts of a
  robot's mind exchange messages, keep time and reach the motors. They run on the
  robot, in simulation and from recordings. This is the main contribution, and the rest
  of the paper depends on it.
+ *A design for a mind grown on the scaffold* (§3, §4). Interoception enters as
  observation, drives are priors, prediction error is published as a stream, and the
  self is measured in state the organs already keep.
+ *Experiments pre-registered before scoring* (§5). E0 (the self-probe), E1 and E2 are
  each frozen on a filing date (@tab-prereg). §4 gives development data that predict
  E1's fall hypothesis fails.

*Scope.* The paper covers the scaffold, which runs on
the robot, the design of the mind built on it, the order in which we build that design,
and the protocols of three experiments. It reports no result of a pre-registered
experiment. The first scoring of E0 is a baseline on hand-written organs. Each part of
the design that is not yet built has a build step with an exit test in @sec-build, and
the paper describes no component outside that list. We will release the scaffold, the
recorded sessions and an organ-swap benchmark. Throughout, the present tense describes
what is implemented and has run on the robot, and the future tense describes what is
designed. @tab-status draws the same line part by part.
