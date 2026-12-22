// Build-time switches. ORDERS_OPEN: on by default; priced products sell through Stripe Checkout
// (Cam, 2026-12-16: preorders only). PUBLIC_ORDERS_OPEN=0 at build turns the buy buttons
// off, together with ORDERS_OPEN "0" in wrangler.jsonc.
// TURNSTILE_SITEKEY: public; Cloudflare's always-pass test key until the real widget exists.
const env = ((import.meta as unknown as { env?: Record<string, string | undefined> }).env ?? process.env) as Record<string, string | undefined>;

export const ORDERS_OPEN = env.PUBLIC_ORDERS_OPEN !== "0";
export const TURNSTILE_SITEKEY = env.PUBLIC_TURNSTILE_SITEKEY || "1x00000000000000000000AA";
