// POST /api/subscribe: join the one email list. Not an order.
// Fields: email, consent ("yes"), source ("newsletter" | "for_sale"), sku (for for_sale),
// cf-turnstile-response, and the honeypot "website". GET /api/unsubscribe?t=<token> takes a row off.
import { listConsent } from "../src/lib/consent";
import { guard, hex, now, validEmail } from "./guard";
import { page, product, type Env } from "./shared";

const done = (req: Request, sku: string) =>
  Response.redirect(new URL(`/subscribed/${sku ? `?sku=${encodeURIComponent(sku)}` : ""}`, req.url).toString(), 303);

export async function subscribe(req: Request, env: Env): Promise<Response> {
  if (!env.DB || !env.TURNSTILE_SECRET) return page(503, "The list isn't open yet", "Please try again soon.");
  const form = await req.formData().catch(() => null);
  if (!form) return page(400, "That didn't come through", "Try again.");
  const field = (k: string) => String(form.get(k) ?? "").trim();
  if (field("website")) return done(req, field("sku")); // the honeypot

  const source = field("source") === "for_sale" ? "for_sale" : "newsletter";
  let name: string | null = null;
  let sku = "";
  if (source === "for_sale") {
    const p = await product(env, req.url, field("sku"));
    if (!p) return page(404, "Unknown product", "That product isn't in the shop.");
    sku = p.sku;
    name = p.name;
  }
  const email = field("email").toLowerCase();
  if (!validEmail(email)) return page(400, "Check your email address", "That doesn't look like an email address.");
  if (form.get("consent") !== "yes") return page(400, "One box to tick", "Tick the box that says we may email you.");
  const blocked = await guard(req, env, field("cf-turnstile-response"));
  if (blocked) return blocked;

  const at = now();
  const token = `u_${hex(crypto.getRandomValues(new Uint8Array(16)))}`;
  await env.DB.prepare(
    `INSERT INTO subscribers (email, source, sku, consent, token, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(email, source, sku) DO UPDATE SET consent = excluded.consent, updated_at = excluded.updated_at, removed_at = NULL`,
  ).bind(email, source, sku, listConsent(name), token, at, at).run();
  return done(req, sku);
}

export async function unsubscribe(req: Request, env: Env): Promise<Response> {
  const t = new URL(req.url).searchParams.get("t") ?? "";
  if (!env.DB || !/^u_[0-9a-f]{32}$/.test(t)) return page(400, "That link doesn't work", "Reply to any of our emails and we'll take you off.");
  const row = await env.DB.prepare("SELECT email FROM subscribers WHERE token = ?").bind(t).first<{ email: string }>();
  if (row) await env.DB.prepare("UPDATE subscribers SET removed_at = ? WHERE email = ? AND removed_at IS NULL").bind(now(), row.email).run();
  return page(200, "You're off the list", "We won't email you again. If that was a mistake, sign up again any time.");
}
