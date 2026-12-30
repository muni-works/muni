// The sound library as mote synth parameters. Kept from the v1 site.
import type { Segment, VocalParams } from "./synth";
const p = (volume: number, freqHz: number, formantRatio: number, brightness: number, attack: number, sweepOctaves: number): VocalParams => ({ volume, freqHz, formantRatio, brightness, attack, sweepOctaves });
const warn = p(0.45, 680, 1.9, 0.12, 1, 0);

export const SOUNDS: Record<string, Segment[]> = {
  tick: [{ params: p(0.35, 440, 1.8, 0.02, 1, 0.3), ms: 35 }],
  click: [{ params: p(0.3, 600, 2, 0.04, 1, 0.4), ms: 10 }],
  toggle: [{ params: p(0.3, 500, 1.9, 0, 1, 0.8), ms: 18 }],
  complete: [{ params: p(0.35, 440, 1.7, 0, 0.6, 0.2), ms: 140, delayMs: 0 }, { params: p(0.4, 590, 1.7, 0, 0.6, 0.25), ms: 180, delayMs: 180 }],
  notification: [{ params: p(0.3, 580, 2.1, 0.02, 0.5, 0.1), ms: 200 }],
  yield: [{ params: p(0.35, 520, 1.5, 0.03, 0.4, -0.15), ms: 240, delayMs: 0 }, { params: p(0.3, 390, 1.5, 0.03, 0.4, -0.1), ms: 240, delayMs: 300 }],
  warning: [0, 180, 360].map((delayMs) => ({ params: warn, ms: 80, delayMs })),
  estop: [{ params: p(0.7, 800, 2.3, 0.2, 1, -0.5), ms: 900 }],
};
