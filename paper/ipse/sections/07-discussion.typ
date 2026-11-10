= Discussion
*Beyond biology.* An artificial mind can do things a biological one cannot. It can
pass learned skill directly to the next robot, sleep on the experience of a whole
fleet, replay any moment exactly with counterfactual physics, roll back or A/B test
itself, and keep its modulators bounded. We leave out self-report. Whether a system's
report of its own state is true is the contested question, and we do not assume it.

*Toward one network.* The plan is for organs to become learned networks one at a time,
then train jointly, keeping the bus as auxiliary outputs, and finally merge into one
network. The brainstem stays innate. @fig-inherit shows the inheritance rule this
implies and the prediction the twin study would test.

*Limits.* This is one robot in one indoor garage, with little data. @fig-organs draws
each network as trained on its organ's logs. Logged behavior alone is vulnerable to
covariate shift, which DAgger addresses by collecting data under the learned policy
@ross_2011. Log-only cloning would at best be a starting point, and how much joint
training on surprise is needed is an open design choice.

#import "../figures/figs.typ": fig-inherit
#figure(
  fig-inherit(),
  caption: [Inheritance, and the twin study's prediction, before any data. (A) Under
  the candidate rule in @sec-tensions, a new body inherits the genome and the motor skills. The
  slow latent and episodic memory stay with the individual. (B) The twin study (@sec-twin-prereg)
  predicts that task components drift apart with time raised apart, while self-model
  components stay near the noise floor set by twins raised in the same world. Pairs
  booted from unrelated genomes set the ceiling. The curves are predicted directions,
  not data.],
) <fig-inherit>
