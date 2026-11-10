= Introduction
Most robot software is configured. Engineers choose the modules, the thresholds and
the goals, and the robot's character, if it has one, is whatever those choices add up
to. We want to know whether a robot can instead grow into an individual through what
happens to its body over months, with as few hand-designed modules as we can manage.
This is a claim about development, and a claim of emergence has to be paid for. So we
wrote the measurement down first.

The name comes from Ricœur @ricoeur_1992, who separates _idem_ identity, the sameness
of a thing, from _ipse_ identity, selfhood kept through time. A rock has the first. We
are after the second, though the measure we can actually compute today, a
representation that stays stable across behaviors, is closer to the first. We treat it
as a necessary sign and do not claim it is sufficient.

Interoception is the starting point, for a reason from neuroscience and robotics. The
interoceptive inference account holds that the brain predicts its own body and that
feeling is partly the result @seth_2013, and homeostatic regulation can be cast as
active inference over bodily states @pezzulo_2015 @allen_friston_2018. Man and Damasio
argued that robots built around homeostasis may have feelings in a functional sense
@man_damasio_2019. Jhunjhunwala, Goldfeder and Lipson then reported a subnetwork that
stayed stable while a robot learned varied tasks @emergent_self, which gives us a
statistic to borrow.

The timing is practical. Each organ in our system is a pure function of its state and
timestamped inputs, so a robot's day can be recorded and replayed through the same
code. That makes the robot's life a dataset and makes before-and-after comparisons
possible. The price is that we start with hand-written organs and little data.

*What exists.* This paper reports three things that exist today:
+ *A developmental scaffold.* A typed bus, organs written as pure step functions, and
  one body interface that serves a real K1, a simulated G1, a simulator and a tape.
+ *Interoception as an observation stream.* An organ called insula publishes prediction
  error from the fitted body model and from simple predictors of interoceptive channels.
+ *Pre-registrations filed before scoring.* E0 (the self-probe), E1 and E2, each frozen
  on its filing date (@tab-prereg), with the organ-state logger E0 needs.

*What is planned.* Precision signals that replace hand-set thresholds, learned organs,
expected free energy action selection, E3, a lesion study, and an open release of the
bus, the step runtime, recorded sessions and an organ-swap benchmark. The release has
no date or license yet. @tab-status marks the status of each part, and we use the
future tense for anything not merged.
