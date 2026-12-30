// The simulated arm behind the example console. What it shows is modeled, not measured.
import { joints } from "../../../components/limb/arm";

/** Move every joint toward its target. The slowest joint sets the pace, so they arrive together. */
export function advance(at: number[], to: number[], dt: number, pace: number): number[] {
  const need = Math.max(...at.map((a, i) => Math.abs(to[i] - a) / (joints[i].rate * pace)));
  return need <= dt ? [...to] : at.map((a, i) => a + ((to[i] - a) * dt) / need);
}
