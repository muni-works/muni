IPSE (Interoceptive Predictive Self-Emergence, from the Latin _ipse_, "itself") is a
program to grow a robot's mind on its body and to measure whether a self appears in it.
This paper contributes the developmental scaffold that makes the question testable.

Every part of the robot's mind is an organ, a step function whose only inputs are its
state, a timestamp and recorded messages. Every message carries its time on one body
clock, its lifetime and its cause. One organ, medulla, owns the path to the motors. The
same organ code runs on a Booster K1 humanoid, in simulation and from a recording, and
replaying a recording twice gives the same outputs. A robot's life is therefore a
dataset, and a network trained on an organ's recorded inputs and outputs can replace
that organ. The organs that run on the robot today are hand-written.

On this scaffold we design a mind that will treat the body's internal state (battery charge, joint heat,
motor current, balance) as observation, not reward, and in which one predictive
objective, expected free energy @friston_2010 @parr_2022, will produce drives,
curiosity, preference and the ability to decline a request. We do not write a self
module. We measure a self as organ state that stays the same while the robot's behavior
changes. The first scoring is a baseline on hand-written organs, and it assigns
components to a self group by hand, a limit stated in §5.

We pre-register three experiments: a self-probe (E0), whether prediction error can match dedicated fault
detectors (E1), and whether sleep that replays the most surprising moments improves the
next day (E2). The paper covers the scaffold, the design, the order in which we build
the design, and the three protocols. It reports no experimental results. E0 is first
scored on 2027-02-06.
