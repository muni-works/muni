// Checks every product against schema/product.schema.json, and that each claim's source exists
// and each lead time is ordered. Runs before every build.
import { existsSync, readFileSync } from "node:fs";
import Ajv2020 from "ajv/dist/2020.js";
import addFormats from "ajv-formats";
import { loadProducts, cites, LOCKED_PRICES } from "../src/lib/products";

const schema = JSON.parse(readFileSync("schema/product.schema.json", "utf8"));
const ajv = new Ajv2020({ allErrors: true });
(addFormats as unknown as (a: unknown) => void)(ajv);
const check = ajv.compile(schema);

const problems: string[] = [];
const warnings: string[] = [];
/** bakes known to predate the design (re-bake from rose to clear): their joint mismatches warn instead of failing */
const STALE_BAKES = new Set(["lymb-max", "lymb-mini"]);
const skus = new Set<string>();
const all = loadProducts();
for (const p of all) {
  // only Cam's locked prices reach a page; a proposed price belongs in a YAML comment
  if (p.price && LOCKED_PRICES[p.sku] !== p.price.amount)
    problems.push(`${p.sku}: price ${p.price.amount} isn't a locked price (src/lib/products.ts LOCKED_PRICES); put proposals in a comment`);
  for (const r of p.related ?? []) if (!all.some((q) => q.sku === r)) problems.push(`${p.sku}: related names unknown sku "${r}"`);
  for (const s of p.stats ?? []) if (!(s.spec in (p.specs ?? {}))) problems.push(`${p.sku}: stats names unknown spec "${s.spec}"`);
  if (!check(p)) for (const e of check.errors ?? []) problems.push(`${p.sku ?? "?"}: ${e.instancePath} ${e.message}`);
  if (skus.has(p.sku)) problems.push(`${p.sku}: duplicate sku`);
  skus.add(p.sku);
  for (const c of cites(p)) if (!p.sources?.[c.source]) problems.push(`${p.sku}: cites unknown source "${c.source}" ("${c.quote}")`);
  for (const g of p.datasheet ?? [])
    for (const r of g.rows) if (r.spec && !(r.spec in (p.specs ?? {}))) problems.push(`${p.sku}: datasheet "${g.title}" names unknown spec "${r.spec}"`);
  for (const j of p.joints ?? [])
    if (p.actuator_specs && !p.actuator_specs[j.actuator]) problems.push(`${p.sku}: no actuator_specs for "${j.actuator}"`);
  for (const c of p.colorways ?? [])
    for (const img of c.images) if (!existsSync(`public${img.src}`)) problems.push(`${p.sku}: missing image public${img.src}`);
  // the motors on the page must be the motors in the 3D model beside them: the baked scene's actuators (from rose)
  // against the joints table. A bake older than the design is a warning (re-bake it); a newer one is an error
  // (update the YAML from rose, with a quote).
  const scenePath = p.family ? `public/scenes/${p.family}/${p.sku.replace(`${p.family}-`, "")}/scene.json` : "";
  if (p.joints?.length && scenePath && existsSync(scenePath)) {
    const sc = JSON.parse(readFileSync(scenePath, "utf8")) as { source?: { arm?: string }; actuators?: { joint: string; model: string }[] };
    const baked = new Map((sc.actuators ?? []).map((a) => [a.joint.split("_")[0], a.model]));
    const off = p.joints
      .filter((j) => baked.has(j.id) && !j.actuator.replace(/EduLite 0?/, "EL0").endsWith(baked.get(j.id)!))
      .map((j) => `${j.id} page ${j.actuator}, 3D ${baked.get(j.id)}`);
    if (off.length) {
      const msg = `${p.sku}: joints differ from the baked scene (rose ${sc.source?.arm ?? "?"}): ${off.join("; ")}`;
      (STALE_BAKES.has(p.sku) ? warnings : problems).push(msg);
    }
  }
  const lt = p.lead_time_weeks;
  if (lt && lt.min > lt.max) problems.push(`${p.sku}: lead_time_weeks min > max`);
}

if (warnings.length) console.warn(warnings.map((w) => `warning: ${w}`).join("\n"));
if (problems.length) {
  console.error(problems.join("\n"));
  process.exit(1);
}
console.log(`validate: ${skus.size} product(s) ok`);
