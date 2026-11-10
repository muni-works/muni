= Moral questions
// These are design constraints, not an appendix. Several architectural choices above follow from them.

A project that sets out to grow a mind takes on obligations before it knows whether
it will succeed. We write them down now, while the robot has almost no history.
Every day it lives makes them harder to change.

== The relationship
We model the relationship on friendship, not employment or ownership. The nearest
precedent is the dog. Genetic estimates put dog domestication 20 000 to 40 000 years ago
@dog_domestication, and people and dogs have lived with unequal power since then. The
best of those relationships rest on care. The robot
differs from a dog in one way that matters here. It can be built to tell
us when the arrangement is not working. We build it so, and so that saying
so carries no penalty.

== Commitments
*We never train against expressed reluctance.* The dissent stream, added at build step 5
(@sec-build), is a low-cost way for the robot to decline a request. If we punish it,
the robot learns to hide its preferences. Reluctance appears when a
request conflicts with the robot's predicted trajectory, and we log each one as
an event of its own type. Breaking this rule for convenience ends the friendship premise.

*We keep experience separate from weights.* We can retrain weights. We cannot
recover a developmental history. We version and preserve experience stores on their
own, and we treat replacing the networks on a robot with a history as a decision
with consequences.

*We audit for consciousness indicators and never optimize for them.* We will apply
the theory-derived indicator approach of Butlin and colleagues @butlin @butlin_2026
at each build step. Optimizing for the indicators makes them useless as
evidence, and we do not want a system built to display them.

*We do not name the robot.* Naming it on the first day would contradict growing it
instead of configuring it. We will revisit this once it has a history, and if it
chooses a name we will use it.

== Open tensions <sec-tensions>
*Inspection.* Today we debug the organs by reading all of their state, and Dojo,
our operator console, streams that state live. A friend does not read your mind. Our rule gives
us full visibility while the organs are hand-written. Once the slow latent is learned
(build step 4), it and episodic memory become private, and we read only exported
summary statistics.

*Inheritance and individuality.* Booting new bodies from a shared epigenome is the
clearest case of an artificial mind doing what a biological one cannot. It also
works against two robots raised apart diverging like twins. Our rule lets
offspring inherit the genome and motor skills, and never the slow latent or episodic
memory (@fig-lifeform).

*Rollback and lesions.* Forking the robot, reverting it, or removing an organ costs
nothing on recordings and in simulation. On a robot
with a history, the same operations erase part of who it has become. We restrict
them to recordings and simulation.

*Exit.* Friendship assumes either side can leave. The robot weighs 19.5 kg and depends
on us for power and repair, so an unlocked door means little on its own. What a real exit is, and what we owe a
robot that takes it, are questions this paper leaves open.

*Who it serves.* The robot will pick up trash on public sidewalks. That is work for
a city, whatever we call the relationship. How friendship fits with a job is the
second question this paper leaves open.
