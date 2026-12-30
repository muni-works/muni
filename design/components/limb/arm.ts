// Limb's six joints: degrees, and degrees per second. Lengths are in limb.ts, in mm.
export interface Joint { name: string; min: number; max: number; rate: number }
export const joints: Joint[] = [
  { name: "base", min: -170, max: 170, rate: 60 },
  { name: "shoulder", min: -60, max: 110, rate: 45 },
  { name: "elbow", min: 0, max: 150, rate: 60 },
  { name: "forearm", min: -180, max: 180, rate: 90 },
  { name: "wrist", min: -100, max: 110, rate: 90 },
  { name: "flange", min: -180, max: 180, rate: 120 },
];
export const home = [0, 20, 80, 0, 40, 0];
