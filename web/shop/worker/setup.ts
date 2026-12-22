// A configurator order, checked against /products/<family>/configure.json (built from the YAML): the
// main product, then one pick per "one" step and quantities for "many" steps. Prices come from that
// file, never from the form. Used by checkout.ts and quote.ts.
import type { Env } from "./shared";

interface Opt {
  key: string;
  sku: string | null;
  name: string;
  price: number | null;
  included: boolean;
  orderable: boolean;
  fits: string[] | null;
  max: number;
}
interface SetupJson {
  family: string;
  url: string;
  main: { sku: string; name: string; price: number; status: string; colorways: { id: string; name: string }[] }[];
  steps: { id: string; name: string; pick: "one" | "many"; default: string | null; options: Opt[] }[];
}

/** one line of the order: what Stripe charges for, and how it ships */
export interface Line {
  sku: string;
  name: string;
  unit: number;
  qty: number;
  /** ships with the main product rather than on its own lead time */
  with_main: boolean;
}
export interface Order {
  main: { sku: string; colorway: string; colorway_name: string };
  lines: Line[];
  /** included and chosen-but-free picks, for the record: "end: knub (in the box)" */
  notes: string[];
  url: string;
}

export const loadSetup = async (env: Env, base: string, family: string): Promise<SetupJson | null> => {
  if (!/^[a-z0-9-]+$/.test(family)) return null;
  const r = await env.ASSETS.fetch(new Request(new URL(`/products/${family}/configure.json`, base)));
  return r.ok ? ((await r.json()) as SetupJson) : null;
};

/** the order the form describes, or the reason it can't be placed */
export const readOrder = (s: SetupJson, form: FormData): Order | { error: string } => {
  const f = (k: string) => String(form.get(k) ?? "").trim();
  const m = s.main.find((x) => x.sku === f("sku"));
  if (!m) return { error: "Pick a size that's for sale." };
  const cw = m.colorways.find((c) => c.id === f("colorway")) ?? m.colorways[0];
  const lines: Line[] = [{ sku: m.sku, name: `${m.name}, ${cw.name.toLowerCase()}`, unit: m.price, qty: 1, with_main: false }];
  const notes: string[] = [];
  const fits = (o: Opt) => !o.fits || o.fits.includes(m.sku);
  for (const step of s.steps) {
    if (step.pick === "one") {
      const key = f(`step_${step.id}`) || step.default || "";
      const o = step.options.find((x) => x.key === key);
      if (!o) continue;
      if (!fits(o)) return { error: `${o.name} doesn't fit ${m.name}.` };
      if (!o.orderable) return { error: `${o.name} can't be ordered yet.` };
      if (o.included || !o.sku || !o.price) {
        notes.push(`${step.id}: ${o.name}${o.included ? " (in the box)" : ""}`);
        continue;
      }
      lines.push({ sku: o.sku, name: o.name, unit: o.price, qty: 1, with_main: true });
    } else {
      for (const o of step.options) {
        const q = Number(f(`step_${step.id}_${o.key}`) || "0");
        if (!q) continue;
        if (!Number.isInteger(q) || q < 0 || q > o.max) return { error: `Check the quantity of ${o.name}.` };
        if (!fits(o) || !o.orderable || !o.sku || !o.price) return { error: `${o.name} can't be ordered with ${m.name}.` };
        lines.push({ sku: o.sku, name: o.name, unit: o.price, qty: q, with_main: true });
      }
    }
  }
  // back to the configurator with this setup picked
  const u = new URL(s.url);
  u.searchParams.set("size", m.sku);
  u.searchParams.set("color", cw.id);
  for (const [k, v] of form) if (k.startsWith("step_") && String(v) && String(v) !== "0") u.searchParams.set(k.slice(5), String(v));
  return { main: { sku: m.sku, colorway: cw.id, colorway_name: cw.name }, lines, notes, url: u.toString() };
};
