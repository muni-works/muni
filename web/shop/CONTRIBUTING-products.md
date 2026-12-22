# Sending product changes to the shop

Every product page on shop.muni.works is built from one YAML file in `data/products/<sku>.yaml`.
Nothing about a product is typed anywhere else: price, status, specs, pictures, progress and copy
all come from that file. If you're another session (or person) and your design moved, this is how
the page catches up.

## Two ways to send a change

1. **Message the shop session** with what changed and where it lives (repo, branch, commit, path).
   Good for small things: a new render, a progress step done, a figure revised.
2. **Commit a YAML edit on your own branch** of muni-shop (never `main`), then message the shop
   session with the branch and commit. It reviews, runs the checks below and brings it in.
   Good for a new product or a bigger rewrite.

Either way, say which items are **LOCKED** (Cam decided) and which are **PROPOSED**. Only locked
items reach a page.

## The rules a YAML must pass

- **Prices.** Only Cam's locked prices are shown, and `scripts/validate.ts` fails the build on any
  other (`LOCKED_PRICES` in `src/lib/products.ts`). Today: Kywy $999 (in design, not for sale), Lymb Mini $1,999, Lymb Pro $2,999,
  Lymb Max $3,999, Nerv $249 / $349 / $449. Everything else is `price: null`. Put a proposed price
  in a `#` comment at the top of the file, never in a field. A new locked price means editing
  `LOCKED_PRICES` too, and saying in the commit that Cam locked it.
- **Batches.** Every product carries `batch: { number, size, sold, next_size, shared }` (Cam's sizes,
  marketing-plan.md §9). `sold` is a manual count from the Stripe Dashboard; when it reaches `size` the
  page shows the next batch. `shared: true` makes one count for a whole family (Nerv and its hats,
  Gryp, Frog). Shown only while the product is for sale.
- **In stock.** When finished units exist, change `status: preorder` to `status: in_stock`. That one
  change makes the page, FAQ, checkout and invoice say it ships within days instead of the lead time.
- **Status.** `in_design` or `concept` for anything unbuilt: not for sale; the page shows an "email me when it's for sale" signup for the one email list. `preorder` with a
  locked price sells as a paid preorder through Stripe Checkout.
  `preorder` only with a locked price.
- **Every spec carries its kind and its source.** `kind` is `modelled` (a model output),
  `derived` (worked out from the design: geometry, cell × count) or `measured` (on a built unit).
  Nothing unbuilt is `measured`. `quote` is the exact words from the source, so they can be
  checked. A source is a public page (`url`) or, for a design branch that isn't public yet,
  `ref: "rose @ <commit>, <path>"` with `type: design`. Quote from that commit, not a working copy.
- **Must-not-claim lists.** Copy your design's list into the YAML's header comment. The shop
  session greps the built pages for them. Line-wide: nothing measured or tested before it is, no
  ship dates or lead times, no safety ratings or certifications, no repeatability or speed for the
  arms, no "built in the USA" outside the arms.
- **Pictures.** Renders say "render" in the alt text and the `image_caption`. No render yet? Ask
  for a name card (the placeholder style), or send the PNG and its path.
- **Progress.** Every product has a `progress` block: `updated` (a date) and 2+ `steps`, each
  `done`, `now` or `next`. This is what makes a page read as alive. A step finished is the
  cheapest useful update you can send.

## The fields worth knowing

```yaml
sku: frog-pro            # lowercase, unique; Stripe orders carry it in metadata
category: robots         # arms | tools | electronics | power | robots (the header)
family: frog             # sizes of one page; the page is /products/frog/
size: { name: Frog Pro, note: "One line for the picker." }
status: in_design
price: null
stats:                   # the big numbers under the statement (spec keys)
  - { spec: hop_cm, words: "hop height, modelled and rounded down" }
specs:
  hop_cm:
    - { value: 20, unit: cm, label: "Hop height, rounded down", kind: modelled,
        source: frog_doc, quote: "(mini 15, pro 20, max 15 cm)" }
sources:
  frog_doc: { ref: "rose @ bfa4723, frog/FROG.md", type: design, retrieved: 2026-12-16 }
in_box:                  # optional: what ships with it
  - { name: "48 V power supply", note: "600 W." }
progress:
  updated: 2026-12-16
  steps:
    - { title: "Renders", state: done }
    - { title: "Walking in simulation", state: next }
related: [skul, nerv]    # "Goes with" cards
```

The schema is `schema/product.schema.json`. Look at a neighbour in the same category before
writing a new file; they're meant to read alike.

## Checks before anything lands

```bash
npm run build          # runs validate first: schema, sources, locked prices, images, related skus
```

Then the shop session checks the page at desktop and phone width, greps for the must-not-claim
words, and commits to `main` locally. Nothing is pushed or deployed without Cam.

## Configurator setups (`configure`, `fits`)

A family's head product (e.g. `lymb-pro.yaml`) can carry a `configure:` block: the steps after size and
color at `/products/<family>/configure/`. Each step is `pick: one` (radio) or `pick: many` (counts up to
`max`). An option names a `sku`, or is `none: true` with a `needs` list of what the buyer needs instead.
`included: true` shows it in the box at no charge; `orderable: true` lets it be ordered with the main
product even when its own page isn't for sale (it ships with the main product). A tool's own `fits:`
lists the main skus it goes on; the page disables it on other sizes and the Worker refuses it. The
payload gauge reads each tool's `left_<size>_kg` spec, so those need a source and quote like any spec.
The Worker re-checks every order against the built `/products/<family>/configure.json`, so prices
come only from the YAML.
