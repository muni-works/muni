// How a value feels under the hand. A drag is measured in "raw" travel; these turn
// travel into a value. Home has a small catch, and the last stretch before a limit
// takes twice the travel. The web and the native scale both use this file.
export interface Range { min: number; max: number; home: number }

/** On a joint drawn over 360 degrees: a 3 degree catch, stiff for the last 10. */
const sizes = (span: number) => ({ grip: span / 120, stiff: span / 36 });
export const clamp = (v: number, r: Range) => Math.max(r.min, Math.min(r.max, v));

export function feel(raw: number, r: Range, span: number): number {
  const { grip, stiff } = sizes(span), d = raw - r.home;
  let v = Math.abs(d) <= grip ? r.home : raw - Math.sign(d) * grip;
  if (r.max > r.home && v > r.max - stiff) v = r.max - stiff + (v - r.max + stiff) / 2;
  if (r.min < r.home && v < r.min + stiff) v = r.min + stiff + (v - r.min - stiff) / 2;
  return clamp(v, r);
}

/** The travel that would have given this value, so a new drag starts where the last one ended. */
export function unfeel(value: number, r: Range, span: number): number {
  const { grip, stiff } = sizes(span);
  let v = value;
  if (v === r.home) return v;
  if (r.max > r.home && v > r.max - stiff) v = r.max - stiff + (v - r.max + stiff) * 2;
  if (r.min < r.home && v < r.min + stiff) v = r.min + stiff + (v - r.min - stiff) * 2;
  return v + Math.sign(value - r.home) * grip;
}

/** Round to a step without leaving 0.30000000000000004 behind. */
export const snap = (v: number, step: number) => Number((Math.round(v / step) * step).toFixed(6));
/** The nearest 1, 2 or 5 step that keeps a scale to about forty marks. */
export function marks(span: number): number {
  const rough = span / 40, p = 10 ** Math.floor(Math.log10(rough)), n = rough / p;
  return p * (n <= 1 ? 1 : n <= 2 ? 2 : n <= 5 ? 5 : 10);
}
