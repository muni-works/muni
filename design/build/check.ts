/**
 * Check: every theme meets its contrast promises (WCAG 2.x).
 *   text, label, ok, warn, fault, info, caret on bg and surface  ≥ 4.5
 *   sel-ink on sel                                              ≥ 4.5
 *   sel against bg (a shape, 1.4.11)                            ≥ 3
 *   text on raised, hover and press; label and fault on raised  ≥ 4.5
 *   edge (control outlines, 1.4.11) on bg, surface and raised   ≥ 3
 * Usage: npm run check   (exits 1 on any failure)
 */
import { themes, type ThemeName } from "../tokens/foundation";

const lin = (c: number) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
const lum = (hex: string) => {
  const n = parseInt(hex.slice(1, 7), 16);
  return 0.2126 * lin(((n >> 16) & 255) / 255) + 0.7152 * lin(((n >> 8) & 255) / 255) + 0.0722 * lin((n & 255) / 255);
};
export const contrast = (a: string, b: string) => {
  const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p);
  return (x + 0.05) / (y + 0.05);
};

let failed = 0;
for (const name of Object.keys(themes) as ThemeName[]) {
  const t = themes[name];
  const rows: [string, string, string, number][] = [];
  for (const role of ["text", "label", "ok", "warn", "fault", "info", "caret"] as const) {
    rows.push([role, t[role], "bg", 4.5], [role, t[role], "surface", 4.5]);
  }
  rows.push(["sel-ink", t["sel-ink"], "sel", 4.5], ["sel", t.sel, "bg", 3]);
  for (const on of ["raised", "hover", "press"]) rows.push(["text", t.text, on, 4.5]);
  for (const role of ["label", "fault"] as const) rows.push([role, t[role], "raised", 4.5]);
  for (const on of ["bg", "surface", "raised"]) rows.push(["edge", t.edge, on, 3]);
  const out: string[] = [];
  for (const [role, fg, on, min] of rows) {
    const r = contrast(fg, t[on as keyof typeof t]);
    const ok = r >= min;
    if (!ok) failed++;
    out.push(`${ok ? " " : "✗"} ${role.padEnd(8)} on ${on.padEnd(8)} ${r.toFixed(2).padStart(5)}:1 (≥${min})`);
  }
  console.log(`${name}\n${out.join("\n")}\n`);
}
if (failed) {
  console.error(`${failed} contrast failure(s)`);
  process.exit(1);
}
console.log("all contrast checks pass");
