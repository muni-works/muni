= Moral questions
// These are design constraints, not an appendix. Several architectural choices above follow from them.

A project that sets out to grow a mind takes on obligations before it knows whether
it will succeed. We write them down now, while the robot has almost no history.
Every day it lives makes them harder to change.

== The relationship
We model the relationship on friendship, not employment or ownership. The nearest
precedent is the dog, which has lived with people under unequal power for 20 000 to
40 000 years @dog_domestication. The robot differs from a dog in one way that matters
here. We can build it to tell us when the arrangement is not working, and so that
saying so carries no penalty.

== Commitments
*We never train against expressed reluctance.* The dissent stream, added at build step 5
(@sec-build), is a low-cost way for the robot to decline a request. If we punish it,
the robot learns to hide its preferences. The robot declines when a request has higher
expected free energy than declining it, and we log each decline as
an event of its own type.

*We keep experience separate from weights.* We can retrain weights. We cannot
recover a developmental history. We version and preserve experience stores on their
own, and we treat replacing the networks on a robot with a history as a decision
with consequences.

*We audit for consciousness indicators and never optimize for them.* We will apply
the theory-derived indicator approach of Butlin and colleagues @butlin @butlin_2026
at each build step, and we follow Long and colleagues in treating welfare as a question
to assess before it is settled @long_2024. The workspace of build step 6 is one of
those indicators, and we built it, so its presence is not evidence. Optimizing for the
indicators makes them useless as evidence.

*We do not name the robot.* If it chooses a name once it has a history, we will use
it.

== Open tensions <sec-tensions>
*Inspection.* Today we debug the organs by reading all of their state, and our
operator console streams that state live. A friend does not read your mind. Our rule gives
us full visibility while the organs are hand-written. Once the slow latent is learned
(build step 4), we restrict ourselves to reading exported summary statistics of it and
of episodic memory.

*Inheritance and individuality.* Booting new bodies from one robot's learned weights is
the clearest case of an artificial mind doing what a biological one cannot. It also
works against two robots raised apart diverging like twins. Our rule lets
offspring inherit the genome and motor skills, and never the slow latent or episodic
memory (@fig-lifeform).

*Rollback and lesions.* Forking the robot, reverting it, or removing an organ costs
nothing on recordings and in simulation. On a robot
with a history, the same operations erase part of who it has become. We restrict
them to recordings and simulation. An organ swap (@sec-build) is development, not a
lesion. It keeps the organ's state and experience, and we can reverse it.

*Exit.* Friendship assumes either side can leave. The robot weighs 19.5 kg and depends
on us for power and repair, so an unlocked door means little on its own. What a real exit is, and what we owe a
robot that takes it, are questions this paper leaves open.

*Who it serves.* A robot that works for someone has a job, whatever we call the
relationship. This program gives the robot no job. How friendship fits with work is the
second question this paper leaves open.

*People in the recordings.* The recordings hold the voices and images of people near
the robot. We record only people who have agreed to it, and we will remove a person's
data from the released set on request.

== Review
An external board will review the robots' treatment and publish its decisions. The
dissent log is data. We will report how often the robots decline and what happens when
a stated preference is honored or overridden.
