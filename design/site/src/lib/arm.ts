// A small simulated arm for the example console. Angles in degrees, lengths in mm.
// The numbers on that screen come from here, so they are modeled, not measured.
export interface Joint { name: string; min: number; max: number; rate: number }
export const joints: Joint[] = [
  { name: "J1 base", min: -170, max: 170, rate: 60 },
  { name: "J2 shoulder", min: -60, max: 110, rate: 45 },
  { name: "J3 elbow", min: 0, max: 150, rate: 60 },
  { name: "J4 forearm", min: -180, max: 180, rate: 90 },
  { name: "J5 wrist", min: -100, max: 110, rate: 90 },
  { name: "J6 flange", min: -180, max: 180, rate: 120 },
];
export const home = [0, 20, 80, 0, 40, 0];
const link = { base: 180, upper: 340, fore: 300, hand: 110 };
const rad = Math.PI / 180;

/** The arm from the side: base, shoulder, elbow, wrist, tip, as [forward, up]. */
export function side(q: number[]): [number, number][] {
  const e1 = 90 - q[1], e2 = e1 - q[2], e3 = e2 - q[4];
  const add = ([x, z]: [number, number], l: number, e: number): [number, number] => [x + l * Math.cos(e * rad), z + l * Math.sin(e * rad)];
  const s: [number, number] = [0, link.base], w = add(add(s, link.upper, e1), link.fore, e2);
  return [[0, 0], s, add(s, link.upper, e1), w, add(w, link.hand, e3)];
}

/** Move every joint toward its target. The slowest joint sets the pace, so they arrive together. */
export function advance(at: number[], to: number[], dt: number, pace: number): number[] {
  const need = Math.max(...at.map((a, i) => Math.abs(to[i] - a) / (joints[i].rate * pace)));
  return need <= dt ? [...to] : at.map((a, i) => a + ((to[i] - a) * dt) / need);
}
