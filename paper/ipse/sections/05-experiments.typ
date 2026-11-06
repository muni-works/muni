= Experiments
We pre-register every gate in the ipse repo before seeing the data, and each gate
cites its commit.

== E0: the self-probe
We train one controller across several behaviors and measure which internal
components stay stable and which reorganize @emergent_self. We repeat the
measurement at regular intervals over months. This is the paper's primary claim.
// Prereg: TBD. Needs the first learned organ; instrument now so it has history.

== E1: prediction error versus dedicated detectors
On recorded sessions, we compare catch and false-trip rates for falls, actuator
derating and odometry drift. The baselines are the fall monitor, manual derate
detection and drift measured against AprilTags. // Prereg and result: TBD.

== E2: sleep helps the next day
Nights alternate between three conditions: replay of the most surprising moments,
random replay, and no replay. The next day we measure surprise, go-home success and
falls. // Prereg and result: TBD; needs about two weeks of robot days.

== E3: inheritance
A fresh body, a K1 or a G1 in simulation, boots either with the epigenome or from
scratch. We measure how long each takes to reach the same competence.
// Prereg and result: TBD.

#import "../figures/figs.typ": placeholder
#figure(
  placeholder[Fig 5 · E0 self-probe][The probe that reads a behavior-invariant self
  representation while skills change.],
  caption: [Placeholder. The E0 self-probe.],
) <fig-e0>

#figure(
  placeholder[Fig 6 · E2 nights][The nights design: days, sleep conditions and the
  control.],
  caption: [Placeholder. The E2 nights design.],
) <fig-e2>
