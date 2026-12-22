-- One email list (Cam, 2026-12-16): every signup is a row tagged with where it came from.
-- source: 'newsletter' (the footer), 'for_sale' (an unpriced product's "email me when it's for sale",
-- sku set), 'kinepedia' (Kinepedia alerts, written by that site). One row per (email, source, sku).
CREATE TABLE IF NOT EXISTS subscribers (
  id INTEGER PRIMARY KEY,
  email TEXT NOT NULL,                 -- lowercased
  source TEXT NOT NULL CHECK (source IN ('newsletter', 'for_sale', 'kinepedia')),
  sku TEXT NOT NULL DEFAULT '',        -- the product, for 'for_sale'; '' otherwise
  consent TEXT NOT NULL,               -- the exact sentence they ticked
  token TEXT NOT NULL UNIQUE,          -- u_<32 hex>, for the unsubscribe link in every email
  created_at TEXT NOT NULL,            -- ISO 8601 UTC
  updated_at TEXT NOT NULL,
  removed_at TEXT,                     -- set by /api/unsubscribe; the row is kept so they stay off
  UNIQUE (email, source, sku)
);
CREATE INDEX IF NOT EXISTS subscribers_email ON subscribers(email);

-- Invoice / PO requests (labs and companies). With INVOICES "1" and a Stripe key, the Worker also
-- creates and sends a Stripe invoice, net 30, and stores its id here.
CREATE TABLE IF NOT EXISTS quotes (
  id INTEGER PRIMARY KEY,
  email TEXT NOT NULL,
  name TEXT NOT NULL,
  organization TEXT NOT NULL,
  sku TEXT NOT NULL,
  colorway TEXT,
  quantity INTEGER NOT NULL CHECK (quantity BETWEEN 1 AND 50),
  unit_usd INTEGER NOT NULL,           -- the locked price when they asked
  po_number TEXT,
  note TEXT,
  stripe_invoice TEXT,                 -- in_..., once sent
  created_at TEXT NOT NULL
);

-- form submissions per network per hour, for the rate limit on the two forms above (worker/guard.ts).
-- ip is a salted daily hash, kept a day.
CREATE TABLE IF NOT EXISTS form_hits (
  ip TEXT NOT NULL,
  at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS form_hits_ip ON form_hits(ip, at);
