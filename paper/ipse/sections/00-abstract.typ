IPSE (Interoceptive Predictive Self-Emergence, from the Latin _ipse_, "itself") asks
whether a mind grown on a robot becomes more robust and more individual than one
configured by hand. Our main contribution is the developmental scaffold that makes the
question testable, and we specify it in enough detail to rebuild. Every part of the
robot's mind is an organ, a pure step function over typed streams. Every message
carries its time on one body clock, its lifetime and its cause. One organ holds the
authority to move the body, and the type system enforces it. The same organ code runs
on a Booster K1 humanoid, in simulation and from a recording, and replay is
deterministic. A robot's life is therefore a dataset, and any organ can be replaced by
a network trained on that organ's recorded inputs and outputs. The organs that run on
the robot today are hand-written. On this scaffold we design a mind that treats the
body's internal state (battery charge, joint heat, motor current, balance) as
observation, not reward, and in which one predictive objective, expected free energy
@friston_2010 @parr_2022, is meant to produce drives, curiosity, preference and
dissent. We do not write a self module. We measure a self as organ state that stays the
same while the robot's skills change, and our first test assigns components to a self
group by hand, a limit we state in §5. We pre-register three experiments: a self-probe
(E0), whether prediction error can match dedicated fault detectors (E1), and whether
sleep that replays the most surprising moments improves the next day (E2). A fourth,
whether a new body that inherits trained networks develops faster (E3), is planned.
This paper reports no experimental results. E0 is first scored on 2027-02-06.
