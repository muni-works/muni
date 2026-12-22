// What the Worker's routes share: bindings, the built product JSON, and a plain HTML answer page.

export interface Env {
  ASSETS: { fetch: (req: Request | string) => Promise<Response> };
  DB?: D1Database;
  SITE_URL: string;
  /** "1": Stripe Checkout is on (the default since 2026-12-16) */
  ORDERS_OPEN?: string;
  /** required for /api/subscribe and /api/quote: Turnstile's secret (Cloudflare's test secret in .dev.vars) */
  TURNSTILE_SECRET?: string;
  STRIPE_SECRET_KEY?: string;
  /** "1" turns on Stripe Tax in Checkout; only once registered to collect tax */
  STRIPE_TAX?: string;
  /** "1": /api/quote also drafts a Stripe invoice (net 30) to send by hand; otherwise requests are only stored */
  INVOICES?: string;
}

export interface ProductJson {
  sku: string;
  name: string;
  /** the product's page, absolute, with ?size= for a size */
  url: string;
  status: "preorder" | "in_stock" | "sold_out" | "coming_soon" | "in_design" | "concept";
  price: { amount: number; currency: string } | null;
  ships_to: string[];
  shipping_usd: number | null;
  lead_time_weeks: { min: number; max: number } | null;
  colorways: { id: string; name: string; images: { src: string }[] }[];
}

const esc = (s: string) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

/** a small page in the shop's night colors; title and body are plain text */
export const page = (status: number, title: string, body: string) =>
  new Response(
    `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${esc(title)}</title>` +
      `<body style="font:16px/1.5 system-ui;background:#0b0907;color:#e8e1d2;max-width:560px;margin:80px auto;padding:0 20px">` +
      `<h1 style="font-weight:400">${esc(title)}</h1><p>${esc(body)}</p><p><a style="color:inherit" href="javascript:history.back()">Go back</a> · <a style="color:inherit" href="/">Shop</a></p>`,
    { status, headers: { "content-type": "text/html; charset=utf-8" } },
  );

/** the product as built from its YAML, or null if there is no such sku */
export const product = async (env: Env, base: string, sku: string): Promise<ProductJson | null> => {
  if (!/^[a-z0-9-]+$/.test(sku)) return null;
  const res = await env.ASSETS.fetch(new Request(new URL(`/products/${sku}.json`, base)));
  return res.ok ? ((await res.json()) as ProductJson) : null;
};
