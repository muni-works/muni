= Prediction error and precision
== Surprise
Medulla publishes an efference copy, a record of what it commanded. A one-step
forward model, initially the phyz simulator, predicts the next interoceptive and
exteroceptive observation. The difference from what was sensed is published as a
typed surprise stream for each organ. Surprise is the simplest form of the
free-energy signal, and it is available before any world model is learned.
// TBD: not built.

== Precision as global modulators
Arousal, fatigue and curiosity are latched scalar streams. They set precision, the
weight each prediction error carries. Fujii and Murata showed on a real robot that
preference precision trades exploration against goal-seeking @fujii_murata, which
makes it the temperament parameter. // TBD: not built.

== Toward expected free energy
The robot will select actions by expected free energy over the slow latent, using
vector-quantized abstract actions to keep the search tractable @fujii_murata.
// Phase 2.

#import "../figures/figs.typ": placeholder
#figure(
  placeholder[Fig 4 · surprise loop][The efference copy feeds a forward prediction, the
  prediction is subtracted from what was sensed, and precision weights the error.],
  caption: [Placeholder. The surprise loop.],
) <fig-surprise>
