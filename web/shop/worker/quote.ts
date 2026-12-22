// POST /api/quote: pay by invoice or PO (labs, companies). Always stored in D1 (`quotes`). With
// INVOICES "1" and STRIPE_SECRET_KEY, it also drafts a Stripe invoice (net 30) for someone to check and
// send from the Stripe Dashboard; nothing is emailed automatically, since anyone can fill in the form.
// Fields: email, name, organization, sku, colorway, quantity (1-50), po_number, note,
// cf-turnstile-response, and the honeypot "website".
import { guard, now, validEmail } from "./guard";
import { page, product, type Env } from "./shared";
import { loadSetup, readOrder, type Line } from "./setup";

const MAX_QTY = 50;
const done = (req: Request) => Response.redirect(new URL("/invoice/", req.url).toString(), 303);

const stripe = async (env: Env, path: string, params: Record<string, string | number | undefined>) => {
  const body = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== "") body.append(k, String(v));
  const r = await fetch(`https://api.stripe.com/v1/${path}`, {
    method: "POST",
    headers: { authorization: `Bearer ${env.STRIPE_SECRET_KEY}`, "content-type": "application/x-www-form-urlencoded" },
    body,
  });
  const j = (await r.json()) as { id?: string; error?: { message?: string } };
  if (!r.ok || !j.id) throw new Error(`stripe ${path}: ${r.status} ${j.error?.message ?? ""}`);
  return j.id;
};

export async function quote(req: Request, env: Env): Promise<Response> {
  if (!env.DB || !env.TURNSTILE_SECRET) return page(503, "Invoices aren't open yet", "Write to us instead, and we'll send one.");
  const form = await req.formData().catch(() => null);
  if (!form) return page(400, "That didn't come through", "Try again.");
  const field = (k: string) => String(form.get(k) ?? "").trim();
  if (field("website")) return done(req); // the honeypot

  // from the configurator: the main product plus add-ons, checked against the family's rules
  let extras: Line[] = [];
  let setupNote = "";
  if (field("family")) {
    const s = await loadSetup(env, req.url, field("family"));
    if (!s) return page(404, "Unknown product", "That product isn't in the shop.");
    const o = readOrder(s, form);
    if ("error" in o) return page(409, "That setup can't be invoiced", o.error);
    extras = o.lines.slice(1);
    setupNote = [...o.lines.map((l) => `${l.sku}${l.qty > 1 ? ` x${l.qty}` : ""}`), ...o.notes].join(" + ");
    form.set("sku", o.main.sku);
    form.set("colorway", o.main.colorway);
  }
  const p = await product(env, req.url, field("sku"));
  if (!p) return page(404, "Unknown product", "That product isn't in the shop.");
  if ((p.status !== "preorder" && p.status !== "in_stock") || !p.price) return page(409, `${p.name} isn't for sale yet`, "It can't be invoiced.");
  const email = field("email").toLowerCase();
  if (!validEmail(email)) return page(400, "Check your email address", "That doesn't look like an email address.");
  const name = field("name").slice(0, 200);
  const organization = field("organization").slice(0, 200);
  if (!name || !organization) return page(400, "Two fields to fill", "An invoice needs your name and your organization.");
  const qty = Number(field("quantity") || "1");
  if (!Number.isInteger(qty) || qty < 1 || qty > MAX_QTY) return page(400, "Check the quantity", `Between 1 and ${MAX_QTY}.`);
  const colorway = (p.colorways.find((c) => c.id === field("colorway")) ?? p.colorways[0]).id;
  const po = field("po_number").slice(0, 100) || null;
  const note = [setupNote && `Setup, per unit: ${setupNote}`, field("note")].filter(Boolean).join("\n").slice(0, 2000) || null;
  const blocked = await guard(req, env, field("cf-turnstile-response"));
  if (blocked) return blocked;

  const unit = Math.round(p.price.amount);
  const row = await env.DB.prepare(
    `INSERT INTO quotes (email, name, organization, sku, colorway, quantity, unit_usd, po_number, note, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id`,
  ).bind(email, name, organization, p.sku, colorway, qty, unit, po, note, now()).first<{ id: number }>();

  if (env.INVOICES !== "1" || !env.STRIPE_SECRET_KEY) return done(req);
  try {
    const meta = { "metadata[sku]": p.sku, "metadata[colorway]": colorway, "metadata[quote]": row?.id };
    const customer = await stripe(env, "customers", { email, name, description: organization, "metadata[organization]": organization });
    const invoice = await stripe(env, "invoices", {
      customer,
      collection_method: "send_invoice",
      days_until_due: 30,
      pending_invoice_items_behavior: "exclude",
      "custom_fields[0][name]": po ? "PO number" : undefined,
      "custom_fields[0][value]": po ?? undefined,
      "automatic_tax[enabled]": env.STRIPE_TAX === "1" ? "true" : undefined,
      description: `${p.status === "in_stock" ? "In stock. Ships within days of payment" : p.lead_time_weeks ? `Preorder. Ships ${p.lead_time_weeks.min}–${p.lead_time_weeks.max} weeks after payment` : "Preorder"}, crated and insured${p.shipping_usd === 0 ? ", shipping included in the US" : ""}.`,
      ...meta,
    });
    await stripe(env, "invoiceitems", {
      customer,
      invoice,
      currency: p.price.currency.toLowerCase(),
      unit_amount_decimal: unit * 100,
      quantity: qty,
      description: `${p.name}, ${colorway}`,
      ...meta,
    });
    for (const l of extras)
      await stripe(env, "invoiceitems", {
        customer,
        invoice,
        currency: "usd",
        unit_amount_decimal: Math.round(l.unit * 100),
        quantity: l.qty * qty,
        description: `${l.name}, ships with the ${p.name}`,
        ...meta,
      });
    await env.DB.prepare("UPDATE quotes SET stripe_invoice = ? WHERE id = ?").bind(invoice, row?.id).run();
    return done(req); // drafted in Stripe; sent by hand after a check
  } catch (e) {
    console.error("invoice failed", (e as Error).message);
    return done(req); // the request is stored; the invoice goes out by hand
  }
}
