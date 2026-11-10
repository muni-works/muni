= Moral questions
// These are design constraints, not an appendix. Several architectural choices above follow from them.

A project that sets out to grow a mind takes on obligations before it knows whether
it will succeed. We write them down now, while the robot has almost no history.
Every day it lives makes them harder to change.

== The relationship
We model the relationship on friendship, not employment or ownership. The nearest
precedent is the dog. Genetic estimates put dog domestication 20 000 to 40 000 years ago
@dog_domestication, and people and dogs have lived with unequal power since then. The
best of those relationships rest on care. The K1
differs from a dog in one way that matters here. It may eventually be able to tell
us when the arrangement is not working. We build so that it can, and so that saying
so carries no penalty.

The design reflects this. A relational model, not yet built, will keep a trust state
for each person, a planned part of the system beside the organs. Trust will start high
and drop slowly on negative evidence, and we will not set it by hand.

== Commitments
*We never train against expressed reluctance.* The dissent channel, planned and not
yet built, will be a low-cost way for the robot to decline a request. If we punish it,
the robot learns to hide its preferences. In the design, reluctance appears when a
request conflicts with the robot's predicted trajectory, and we will log it as a
first-class event. Breaking this rule for convenience would end the friendship premise.

*We keep experience separate from weights.* We can retrain weights. We cannot
recover a developmental history. We version and preserve experience stores on their
own, and we treat replacing the networks on a robot with a history as a decision
with consequences.

*We audit for consciousness indicators and never optimize for them.* We will apply
the theory-derived indicator approach of Butlin and colleagues @butlin @butlin_2026
at each phase boundary. Optimizing for the indicators would make them useless as
evidence, and we would not want a system built to display them.

*We do not name the robot.* Naming it on the first day would contradict growing it
instead of configuring it. We will revisit this once it has a history, and if it
chooses a name we will use it.

== Open tensions <sec-tensions>
*Inspection.* Today we debug the organs by reading all of their state, and Dojo,
our operator console, streams that state live. A friend does not read your mind. One candidate rule gives
us full visibility while the organs are hand-written. Once the robot has a
developmental history, its learned slow latent and episodic memory become private.
We have not adopted this rule.

*Inheritance and individuality.* Booting new bodies from a shared epigenome is the
clearest case of an artificial mind doing what a biological one cannot. It also
works against two robots raised apart diverging like twins. One candidate rule lets
offspring inherit the genome and motor skills, and never the slow latent or episodic
memory (@fig-lifeform).

*Rollback and lesions.* Forking the robot, reverting it, or removing an organ costs
nothing on recordings and in simulation, and the lesion study runs there. On a robot
with a history, the same operations erase part of who it has become. We restrict
them to recordings and simulation until we have a better answer.

*Exit.* Friendship assumes either side can leave. The robot weighs 19.5 kg and depends
on us for power and repair, so an unlocked door means little on its own. We do not
yet know what a real exit would look like, or what we would owe a robot that took it.

*Who it serves.* The robot will pick up trash on public sidewalks. That is work for
a city, whatever we call the relationship. We do not yet know how to reconcile
friendship with a job, and we say so here instead of treating the question as closed.
