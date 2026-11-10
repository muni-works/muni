#import "../figures/figs.typ": fig-lifeform, fig-organs, fig-pillars
#import "../figures/figs2.typ": fig-provenance, fig-medulla, fig-body, fig-timescales
= Architecture
The architecture has two layers. The first is the _developmental scaffold_ (@sec-scaffold),
a small set of rules for how the parts of a robot's mind exchange messages, keep time
and reach the motors. It is implemented, it runs on the robot, and it is the main
contribution of this paper. The second layer
is the mind grown on the scaffold (@sec-intero to @sec-genome). It is specified here and
built in the order given in @sec-build.
@tab-status separates what runs from what is designed, part by part, and @fig-lifeform
shows the whole design.

#figure(
  table(
    columns: (1.7fr, 0.9fr, 2.4fr),
    align: left,
    table.header([*Part*], [*State*], [*Scope*]),
    [Streams, organ contract, recording], [Implemented], [Every organ exchanges messages this way, live and in replay.],
    [Body interface], [Implemented], [The robot, a dynamics simulator of it, a kinematic body, and a recording.],
    [Medulla and deadman], [Implemented], [The only path to the motors.],
    [Hand-written organs], [Implemented], [@tab-organs. None is learned.],
    [Surprise stream], [Implemented], [§4.],
    [Organ-state log], [Implemented], [The measurement E0 reads.],
    [Walk policy], [Implemented], [Learned by reinforcement in simulation. It is a controller behind medulla and not a learned organ.],
    [Learned organs], [Steps 1 and 2], [Each organ's network starts from that organ's recorded streams.],
    [Precision signals], [Step 3], [§4.],
    [Multi-timescale world model], [Step 4], [@sec-time. Fit to recordings today.],
    [Expected free energy, drives as priors, dissent], [Step 5], [@sec-intero, §4.],
    [Workspace, inner speech], [Step 6], [@sec-workspace. The present cortex is rules, with a language model as planner for requests the rules cannot parse. Step 6 removes that role.],
    [Sleep that rewrites organs], [Step 7], [E2 starts earlier, on the statistics a night updates today.],
    [Joint training, one network], [Step 8], [§7.],
    [E0, E1, E2], [Pre-registered], [@tab-prereg. None scored.],
  ),
  caption: [What runs on the robot today, and the build step in @sec-build that adds each
  remaining part.],
) <tab-status>

#figure(
  fig-lifeform(),
  caption: [The whole design. The genome holds what the robot is born with: frozen
  reflexes, priors over preferred interoceptive states, and the body plan. The epigenome
  holds the learned networks. Both act through the body, whose current limits and
  compliance bound every action, and every action passes the brainstem, which no learned
  organ can override. Each night sleep will replay the
  day's surprises and rewrite the epigenome. Offspring inherit the genome and motor
  skills. Under the inheritance rule in @sec-tensions they never inherit the slow
  latent or episodic memory. The body, the brainstem and the surprise stream run today,
  and @sec-build gives the order in which the rest is built.],
) <fig-lifeform>

== The developmental scaffold <sec-scaffold>
A developmental program needs three things from its software before it needs any
learning. The robot must live safely with whatever mind it has today. Its life must be
recorded in a form the same mind can replay. And any part of the mind must be
replaceable by a learned part without the rest changing. The scaffold has seven rules.

+ *One contract for every organ.* A part of the mind is a step function with declared
  input and output streams. Hand-written code and a trained network satisfy the same
  contract.
+ *Time is data.* An organ never reads a clock. Every message carries the time on one
  body clock, and the organ is told the time when it is stepped.
+ *Every message names its cause.* A derived message carries the identity of the message
  it was computed from, so any motor command can be traced back to the sensor samples
  behind it.
+ *Late is worse than missing.* An organ receives every message that arrived since its
  last step, and it treats a message past its declared lifetime as absent.
+ *One path to the motors.* A single organ, medulla, owns the motor bus. Inside a
  program the type system keeps other code from constructing a motor command, and
  between processes a lease does.
+ *The body is a parameter.* Organs see a body through one interface, which a real
  robot, a simulator and a recording all implement.
+ *Failure is absence.* An organ whose needs are unmet does not run. Its streams go
  quiet, their messages expire, and its readers handle the silence they already had to
  handle.

The rest of this section specifies each rule.

=== Organs
An _organ_ is one process, named after the brain region whose part it plays. It
declares four things: the streams it reads, the streams it writes, a tick period, and a
step. The step is a function

$ f : (s, t, M) arrow.r.long.bar (s', E), $

where $s$ is the organ's state, $t$ is the current body time in nanoseconds, $M$ is the
inbox of messages that arrived since the last step, and $E$ is the list of messages to
emit. Each output declaration fixes the stream's name, its payload type, the lifetime of
its messages and whether the stream is latched. Each emitted message carries a body
time, a confidence, an optional parent and a payload. An organ with a tick period is
stepped on a fixed grid of body time. An organ without one is stepped once per arriving
message.

Two more functions complete the contract. A query function answers a request with a
reply, for organs such as memory that serve questions as well as streams. A state
function returns the organ's internal state as named numeric arrays. A logger appends
that state to one file per organ per run, apart from recordings and from any weights.
This log is the only thing E0 measures (@sec-e0), and it exists because the contract
makes every organ's state an output.

The step may not read a clock, open a file or touch a socket. Everything it knows
arrives in $M$ and $t$. The other rules depend on that restriction. It makes the
organ a deterministic function of its recorded inputs, so a recording replays through
it. It also makes an organ's behavior a set of input and output pairs, which is the
form of data a network needs to imitate it. There are three exceptions today. Cortex
asks memory for recall with a synchronous query, and it calls a language model as a
planner. The planner's reply is not recorded, and a fixed stand-in answers on replay.
Amygdala's get-up routine calls medulla synchronously. Build step 6 removes the
planner.

=== Streams and messages
A _stream_ is a named, typed, one-way sequence of messages from one writer to any
number of readers. Each stream is a local socket. On connecting, the writer sends a
greeting with a magic number, the stream's name, a 32-bit tag that identifies the
payload type, and the writer's numeric identity and name. A reader that expected a
different name or tag hangs up, so a type mismatch fails at connection and never
produces a misread message.

Each message is a 32-bit length, a fixed header of 48 bytes (@tab-header), and the
payload. All integers are little-endian. The header is the same for every stream, so a
recorder, a monitor or a staleness check can handle any message without knowing its
payload.

#figure(
  table(
    columns: (0.5fr, 1fr, 0.6fr, 3.2fr),
    align: left,
    table.header([*Byte*], [*Field*], [*Type*], [*Meaning*]),
    [0], [body time], [u64], [Nanoseconds on the body clock at which the content was true.],
    [8], [sequence], [u64], [Counter per stream, set by the writer.],
    [16], [source], [u16], [The writer. 0 is unregistered, 1 the body driver, 2 medulla, 16 and up the other organs.],
    [18], [flags], [u16], [Bit 0 says a parent is present.],
    [20], [confidence], [f32], [1 for a raw sensor sample, lower for an estimate.],
    [24], [lifetime], [u64], [Nanoseconds after body time at which the message is stale.],
    [32], [parent sequence], [u64], [Sequence number of the message this one was computed from.],
    [40], [parent source], [u16], [Writer of that parent.],
    [42], [reserved], [6 bytes], [Zero.],
  ),
  caption: [The message header. Every message on every stream begins with these 48 bytes.],
) <tab-header>

=== Time, staleness and provenance
The _body clock_ counts nanoseconds from the moment the body driver starts. Hardware,
simulation and replay all use this one axis. A sensor sample is stamped when it is
read. A derived message takes the body time of its parent, so the stamp on an estimate
says when its evidence was true and not when the computation finished.

A message is _stale_ when the current body time exceeds its body time plus its
lifetime. The default lifetime is about two periods of the source: 40 ms for the body
state, 25 ms for the head pose and 70 ms for a camera frame. A reader treats a stale
message as no message. Staleness is therefore declared once by the writer, who knows
the signal, and readers need no timeouts of their own.

The parent fields give every message a provenance chain. On the robot a velocity
command names the planned path it came from, the path names the occupancy grid, and the
grid names a camera frame. Following the chain from any motor command yields the sensor
samples that caused it and the delay at each stage, measured on the one clock. Medulla, the organ that commands the motors, closes the loop by publishing an _efference copy_, a record of what it
commanded @von_holst_1950, with the command as its parent
(@fig-provenance).

#figure(
  fig-provenance(),
  caption: [Provenance and staleness. Left, each message names its parent, and a derived
  message takes its parent's body time, so every stamp in the chain is the moment the
  camera frame was read. The marks on the clock are the times each message was written.
  Right, each writer declares a lifetime. At 50 ms after the stamp the camera frame is
  fresh, and readers treat the body state and the head pose as no message.],
) <fig-provenance>

=== Delivery
A writer never blocks. If a write to a reader fails, the writer disconnects that
reader, and the reader reconnects. An organ with a tick period receives every message
queued since its last step. An organ without one steps once per message. An organ that
wants only the newest value of a stream reads it through a helper that keeps the last
message. A slow organ that reads this way sees a recent world at a lower rate and never
an old world at full rate.

A stream may be _latched_. A latched stream replays its newest message to a reader that
connects late, for as long as that message is within a declared window. Latching is how
slow facts, such as the current goal or the fitted body parameters, reach an organ that
restarts.

Camera frames are too large to copy per reader. A frame is 544 by 448 pixels with
subsampled chroma, 365 kB, at about 30 Hz per eye. The driver writes each frame once
into a ring of six slots in shared memory, guarded by a sequence lock, and the stream
carries a 48-byte reference to the slot. A reader that finds its slot overwritten has
fallen more than six frames behind and skips ahead. The two eyes of a stereo pair share
a sequence number and a stamp.

=== Two drivers and the recording
An organ is run by a _driver_, which supplies $t$ and $M$ and carries away $E$. There
are two. The live driver connects the declared streams to sockets and reads the body
clock. The replay driver reads a recording and takes $t$ from the recorded stamps. An
organ with a tick period $tau$ whose first input has body time $t_0$ is stepped at
$t_0 + k tau$ under both drivers. The organ cannot tell which driver is running it.

A _recording_ holds stream traffic. After a magic number and a version, it is a
sequence of records in arrival order. Each record holds a length, the stream's name,
the payload tag, the 48-byte header and the payload, all unmodified. The recording has no
schema of its own. A truncated final record is read as a clean end, so a recording cut
off by a fall or a power loss is still valid. A camera record stores the reference
together with the pixels it pointed to.

Because the step is pure and the replay driver's time comes from the record, replay is
repeatable. The same recording through the same organ gives the same outputs and the
same logged state on every run, and a test that replays each recording twice checks
this. No test yet compares a replay with the live run that produced the recording. The
recorder stores messages in the order they reached it, and the replay driver sorts them
by body time, so the order of messages within one step can differ from the live order.
Three uses follow. A change to an organ is
tested against every recorded day before it runs on the robot. A candidate replacement
for an organ is scored on the inputs the original saw. And a night's replay (E2) can
present the day to the organs in any order, at any speed.

=== The body
Organs do not address a robot. They address a _body_, an interface with four functions.
One describes the body: its name, a schema for its state, its joints and its parts. One
advances it by one step under a command and returns the body state. One reports ground
truth, which only a simulated body can. One reports why the last command was refused,
if it was. Four bodies implement the interface. The first is the real robot, a Booster K1
humanoid. The others are a rigid-body dynamics
simulation of a described robot, a kinematic point body for fast tests, and a recording,
which plays back a recorded body and ignores commands. The simulator runs from the same
description as the real robot.

A body's parts are the unit of capability. The description lists them (legs, arms,
neck, eyes, microphone, speaker, inertial unit, odometry, battery), and each organ
declares the parts and services it _needs_. A supervisor resolves those needs at start
and again on every tick. An organ with an unmet need sleeps. A robot without arms runs
the same mind with the organs that need arms absent, and a camera that fails mid-run
removes vision without a special case anywhere, since the organs downstream already
treat a stale grid as no grid. The supervisor restarts an organ that exits, waiting 1 s
and doubling to a limit of 30 s, and resets the wait once the organ has stayed up for a
minute.

=== Medulla
All motion passes one organ, medulla. Inside one program the type system enforces
this. The value that commands a body velocity has no public constructor, and the lease
it carries is a private field. Only medulla's authority can make one, and only for the
current holder of the _lease_, the grant that says which organ may ask for motion.
Code in that program that builds a motor command directly does not compile, and
compile-fail tests check this. The same holds for a learned organ, whose outputs are
requests like any other.

The type system does not reach across processes. There medulla owns the motor bus. It
grants a lease to a caller that it identifies by the operating system's peer
credentials, and it checks each chunk by its lease id. It does not authenticate the
source field of the header. The teleoperation receiver bypasses medulla by design and
talks to the vendor's controller directly.

Organs request motion as _chunks_. A chunk is a velocity over an interval of body time,
with ramps in and out, a priority, and a rule for combining with other chunks (replace,
cross-fade or add). Medulla ticks at 50 Hz. On each tick it blends the active chunks
into one velocity and clamps it to ±0.4 m/s forward, ±0.2 m/s sideways and ±0.5 rad/s
in yaw. A value that is not finite becomes zero.

Medulla also holds the _deadman_. If no valid chunk covers the present, the commanded
velocity reaches zero within 300 ms of the last one, and after 2 s more medulla
commands a stand. Before each tick medulla checks its own reading of the robot: the
low-level state is fresh, the legs are loaded and the walk mode is active. If the check
fails it sends nothing, the efference copy records the refusal, and the reason goes to
the log. Medulla accepts stop requests from hypothalamus and amygdala, which can only
reduce motion, and it reads no other organ's opinion of safety. It keeps its own
thermal guard on the leg joints, which warns at 70 °C and acts at 85 °C. With the hardware emergency stop it
forms the brainstem (@sec-genome). @fig-medulla draws
these limits on one axis.

#figure(
  fig-medulla(),
  caption: [Medulla's command on one axis, with example chunks. Chunk A ramps in to
  0.25 m/s. Chunk B asks for 0.5 m/s and cross-fades with A, and medulla clamps the
  blend at 0.4 m/s. When no valid chunk covers the present, the commanded velocity
  reaches zero within 300 ms, and 2 s later medulla commands a stand. Medulla
  recomputes the command on every 50 Hz tick.],
) <fig-medulla>

=== Scheduling
Organs are assigned to three lanes by how late they may be. The _reflex_ lane has a
processor core to itself at real-time priority and holds the body driver, medulla,
state estimation (vestibular), the fall monitor (amygdala) and surprise (insula). The _percept_ lane has a second core
and holds vision (occipital) and path planning (cerebellum). The _deliberate_ lane shares a third core at low
priority and holds mapping (the hippocampus map), memory and goals (cortex). A slow thought cannot delay a reflex,
because the two do not share a core and a writer never blocks.

=== The organs
@tab-organs lists the organs that run on the robot and the streams that join them. Each is
hand-written. The split follows function and the names are a mnemonic. We make no
claim that the regions of a brain divide the work this way.

#figure(
  table(
    columns: (1.25fr, 0.5fr, 0.8fr, 2.1fr, 1.6fr),
    align: left,
    table.header([*Organ*], [*Hz*], [*Lane*], [*Reads*], [*Writes*]),
    [Body driver], [50], [reflex], [the robot], [body, head pose, left eye, right eye],
    [Medulla], [50], [reflex], [chunks, body, homeostasis], [lease, efference, thermal],
    [Hypothalamus], [1], [reflex], [body, lease], [homeostasis],
    [Vestibular], [50], [reflex], [body, efference, head pose, correction, body card], [odometry, pose],
    [Amygdala], [100], [reflex], [body, lease, efference], [threat],
    [Insula], [50], [reflex], [body, efference], [surprise],
    [Occipital], [4], [percept], [eyes, pose, odometry, body, head pose], [grid, tag detections, visual odometry],
    [Cerebellum], [10], [percept], [pose, grid, goal, threat, efference, body, body card], [chunks, path, status],
    [Hippocampus map], [msg], [deliberate], [odometry, tag detections, visual odometry], [correction],
    [Memory], [query], [deliberate], [pose, grid, tag detections], [replies],
    [Cortex], [10], [deliberate], [threat, homeostasis, status, grid, heard speech], [goal, speech],
  ),
  caption: [The organs on the robot. Vestibular estimates state from the inertial unit and
  joints. Amygdala monitors falls. Insula computes surprise (§4). Occipital builds an
  occupancy grid from stereo. Cerebellum plans paths and requests motion. The
  hippocampus map corrects odometry drift and steps once per message (msg). Hypothalamus watches temperature and battery
  and can end a walk. Cortex steps at 10 Hz and evaluates its rules at 1 Hz to set goals. The _body card_ is a latched stream of slowly
  estimated body parameters, such as turn drift and yaw gain. The body driver,
  medulla and hypothalamus are plain processes that speak the stream protocol, and
  medulla's process wraps a step organ. The others implement the step contract.],
) <tab-organs>

On the robot the vendor's bus delivers low-level state at about 493 Hz. The body driver
publishes the body stream at a setting of 50 Hz, and it arrives at 47.4 Hz. The head
pose arrives at 96.5 Hz and each eye at 30.0 Hz. Occipital delivers a grid at 3.7 to
6.5 Hz. The supervisor uses 0.1 % of one core, measured with the robot lying down.

=== From scaffold to learned organs
The scaffold lets the robot live and record before anything is learned, and it fixes in
advance how learning will enter (@fig-organs). An organ's recorded inbox and emissions
are a supervised dataset for a network with the same declared streams. That network
will first be scored on recordings against the code it imitates. Imitation only
initializes the network, because a policy fit to logged data drifts from that data once
its own outputs change what it sees @ross_2011. Build step 2 therefore runs each
network live while the code it replaces labels the states the network reaches, and the
network trains on those labels before it takes over (@sec-build). Training on
prediction error starts at build step 4. Nothing else changes at a swap. The streams,
the header, the recording, medulla and the state log are the same before and after, so
one experiment can compare a robot's mind across the change.

#figure(
  fig-organs(),
  caption: [From the scaffold to learned organs. The top row runs today. Build steps 1
  and 2 produce the bottom row (@sec-build). The streams stay the interface throughout, so a learned organ
  reads and writes the same streams as the code it replaces. The brainstem is never
  learned.],
) <fig-organs>

== Interoception <sec-intero>
The body state that every organ reads includes the body's own condition: battery
voltage, current and charge, the temperature and current of each joint, processor
temperature, and the inertial unit. These arrive on the same streams, with the same
header, as joint angles and camera frames. The organs have no reward channel for
them to enter instead. The walk policy was trained with a reward in simulation, and it
is frozen on the robot. @fig-body lists the channels.

#figure(
  fig-body(),
  caption: [The body and what it senses of itself. The parts on the left sense and act
  on the world. The channels on the right report the body's own condition, and they
  arrive on the same streams with the same header. The orange circles are joints, and
  each joint reports its temperature and current.],
) <fig-body>

Today a hand-written organ, hypothalamus, turns these readings into a homeostasis
stream, and it asks medulla to end a walk when a hip roll joint reaches 55 °C or any
motor reaches 60 °C. The robot has no charging action. When the battery is low it asks
a person. That is a threshold and it is the part the design replaces. In the
designed system a drive is a prior. The genome will assign each interoceptive channel a
preferred distribution $tilde(p)(o)$, for example a battery charge that is rarely low
and a joint that is rarely hot. An observation's cost is its improbability under that
prior, $-ln tilde(p)(o)$, and the robot will choose actions whose predicted
observations are probable under it @pezzulo_2015. Seeking charge and avoiding
heat then need no module. Each is the gradient of one term in the objective that also
produces curiosity (§4). What a threshold decides once, at a line an engineer drew, a
prior weighs continuously against everything else the robot predicts.

The scaffold already carries what this needs. The channels are observations, medulla's
efference copy lets a model separate what the robot did to its body from what happened
to it, and insula already publishes prediction error on these channels with simple
predictors (§4).

== Timescales <sec-time>
A body runs on several clocks, and so does the scaffold. Joint servos close their loop
at 500 Hz inside the motor controllers. A learned walk policy turns a velocity command
into joint targets at about 50 Hz. Medulla blends chunks at 50 Hz. Occipital delivers a grid at 4 Hz, goals
change at about 1 Hz, and the body's condition drifts over minutes. Each level
commands the faster one below it (@fig-timescales).

#figure(
  fig-timescales(),
  caption: [The clocks of the body, by period. Above the axis are the loops that run on
  the robot, and each commands the one to its left. Below the axis are the two latents
  of the designed world model, which build step 4 adds, and the nightly sleep of build
  step 7 (@sec-build).],
) <fig-timescales>

The designed world model follows the same division. It is a recurrent state-space model
@hafner_rssm_2019 with latents on separate clocks, in the manner of clockwork
variational autoencoders @saxena_cwvae_2021. A fast latent $z^f$ will update near 30 Hz
and carry sensorimotor dynamics. A slow latent $z^s$ will update near 1 Hz, condition
the fast one, and carry the situation and the robot's condition:

$ z^s_k tilde p(z^s_k | z^s_(k-1), macron(z)^f_(k-1)), quad
  z^f_t tilde p(z^f_t | z^f_(t-1), a_(t-1), z^s_(k(t))), quad
  o_t tilde p(o_t | z^f_t), $

where $macron(z)^f_(k-1)$ summarizes the fast latents within slow step $k-1$, $k(t)$ is
the slow step containing $t$, and $o_t$ is the observation.

Legged dynamics change discretely when a foot lands or lifts, and a single smooth
transition model averages across that change. The fast transition will therefore be a
mixture over a small set of contact modes $m$ (each foot loaded or not), with a
belief $q(m_t)$ as the gate:

$ p(z^f_t | dot) = sum_m q(m_t = m) thin p_m (z^f_t | dot). $

The policy will share the same gate, so the model and the controller agree about which
contact regime they are in. The gate also gives the objective an uncertainty signal.
Its entropy says how uncertain the robot is about its contact with the ground, and
computing it is a sum over a few modes. Hysteresis on the belief keeps the gate from chattering between modes. The model is
fit to recordings today, and build step 4 puts it in the loop (@fig-pillars).

== Workspace <sec-workspace>
The organs in @tab-organs each see a few streams. Something must decide what the whole
robot is attending to, and in the scaffold that is cortex, a set of rules. The design
replaces it with a bottleneck. The slow latent $z^s$ will be small and will be
broadcast to every learned organ as an input stream, and organs will compete to write
to it, as in the shared global workspace of Goyal and colleagues @goyal_gw, which
follows global workspace theory @baars_1988 @dehaene_1998. Because it
is small, most of what the organs compute cannot enter it. What does enter is, by
construction, what the rest of the mind is conditioned on. The same latent will key
episodic memory, so that what is recalled is what was once broadcast.

Language enters as one faculty. A small language model running on the robot will read
the workspace and write to it like any other organ. Its text is inner speech, a
compact, discrete code that the workspace can use to hold a goal across time or to
query memory. It will have no stream to medulla and it will not plan. This reverses
the common arrangement in which a language model sits at the top of a robot and
issues the plan. On the scaffold the reversal is a wiring decision. The language model
gets the streams any organ gets, and medulla accepts chunks only from the lease holder.

== Selfhood <sec-self>
We do not write a self module, and no stream is named self. If the robot has a self in
any measurable sense, it will be a property of the state the organs already keep. We
follow Jhunjhunwala, Goldfeder and Lipson @emergent_self and look for the part of that
state that stays the same while behavior changes around it. The view that a self is a
model a system keeps of itself, with no separate entity behind it, is Metzinger's
@metzinger_2003.

The scaffold makes this a measurement. Every organ exports its state by contract and
the logger records it for each brainstem lifetime. Medulla's lease and cortex's goals
label what the robot was doing, without a human. E0 (@sec-e0) then asks whether some
components of organ state are stable across lifetimes that differ in behavior, and
whether that stable set is larger or steadier than chance. The architectural
commitment is that the self is measured in state the robot needs for other reasons,
such as its sensor biases, its body parameters and its interoceptive set points. A
component added to be the self would make the question circular.

== Genome, epigenome, brainstem <sec-genome>
Three terms divide the robot by how each part changes.

The *genome* is what the robot is born with and what never changes during its life: the
reflexes in the brainstem, the body description, and the priors over preferred
interoceptive states. _Temperament_ means those priors together with their precision
(§4). Two robots with the same body and different temperaments weigh the same
hot joint differently. The twin study (@sec-twin-prereg) measures how far they grow apart.

The *epigenome* will be the learned networks. They start as copies of the scaffold's
organs, change while the robot is awake, and are rewritten each night by sleep. An
offspring will inherit the genome and the learned motor skills. It will not inherit
memory or the rest of the epigenome.

The *brainstem* is the innate core that keeps the body alive: medulla, its
deadman and the hardware emergency stop. It is hand-written and stays so. Learned
organs will request actions from it and will never override it. Inside one program
medulla's type-level authority enforces this, and between processes the lease does. A _brainstem lifetime_ is one
boot of that core. It is the unit of analysis in E0.

#figure(
  fig-pillars(),
  caption: [The designed mind. Interoception enters as observation and
  feeds a fast and a slow latent. The slow latent is the capacity-limited
  workspace and the key for episodic memory. The workspace recruits inner speech,
  a local language model, as one faculty. Inner speech does not plan. Build steps 4
  to 6 add these parts (@sec-build).],
) <fig-pillars>
