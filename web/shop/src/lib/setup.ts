// The configurator's setup, built from a family's YAML: the main products (sizes), and the steps after
// size and color (end tool, controller, extras) with what each option costs, fits and whether it can be
// ordered. The page draws it, and /products/<family>/configure.json gives the Worker the same rules so
// checkout re-checks every item and never takes a price from the form.
import { products, productHref, familyOf, buyable, headOf, batchNow, configHref, shipWords, type Product, type ConfigOption } from "./products";
import { SITE_URL } from "./machine";

const bySku = (sku: string) => products.find((q) => q.sku === sku);

export interface SetupOption {
  key: string;
  sku: string | null;
  name: string;
  note?: string;
  price: number | null;
  included: boolean;
  orderable: boolean;
  fits: string[] | null;
  max: number;
  needs?: string[];
  needs_source?: string;
  /** payload left at the flange with this on, per main sku (kg), from the option's left_<size>_kg specs */
  left?: Record<string, number>;
  img?: string;
  /** sourced figures for the card, per main sku */
  facts?: Record<string, Fact[]>;
  points?: string[];
  /** the option's own page */
  href?: string;
}
export interface Fact {
  label: string;
  value: string;
}

const num = (v: number, unit: string) => `${Number.isInteger(v) ? v : v.toFixed(2).replace(/0$/, "")} ${unit}`;
/** figures from a product's own specs, so each carries its source and quote there */
const factsOf = (p: Product, show: { spec: string; label: string }[], size: string): Fact[] =>
  show.flatMap((s) => {
    const c = p.specs[s.spec.replace("<size>", size)]?.[0];
    return c ? [{ label: s.label, value: num(c.value, c.unit) }] : [];
  });

const sizeKey = (sku: string) => sku.split("-").pop()!; // lymb-pro -> pro

const option = (o: ConfigOption, mains: Product[]): SetupOption => {
  const p = o.sku ? bySku(o.sku) : undefined;
  if (o.sku && !p) throw new Error(`configure: no product ${o.sku}`);
  const left = p
    ? Object.fromEntries(mains.flatMap((m) => {
        const c = p.specs[`left_${sizeKey(m.sku)}_kg`]?.[0];
        return c ? [[m.sku, c.value]] : [];
      }))
    : undefined;
  return {
    key: o.none ? "none" : o.sku!,
    sku: o.sku ?? null,
    name: o.name ?? p?.name ?? "None",
    note: o.note,
    price: o.included || o.none ? 0 : p?.price?.amount ?? null,
    included: !!o.included,
    orderable: !!o.none || !!o.included || (!!p?.price && (buyable(p) || !!o.orderable)),
    fits: p?.fits ?? null,
    max: o.max ?? 1,
    needs: o.needs,
    needs_source: o.needs_source,
    left: left && Object.keys(left).length ? left : undefined,
    img: p?.colorways[0]?.images[0]?.src,
    facts: p && o.show ? Object.fromEntries(mains.map((m) => [m.sku, factsOf(p, o.show!, sizeKey(m.sku))])) : undefined,
    points: o.points,
    href: p ? productHref(p.sku) : undefined,
  };
};

export const setupOf = (p: Product) => {
  const head = headOf(p);
  const mains = familyOf(p).filter(buyable);
  const cfg = head.configure;
  return {
    family: p.family ?? p.sku,
    url: new URL(configHref(head), SITE_URL).toString(),
    main: mains.map((m) => ({
      sku: m.sku,
      name: m.name,
      size: m.size?.name ?? m.name,
      price: m.price!.amount,
      status: m.status,
      colorways: m.colorways.map((c) => ({ id: c.id, name: c.name })),
      lead_time_weeks: m.lead_time_weeks,
      ships: shipWords(m),
      shipping_usd: m.shipping_usd ?? null,
      ships_to: m.ships_to,
      batch: batchNow(m),
      facts: cfg?.main_show ? factsOf(m, cfg.main_show, sizeKey(m.sku)) : [],
    })),
    basis: cfg?.basis ?? null,
    basis_source: cfg?.basis_source ?? null,
    targets: cfg?.targets ?? [],
    steps: (cfg?.steps ?? []).map((s) => ({
      id: s.id,
      name: s.name,
      title: s.title ?? s.name,
      pick: s.pick,
      intro: s.intro,
      default: s.default ?? null,
      recommend: s.recommend ?? null,
      why: s.why,
      options: s.options.map((o) => option(o, mains)),
    })),
  };
};
export type Setup = ReturnType<typeof setupOf>;
