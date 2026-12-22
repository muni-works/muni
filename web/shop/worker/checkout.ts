// Stripe Checkout for when orders open: POST sku and colorway, answer 303 to Stripe's hosted page.
// index.ts routes here when ORDERS_OPEN is "1" (the default since 2026-12-16).
// Stripe is the order record: the session and its payment carry sku, colorway and preorder in
// metadata. No webhook yet; orders are read in the Stripe Dashboard.
import { page, product, type Env } from "./shared";
import { loadSetup, readOrder, type Line } from "./setup";

const MAX_QTY = 5;

/** Stripe's API takes form encoding with bracketed keys */
const form = (params: Record<string, string | number | boolean | undefined>) => {
  const f = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined) f.append(k, String(v));
  return f;
};

export async function checkout(req: Request, env: Env): Promise<Response> {
  if (!env.STRIPE_SECRET_KEY) return page(503, "Checkout is not open yet", "Please try again soon.");
  const data = await req.formData();
  const family = String(data.get("family") ?? "");
  // a configurator order: main product plus add-ons, re-checked against the family's rules
  let lines: Line[] | null = null;
  let setupNote = "";
  let back: string | null = null;
  if (family) {
    const s = await loadSetup(env, req.url, family);
    if (!s) return page(404, "Unknown product", "That product is not in the shop.");
    const o = readOrder(s, data);
    if ("error" in o) return page(409, "That setup can't be ordered", o.error);
    lines = o.lines;
    setupNote = [...o.lines.map((l) => `${l.sku}${l.qty > 1 ? ` x${l.qty}` : ""}`), ...o.notes].join(" + ").slice(0, 480);
    back = o.url;
    data.set("sku", o.main.sku);
    data.set("colorway", o.main.colorway);
  }
  const cw = String(data.get("colorway") ?? "");
  const p = await product(env, req.url, String(data.get("sku") ?? ""));
  if (!p) return page(404, "Unknown product", "That product is not in the shop.");
  if ((p.status !== "preorder" && p.status !== "in_stock") || !p.price)
    return page(409, `${p.name} isn't for sale yet`, "It can't be bought right now.");
  const color = p.colorways.find((c) => c.id === cw) ?? p.colorways[0];

  const site = env.SITE_URL.replace(/\/$/, "");
  const preorder = p.status === "preorder";
  const meta: Record<string, string> = { sku: p.sku, colorway: color.id, preorder: preorder ? "yes" : "no" };
  if (setupNote) meta.setup = setupNote;
  const params: Record<string, string | number | boolean | undefined> = {
    mode: "payment",
    success_url: `${site}/thanks/?session_id={CHECKOUT_SESSION_ID}`,
    cancel_url: back ?? p.url, // the configurator, or the product's page with its size picked
    customer_creation: "always",
    "line_items[0][quantity]": 1,
    "line_items[0][adjustable_quantity][enabled]": lines && lines.length > 1 ? undefined : true,
    "line_items[0][adjustable_quantity][minimum]": lines && lines.length > 1 ? undefined : 1,
    "line_items[0][adjustable_quantity][maximum]": lines && lines.length > 1 ? undefined : MAX_QTY,
    "line_items[0][price_data][currency]": p.price.currency.toLowerCase(),
    "line_items[0][price_data][unit_amount]": Math.round(p.price.amount * 100),
    "line_items[0][price_data][product_data][name]": `${p.name}, ${color.name.toLowerCase()}${preorder ? " (preorder)" : ""}`,
    "line_items[0][price_data][product_data][description]": preorder
      ? `Preorder, paid in full. ${p.lead_time_weeks ? `Ships ${p.lead_time_weeks.min}–${p.lead_time_weeks.max} weeks after purchase.` : "Ships in the order placed."}`
      : "In stock. Ships within days.",
    "phone_number_collection[enabled]": true,
    "automatic_tax[enabled]": env.STRIPE_TAX === "1" ? true : undefined,
  };
  // add-ons from the configurator: priced from configure.json, shipping with the main product
  (lines ?? []).slice(1).forEach((l, j) => {
    const i = j + 1;
    params[`line_items[${i}][quantity]`] = l.qty;
    params[`line_items[${i}][price_data][currency]`] = "usd";
    params[`line_items[${i}][price_data][unit_amount]`] = Math.round(l.unit * 100);
    params[`line_items[${i}][price_data][product_data][name]`] = `${l.name}${preorder ? " (preorder)" : ""}`;
    params[`line_items[${i}][price_data][product_data][description]`] = `Ships with your ${p.name}.`;
  });
  p.ships_to.forEach((c, i) => (params[`shipping_address_collection[allowed_countries][${i}]`] = c));
  if (p.shipping_usd !== null) {
    params["shipping_options[0][shipping_rate_data][type]"] = "fixed_amount";
    params["shipping_options[0][shipping_rate_data][fixed_amount][amount]"] = Math.round(p.shipping_usd * 100);
    params["shipping_options[0][shipping_rate_data][fixed_amount][currency]"] = "usd";
    params["shipping_options[0][shipping_rate_data][display_name]"] =
      p.shipping_usd === 0 ? "Crated and insured, included" : "Crated and insured";
  }
  for (const [k, v] of Object.entries(meta)) {
    params[`metadata[${k}]`] = v;
    params[`payment_intent_data[metadata][${k}]`] = v;
  }

  const r = await fetch("https://api.stripe.com/v1/checkout/sessions", {
    method: "POST",
    headers: { authorization: `Bearer ${env.STRIPE_SECRET_KEY}`, "content-type": "application/x-www-form-urlencoded" },
    body: form(params),
  });
  const s = (await r.json()) as { url?: string; error?: { message?: string } };
  if (!r.ok || !s.url) {
    console.error("stripe checkout failed", r.status, s.error?.message);
    return page(502, "Checkout didn't open", "Something went wrong on our side. Please try again in a minute.");
  }
  return Response.redirect(s.url, 303);
}

