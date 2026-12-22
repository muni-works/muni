// The shop's Worker. Static pages are served by Workers assets without running this; only /api/*
// reaches it (run_worker_first in wrangler.jsonc).
//
//   POST /api/subscribe  join the email list (subscribe.ts); GET /api/unsubscribe?t= leaves it
//   POST /api/quote      pay by invoice / PO (quote.ts): stored, and sent through Stripe Invoicing with INVOICES "1"
//   POST /api/checkout   Stripe Checkout (checkout.ts), only when ORDERS_OPEN is "1"
//
// Secrets: TURNSTILE_SECRET, and STRIPE_SECRET_KEY once orders open (`wrangler secret put`, or
// .dev.vars locally). Never in git.
import { checkout } from "./checkout";
import { quote } from "./quote";
import { subscribe, unsubscribe } from "./subscribe";
import { page, type Env } from "./shared";

export default {
  async fetch(req: Request, env: Env): Promise<Response> {
    const url = new URL(req.url);
    const post = req.method === "POST";
    if (url.pathname === "/api/subscribe") return post ? subscribe(req, env) : Response.redirect(new URL("/", req.url).toString(), 303);
    if (url.pathname === "/api/unsubscribe") return unsubscribe(req, env);
    if (url.pathname === "/api/quote") return post ? quote(req, env) : Response.redirect(new URL("/", req.url).toString(), 303);
    if (url.pathname === "/api/checkout" && env.ORDERS_OPEN === "1")
      return post ? checkout(req, env) : Response.redirect(new URL("/", req.url).toString(), 303);
    return page(404, "Not found", "No page at this address.");
  },
};
