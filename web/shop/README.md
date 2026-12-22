# shop.muni.works

The Municipal Robotics shop: Municipal Robotics' own products, sold direct. A static Astro site for
Cloudflare Workers static assets, the same way kinepedia is built, with a small Worker for
checkout, invoices and the email list. **Not deployed.**

Community: the Municipal Robotics [Discord](https://chat.muni.works). Everything Municipal Robotics
designs is open source (hardware, CAD, firmware); [rose](https://github.com/muni-works/rose) is public now.

```bash
npm install
npm run dev        # http://localhost:4321
npm run build      # validate data, then build dist/
npm run preview
```

## Where things are

| what | where |
| --- | --- |
| products (price, status, specs with sources) | `data/products/<sku>.yaml` |
| their schema, checked on every build | `schema/product.schema.json`, `scripts/validate.ts` |
| loading and formatting | `src/lib/products.ts` |
| `/products.json`, `/products/<sku>.json`, `/llms.txt` | `src/lib/machine.ts` |
| theme: Pilot Light tokens, night by default | `src/styles/tokens.css` |
| kit classes, copied unchanged from kinepedia | `src/styles/kit.css` |
| shop-only pieces (traveler, specs, cards) | `src/styles/shop.css` |
| Worker routes | `worker/index.ts`: checkout.ts (Stripe Checkout), quote.ts (invoice / PO, Stripe Invoicing behind `INVOICES`), subscribe.ts (the email list), guard.ts (Turnstile, rate limit) |
| D1 schema | `migrations/0001_init.sql` (email list, invoice requests, rate limit) |
| Cloudflare config (assets + Worker on /api/*) | `wrangler.jsonc` |

## Sizes on one page

Lymb Mini, Lymb Pro and Lymb Max are separate YAML files (their own sku, price, copy, joints and
sources) that share `family: lymb`. The Lymb page shows all three behind a size picker: the price,
pictures, copy, specs and questions follow the size, the form sends that size's sku, and the address
gets `?size=lymb-max`. `public/_redirects` sends `/products/lymb-mini/`, `/products/lymb-pro/` and
`/products/lymb-max/` there. Each size still has its own `/products/<sku>.json`, which the Worker reads.

## Rules

- **Every spec is a claim** with a source and an exact quote, the same rule as kinepedia's
  (`CONTRIBUTING.md` there). `kind` says what it is: `measured`, `modelled`, `derived`, `claimed`.
  Model outputs are never shown as measurements. Leave a value out rather than guess it: an
  unknown shows as the muted dot.
- **Pages are static HTML** with every spec in the markup, so kinepedia's quote check can read them.
- **Orange (`--sel`) is for focus and hover only.** The one primary button per view is ink (`.k-btn.k-ink`).

## Selling, invoices and the email list

- Products with options to pick (sizes or colors) and something for sale get a configurator at
  `/products/<family>/configure/` (`src/pages/products/[sku]/configure.astro`, `configurable()` in
  `src/lib/products.ts`). The product page tells the story and its buttons link there with the size
  and color being looked at; the configurator holds the size and color steps, the review, checkout and
  the invoice / PO request. A product with nothing to pick keeps its buy box on its own page.

- **Checkout.** A priced product's buy box POSTs sku and colorway to `/api/checkout`, which redirects
  to Stripe Checkout (paid in full; preorders ship within `lead_time_weeks`). Needs `STRIPE_SECRET_KEY`.
- **Invoice / PO.** Under the buy box, "Pay by invoice or PO" POSTs name, organization, email,
  quantity (1–50), PO number and note to `/api/quote`. Every request is stored in `quotes`. With
  `INVOICES` "1" and a Stripe key, the Worker also drafts a customer and a net-30 invoice (PO number
  as a custom field) to check and send from the Dashboard; nothing is emailed automatically.
- **The email list.** One list (Cam, 2026-12-16), rows tagged by source: `newsletter` (the footer on
  every page), `for_sale` (on every product that isn't for sale; tagged with its sku) and `kinepedia`
  (written by Kinepedia's alerts). `/api/subscribe` stores the exact consent sentence
  (`src/lib/consent.ts` `listConsent`) and a token; `/api/unsubscribe?t=<token>` takes the address off.
  It is an email list.

Both forms are guarded by a honeypot, Turnstile and at most 10 submissions an hour per network (a
salted daily IP hash, table `form_hits`; `worker/guard.ts`). Schema: `migrations/0001_init.sql`.

```bash
cp .dev.vars.example .dev.vars                  # Turnstile's always-pass test secret
npx wrangler d1 migrations apply muni-shop --local
npm run build && npx wrangler dev --local
```

## Going live (Cam runs these; nothing here has been created)

```bash
npx wrangler login
npx wrangler d1 create muni-shop                 # paste the printed database_id into wrangler.jsonc
npx wrangler d1 migrations apply muni-shop --remote
# Turnstile: Cloudflare dashboard → Turnstile → Add widget, hostname shop.muni.works, Managed.
#   site key  → build env PUBLIC_TURNSTILE_SITEKEY (public, baked into the pages)
#   secret    → the next command
npx wrangler secret put TURNSTILE_SECRET
PUBLIC_TURNSTILE_SITEKEY=<site key> npm run build   # without it the pages carry the test widget and every signup fails 403
npx wrangler secret put STRIPE_SECRET_KEY          # checkout, and invoices once INVOICES is "1"
npx wrangler deploy
```

Read the list:

```bash
npx wrangler d1 execute muni-shop --remote --command "SELECT source, sku, count(*) FROM subscribers WHERE removed_at IS NULL GROUP BY source, sku"
npx wrangler d1 execute muni-shop --remote --command "SELECT created_at, organization, sku, quantity, po_number, stripe_invoice FROM quotes ORDER BY id DESC"
```

**Emailing the list.** Nothing sends mail yet. Emails to the list need a sender that
allows bulk or marketing mail to opted-in addresses, with an unsubscribe link. Cloudflare's Email
Service binding (Kinepedia's alerts) is for transactional mail, so it doesn't fit. Options, none
signed up for:
- **Resend:** Broadcasts and audiences, with an API.
- **Postmark:** Broadcast message streams, separate from transactional.
- **Amazon SES:** cheapest; you handle unsubscribes yourself.
- **A newsletter tool** (Buttondown, Mailchimp and the like): import the D1 rows as CSV.

Addresses aren't confirmed by a double opt-in yet. Send one confirmation first, or use a tool that
does it on import.

## How a sale happens (when orders open)

Set `ORDERS_OPEN` to `"1"` in `wrangler.jsonc` and build with `PUBLIC_ORDERS_OPEN=1`. That puts the
buy buttons back.


The buy button posts `sku` and `colorway` to `/api/checkout` (`worker/checkout.ts`). The Worker reads
the built `/products/<sku>.json`, creates a Stripe Checkout Session (price, colorway, US shipping
address, the YAML's `shipping_usd` as a fixed rate, quantity 1–5) and redirects to Stripe. After paying,
Stripe sends the buyer to `/thanks/`. Stripe is the order record: sku, colorway and preorder are
in the session's and the payment's metadata. No webhook yet.

```bash
npm run build && npx wrangler dev      # local; STRIPE_SECRET_KEY=sk_test_… in .dev.vars (see .dev.vars.example)
npx wrangler secret put STRIPE_SECRET_KEY   # production
```

Without a key the endpoint answers "Checkout is not open yet". `STRIPE_TAX` in `wrangler.jsonc`
turns on Stripe Tax once registered.
