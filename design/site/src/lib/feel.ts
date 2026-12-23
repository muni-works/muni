// How a joint feels under the hand. A drag is measured in "raw" degrees of travel;
// these turn travel into an angle. Zero has a small catch, and the last few degrees
// before a limit take twice the travel.
import type { Joint } from "./arm";
const CATCH = 3, STIFF = 10;

export function feel(raw: number, j: Joint): number {
  let v = Math.abs(raw) <= CATCH ? 0 : raw - Math.sign(raw) * CATCH;
  if (v > j.max - STIFF) v = j.max - STIFF + (v - j.max + STIFF) / 2;
  if (v < j.min + STIFF && j.min < 0) v = j.min + STIFF + (v - j.min - STIFF) / 2;
  return Math.max(j.min, Math.min(j.max, v));
}

/** The travel that would have given this angle, so a new drag starts where the last one ended. */
export function unfeel(v: number, j: Joint): number {
  if (v > j.max - STIFF) v = j.max - STIFF + (v - j.max + STIFF) * 2;
  if (v < j.min + STIFF && j.min < 0) v = j.min + STIFF + (v - j.min - STIFF) * 2;
  return v === 0 ? 0 : v + Math.sign(v) * CATCH;
}
