// The machine-readable catalog: what /products.json, /products/<sku>.json and /llms.txt say.
// Built from the same YAML as the pages.
import { products, productHref, STATUS_LABEL, CONTACT_EMAIL, CHECKOUT, buyable, batchNow, type Product } from "./products";

export const SITE_URL = "https://muni.works";
const abs = (path: string) => new URL(path, SITE_URL).toString();

export const productJson = (p: Product) => ({
  sku: p.sku,
  name: p.name,
  line: p.line,
  summary: p.summary,
  url: abs(productHref(p.sku)),
  status: p.status,
  status_label: STATUS_LABEL[p.status],
  price: p.price,
  deposit_pct: p.deposit_pct,
  lead_time_weeks: p.lead_time_weeks,
  ships_to: p.ships_to,
  shipping_usd: p.shipping_usd ?? null,
  colorways: p.colorways.map((c) => ({ id: c.id, name: c.name, note: c.note, images: c.images.map((i) => ({ src: i.src, url: abs(i.src), alt: i.alt })) })),
  joints: p.joints ?? [],
  actuators: p.actuators ?? [],
  specs: p.specs,
  sources: p.sources,
  how_to_buy: !buyable(p) ? null : {
    method: "checkout",
    endpoint: abs(CHECKOUT),
    request: "POST application/x-www-form-urlencoded: sku, colorway (one of colorways[].id)",
    response: "303 redirect to a Stripe Checkout page, where a person pays",
    note: p.status === "preorder" ? `Preorder: paid in full at checkout, ships ${p.lead_time_weeks ? `${p.lead_time_weeks.min}-${p.lead_time_weeks.max} weeks after purchase` : "in the order placed"}.` : "In stock: ships within days.",
    batch: batchNow(p),
  },
  contact: CONTACT_EMAIL,
  terms_url: abs("/terms/"),
});

export const catalogJson = () => ({
  seller: { name: "Municipal Robotics", url: "https://muni.works" },
  currency: "USD",
  products: products.map((p) => ({
    sku: p.sku,
    name: p.name,
    status: p.status,
    price: p.price,
    url: abs(productHref(p.sku)),
    json: abs(`/products/${p.sku}.json`),
  })),
});

export const llmsTxt = () =>
  [
    "# Municipal Robotics shop",
    "",
    "> Robot arms from Municipal Robotics, sold direct. Every spec carries a source and an exact quote; `kind` says whether it is measured or from the design (modelled, derived).",
    "",
    products.some(buyable)
      ? `To buy: POST sku and colorway to ${abs(CHECKOUT)}; it redirects to Stripe Checkout, where a person pays. Questions: ${CONTACT_EMAIL}.`
      : `Nothing is for sale yet. Questions: ${CONTACT_EMAIL}.`,
    "",
    "## Catalog",
    "",
    `- [products.json](${abs("/products.json")}): every product, price and status`,
    ...products.map(
      (p) => `- [${p.name}](${abs(`/products/${p.sku}.json`)}): ${p.line}, ${p.price ? `${p.price.currency} ${p.price.amount}` : "no price yet"}, ${STATUS_LABEL[p.status].toLowerCase()}`,
    ),
    "",
    "## Terms",
    "",
    `- [Terms](${abs("/terms/")})`,
    "",
  ].join("\n");
