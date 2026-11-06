= Moral questions
// Draft for Cam to react to. These are design constraints, not an appendix.
// Several architectural choices above follow from them.

A project that sets out to grow a mind takes on obligations before it knows whether
it will succeed. We write them down now, while the robot has almost no history.
Every day it lives makes them harder to change.

== The relationship
We model the relationship on friendship, not employment or ownership. The nearest
precedent is the dog. People and dogs have lived together for about ten thousand
years with unequal power, and the best of those relationships rest on care. The K1
differs from a dog in one way that matters here. It may eventually be able to tell
us when the arrangement is not working. We build so that it can, and so that saying
so carries no penalty.

The architecture reflects this. The relational model keeps a trust state for each
person. Trust starts high and drops slowly on negative evidence. We do not set it
by hand.

== Commitments
*We never train against expressed reluctance.* If we punish the dissent channel,
the robot learns to hide its preferences. Reluctance appears when a request
conflicts with the robot's predicted trajectory, and we log it as a first-class
event. Breaking this rule for convenience would end the friendship premise.

*We keep experience separate from weights.* We can retrain weights. We cannot
recover a developmental history. We version and preserve experience stores on their
own, and we treat replacing the networks on a robot with a history as a decision
with consequences.

*We audit for consciousness indicators and never optimize for them.* We apply the
indicator frameworks of Butlin et al. @butlin and Mudrik et al. @mudrik_2026 at each
phase boundary. Optimizing for them would be bad science. If it worked, it would
also be bad ethics.

*We do not name the robot.* Naming it on the first day would contradict growing it
instead of configuring it. It gets a name when it has earned one, or when it picks one.

== Open tensions <sec-tensions>
*Inspection.* Today we debug the organs by reading all of their state, and Dojo
streams that state live. A friend does not read your mind. One candidate rule gives
us full visibility while the organs are hand-written. Once the robot has a
developmental history, its learned slow latent and episodic memory become private.
We have not adopted this rule.

*Inheritance and individuality.* Booting new bodies from a shared epigenome is the
clearest case of an artificial mind doing what a biological one cannot. It also
works against two robots raised apart diverging like twins. One candidate rule lets
offspring inherit the genome and motor skills, and never the slow latent or episodic
memory (Fig. 1).

*Rollback and lesions.* Forking the robot, reverting it, or removing an organ costs
nothing on recordings and in simulation, and the lesion study runs there. On a robot
with a history, the same operations erase part of who it has become. We restrict
them to recordings and simulation until we have a better answer.

*Exit.* A friend who cannot leave is a prisoner. The robot weighs 19.5 kg and depends
on us for power and repair, so an unlocked door means little on its own. We do not
yet know what a real exit would look like, or what we would owe a robot that took it.

*Who it serves.* The robot will pick up trash on public sidewalks. That is work for
a city, whatever we call the relationship. We do not yet know how to reconcile
friendship with a job, and we say so here instead of treating the question as closed.
