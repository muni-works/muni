// Products, read from data/products/*.yaml at build time. The YAML is the source of truth for
// price, status and specs; pages and the JSON files only ever show what is here.
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import { parse } from "yaml";
import { ORDERS_OPEN } from "./flags";

export type Claim = {
  value: number;
  unit: string;
  label?: string;
  kind: "measured" | "modelled" | "derived" | "claimed";
  source: string;
  quote: string;
  note?: string;
};
/** a source: a public page (url), or a design file that isn't public yet (ref: repo @ commit, path) */
export type Source = { url?: string; ref?: string; type: "vendor" | "independent" | "design"; retrieved: string };
export interface Colorway {
  id: string;
  name: string;
  swatch: string;
  note?: string;
  images: { src: string; alt: string }[];
}
/** a number one source states, with its exact quote */
export type Cite = { value: number; unit: string; source: string; quote: string };
/** a datasheet row: a spec's first claim (`spec`), or a value with its own source and quote */
export interface SheetRow {
  /** `joints`: replaced at load by one row per actuator model, counted from the joints table */
  counts?: "joints";
  spec?: string;
  kind?: Claim["kind"];
  label?: string;
  value?: string | number;
  unit?: string;
  source?: string;
  quote?: string;
  note?: string;
}
/** the shop's sections, in the order they're shown, Unitree-store style */
export const CATEGORIES = [
  { id: "robots", name: "Robots", line: "Arms you can buy now, and the robots they were built for." },
  { id: "tools", name: "Tools", line: "What goes on the end of an arm." },
  { id: "electronics", name: "Electronics", line: "The boards and batteries that run our robots, and yours." },
] as const;
export type Category = (typeof CATEGORIES)[number]["id"];

/** how a live 3D scene shows a chapter: camera azimuth and elevation, joint angles in degrees, a tool */
export interface ChapterStage {
  view?: [number, number];
  joints?: Record<string, number>;
  tool?: string | null;
}

export interface Product {
  sku: string;
  category: Category;
  order?: number;
  family?: string;
  /** the size a family page opens on, when no size has the family's own sku */
  head?: boolean;
  /** numbered batches: the current one, its size, units sold (manual, from Stripe for now) */
  batch?: { number: number; size: number; sold: number; next_size?: number | { min: number; max: number }; shared?: boolean };
  size?: { name: string; note: string };
  picker?: string;
  name: string;
  line: string;
  summary: string;
  status: "preorder" | "in_stock" | "sold_out" | "coming_soon" | "in_design" | "concept";
  shipping_usd?: number | null;
  pitch?: string;
  price: { amount: number; currency: "USD" } | null;
  statement?: string;
  figures_note?: string;
  image_caption?: string;
  deposit_pct: number | null;
  lead_time_weeks: { min: number; max: number } | null;
  ships_to: string[];
  actuators?: string[];
  colorways: Colorway[];
  highlights?: { title: string; text: string; image?: number; stage?: ChapterStage }[];
  /** a short loop for the page (muted, autoplays unless reduced motion); source is a provenance note, not shown */
  video?: { src: string; poster: string; title: string; text?: string; source?: string };
  joints?: { id: string; name: string; actuator: string; range?: string }[];
  joints_sources?: { source: string; quote: string }[];
  documents?: { title: string; url: string; note?: string }[];
  faq?: { q: string; a: string }[];
  specs: Record<string, Claim[]>;
  actuator_specs?: Record<string, Record<string, Cite>>;
  datasheet?: { title: string; rows: SheetRow[] }[];
  sources: Record<string, Source>;
  /** the big numbers under the statement: spec keys and the words under each */
  stats?: { spec: string; words: string }[];
  /** where the design stands, so the page reads as alive while it grows */
  progress?: { updated: string; steps: { title: string; state: "done" | "now" | "next"; note?: string }[] };
  /** what comes in the box */
  in_box?: { name: string; note?: string; image?: string; sku?: string; included?: boolean }[];
  /** skus shown under "Goes with" */
  related?: string[];
  /** a robot body shown live in 3D (a static bake), with arms on its mounts: the page's stage instead of an arm scene */
  /** a tool shown live in 3D on an arm: that arm's baked scene, wearing this tool at rest */
  arm3d?: { scene: string; tool: string; colorway?: string };
  live3d?: { scene: string; view?: [number, number]; arms: { mount: string; scene: string; tool?: string; colorway?: string }[] };
  /** for a tool or add-on: the skus it fits */
  fits?: string[];
  /** the configurator's add-on steps after size and color */
  configure?: Configure;
}

export interface ConfigOption {
  sku?: string;
  none?: boolean;
  included?: boolean;
  orderable?: boolean;
  name?: string;
  note?: string;
  max?: number;
  needs?: string[];
  needs_source?: string;
  show?: { spec: string; label: string }[];
  points?: string[];
}
export interface Configure {
  basis?: Record<string, number>;
  basis_source?: string;
  targets?: string[];
  main_show?: { spec: string; label: string }[];
  steps: { id: string; name: string; title?: string; pick: "one" | "many"; intro?: string; default?: string; recommend?: string; why?: string; options: ConfigOption[] }[];
}

export const DATA_DIR = join(process.cwd(), "data/products");

/** what a joint is called in a sentence ("RS04 at the base, shoulder and elbow") */
const JOINT_WORD: Record<string, string> = { J1: "base", J2: "shoulder", J3: "upper-arm roll", J4: "elbow", J5: "wrist roll", J6: "wrist", J7: "tool" };
/** "2× RobStride RS04" -> { model: "RobStride RS04", n: 2 } */
const motorOf = (a: string) => {
  const m = /^(\d+)\s*×\s*(.+)$/.exec(a);
  return m ? { model: m[2], n: +m[1] } : { model: a, n: 1 };
};
const and = (xs: string[]) => (xs.length < 2 ? xs.join("") : `${xs.slice(0, -1).join(", ")} and ${xs.at(-1)}`);

/** The joints table is the one place a product's motors are written. What's said about them elsewhere is made
 *  from it here, so a motor change is one edit: the datasheet's per-model counts (`{ counts: joints }`) and the
 *  `{motors}` sentence in the chapters ("RS04 at the base, shoulder and elbow, RS02 at the wrist"). */
const derive = (p: Product): Product => {
  const joints = p.joints ?? [];
  if (!joints.length) return p;
  const models = [...new Set(joints.map((j) => motorOf(j.actuator).model))];
  const short = (m: string) => m.replace(/^RobStride\s+/, "");
  const motors = models
    .map((m) => `${short(m)} at the ${and(joints.filter((j) => motorOf(j.actuator).model === m).map((j) => JOINT_WORD[j.id] ?? j.name.toLowerCase()))}`)
    .join(", ");
  // a count row cites the latest joints source that names the model (the newest change to it), else the first
  const cite = (m: string) => [...(p.joints_sources ?? [])].reverse().find((c) => c.quote.includes(short(m))) ?? p.joints_sources?.[0];
  const counts = (): SheetRow[] =>
    models.map((m) => {
      const on = joints.filter((j) => motorOf(j.actuator).model === m);
      const n = on.reduce((t, j) => t + motorOf(j.actuator).n, 0);
      const c = cite(m);
      return { label: m, value: `${n} (${on.map((j) => j.id).join(", ")})`, kind: "derived", source: c?.source, quote: c?.quote };
    });
  return {
    ...p,
    datasheet: p.datasheet?.map((g) => ({ ...g, rows: g.rows.flatMap((r) => (r.counts === "joints" ? counts() : [r])) })),
    highlights: p.highlights?.map((h) => ({ ...h, text: h.text.replace("{motors}", motors) })),
  };
};

export const loadProducts = (): Product[] =>
  readdirSync(DATA_DIR)
    .filter((f) => f.endsWith(".yaml"))
    .map((f) => derive(parse(readFileSync(join(DATA_DIR, f), "utf8")) as Product))
    .sort((a, b) => (a.order ?? 99) - (b.order ?? 99) || a.sku.localeCompare(b.sku));

export const products = loadProducts();

/** the spec labels a product page shows, in order; a key with no claim shows the muted dot */
export const SPEC_LABELS: Record<string, string> = {
  dof: "Axes",
  reach_mm: "Reach",
  payload_kg: "Payload, straight out, at the flange",
  mass_kg: "Arm mass",
  repeatability_mm: "Repeatability",
  sag_mm: "Sag at full reach",
};

export const STATUS_LABEL: Record<Product["status"], string> = {
  preorder: "Preorder",
  in_stock: "In stock",
  sold_out: "Sold out",
  coming_soon: "Coming soon",
  in_design: "In design",
  concept: "Concept",
};

/** products that can be bought now through Stripe Checkout: only once orders open */
export const buyable = (p: Product): p is Product & { price: NonNullable<Product["price"]> } =>
  ORDERS_OPEN && (p.status === "preorder" || p.status === "in_stock") && p.price !== null;


/** unbuilt products (Rose, Frog): not for sale, shown apart from the arms */
export const later = (p: Product) => p.status === "in_design" || p.status === "concept";

/** products the shop leads with: the ones for sale */
export const offered = (p: Product) => buyable(p);

export const KIND_LABEL: Record<Claim["kind"], string> = {
  measured: "measured on a built arm",
  modelled: "model output, not yet measured",
  derived: "worked out from the design",
  claimed: "stated by the maker",
};

/** the one-word kind shown beside every figure */
export const KIND_SHORT: Record<Claim["kind"], string> = {
  measured: "measured",
  modelled: "modelled",
  derived: "derived",
  claimed: "maker's figure",
};

/** the only prices the shop may show (Cam, LOCKED 2026-12-16); validate.ts fails on any other */
export const LOCKED_PRICES: Record<string, number> = {
  "lymb-mini": 1999,
  "lymb-pro": 2999,
  "lymb-max": 3999,
  nerv: 249,
  kywy: 999, // LOCKED by Cam 2026-12-16; in_design, not for sale yet
  "nogn-mini": 599, // LOCKED by Cam 2026-12-16, module fitted; mini not orderable until the RK1 pin check
  "nogn-pro": 899,
  "nogn-max": 1699,
  gryp: 399, // LOCKED by Cam 2026-12-16; in_design until the configurator opens it to ship with an arm
  "gryp-mini": 299, // LOCKED by Cam 2026-12-16; not orderable until it is drawn
  knub: 49, // LOCKED by Cam 2026-12-16: one comes in the box with every Lymb; $49 for a spare or another size
};

/** a claim's value for display: kg keeps one decimal, so a 1.0 kg rating doesn't read as "1" */
export const fmt = (c: Pick<Claim, "value" | "unit">) =>
  c.unit === "kg" && Number.isInteger(c.value) ? c.value.toFixed(1) : String(c.value);

export const usd = (n: number) =>
  new Intl.NumberFormat("en-US", { style: "currency", currency: "USD", maximumFractionDigits: 0 }).format(n);

export const leadTime = (p: Product) =>
  p.lead_time_weeks ? `${p.lead_time_weeks.min}–${p.lead_time_weeks.max} weeks` : null;

/** every (source, quote) a product cites, in page order: specs, joints, actuators, datasheet */
export const cites = (p: Product): { source: string; quote: string }[] => [
  ...Object.values(p.specs).flat(),
  ...(p.joints_sources ?? []),
  ...Object.values(p.actuator_specs ?? {}).flatMap((m) => Object.values(m)),
  ...(p.datasheet ?? []).flatMap((g) => g.rows.filter((r): r is SheetRow & { source: string; quote: string } => !!r.source && !!r.quote)),
];

/** every quote a product takes from one source */
export const quotesFrom = (p: Product, key: string) => [...new Set(cites(p).filter((c) => c.source === key).map((c) => c.quote))];

/** source keys in first-use order, numbered from 1, for the small source marks */
export const sourceNumbers = (p: Product) =>
  Object.fromEntries([...new Set(cites(p).map((c) => c.source))].map((k, i) => [k, i + 1]));

/** the sizes sold on one page (Lymb Mini, Lymb Pro, Lymb Max), in order; a product without a family is its own */
export const familyOf = (p: Product): Product[] =>
  p.family
    ? products
        .filter((q) => q.family === p.family)
        .sort((a, b) => (a.price?.amount ?? 0) - (b.price?.amount ?? 0) || (a.order ?? 99) - (b.order ?? 99))
    : [p];

/** a family's head: the member whose sku is the family's name, else its first size */
export const headOf = (p: Product): Product => {
  const fam = familyOf(p);
  return fam.find((q) => q.head) ?? fam.find((q) => q.sku === p.family) ?? fam[0];
};

/** the name a page or card shows: a family page is named after its family ("Frog", not "Frog Mini") */
export const pageName = (p: Product) =>
  p.family && headOf(p) === p && p.sku !== p.family ? p.family.charAt(0).toUpperCase() + p.family.slice(1) : p.name;

/** products with a page of their own: a family shows once, as its head */
export const listed = products.filter((p) => !p.family || headOf(p) === p);

/** a product's page path: a family's page is named after the family */
export const pagePath = (p: Product) => `/products/${p.family ?? p.sku}/`;

/** a size's link goes to its family's page with the size picked */
export const productHref = (sku: string) => {
  const p = products.find((q) => q.sku === sku);
  if (!p) return `/products/${sku}/`;
  return p.family && headOf(p) !== p ? `${pagePath(p)}?size=${sku}` : pagePath(p);
};

/** a page with options to pick (sizes or colors) and something for sale gets its own configurator,
 *  /products/<family>/configure/, Apple / Tesla style: the product page tells, the configurator sells */
export const configurable = (p: Product) => {
  const fam = familyOf(p).filter(buyable);
  return fam.length > 1 || fam.some((q) => q.colorways.length > 1);
};

/** the configurator's address, with a size (and color) picked */
export const configHref = (p: Product, sku?: string, color?: string) => {
  const u = `${pagePath(p)}configure/`;
  const q = new URLSearchParams();
  if (sku) q.set("size", sku);
  if (color) q.set("color", color);
  return q.size ? `${u}?${q}` : u;
};

/** the lowest price in a family, for "From $1,999" */
export const fromPrice = (p: Product) => {
  const prices = familyOf(p).flatMap((q) => (q.price ? [q.price.amount] : []));
  return prices.length ? Math.min(...prices) : null;
};

/** a product's batch: its own, or its family's shared one */
export const batchOf = (p: Product) => p.batch ?? (p.family ? familyOf(p).find((q) => q.batch?.shared)?.batch : undefined);

/** the batch on sale now: when the current one is full, the next one (next_size, its low end) */
export const batchNow = (p: Product) => {
  const b = batchOf(p);
  if (!b) return null;
  if (b.sold < b.size) return { number: b.number, size: b.size, left: b.size - b.sold };
  const next = typeof b.next_size === "object" ? b.next_size.min : b.next_size ?? b.size;
  return { number: b.number + 1, size: next, left: Math.max(0, next - (b.sold - b.size)) };
};

/** when it ships: in stock ships within days; a preorder within its lead time */
export const shipWords = (p: Product) =>
  p.status === "in_stock" ? "within days" : p.lead_time_weeks ? `${p.lead_time_weeks.min}–${p.lead_time_weeks.max} weeks after you order` : null;

export const CONTACT_EMAIL = "info@muni.works";

/** the Municipal Robotics Discord (Cam, 2026-12-16), always through chat.muni.works (a 302 to the invite, so the invite can change); never the raw discord.gg link */
export const DISCORD = "https://chat.muni.works";

/** the checkout endpoint (worker/index.ts): POST sku and colorway, it answers with a redirect to Stripe */
export const CHECKOUT = "/api/checkout";
