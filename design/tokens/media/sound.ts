/**
 * Sound — the UI and machine sound library (mote synth, 44.1 kHz mono).
 * Playable: design site /sound (lib/sounds.ts, lib/synth.ts). Character: warm, mechanical,
 * never startling (only e-stop is harsh). Off by default on screens; machines speak.
 */
export const bands = {
  presence: [100, 300],
  communication: [300, 800],
  alert: [800, 2000],
} as const;

export const library = {
  tick: { hz: 440, formant: 1.8, sweepOct: 0.3, ms: 35 },
  click: { hz: 600, ms: 10 },
  toggle: { hz: 500, sweepOct: 0.8, ms: 18 },
  complete: { hz: [440, 590], formant: 1.7, ms: [140, 180] },
  notification: { hz: 580, formant: 2.1, ms: 200 },
  yield: { hz: [520, 390], formant: 1.5, ms: [240, 240] },
  warning: { hz: 680, brightness: 0.12, ms: 80, repeat: 3, gapMs: 180 },
  estop: { hz: 800, formant: 2.3, brightness: 0.2, sweepOct: -0.5, ms: 900 },
  sting: { chord: [329.63, 261.63, 196.0], note: "logo: the i-dot chord" },
} as const;
