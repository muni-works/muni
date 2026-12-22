// Fold the shop (web/shop, Astro) into the Next export (web/out): copy shop/dist over out/,
// refusing to overwrite anything Next built. _redirects are concatenated; the shop's 404 is
// dropped (the site's own 404 wins). Run after `next build` and `npm --prefix shop run build`.
import { cpSync, existsSync, readFileSync, readdirSync, statSync, writeFileSync } from "node:fs";
import { join, relative } from "node:path";

const web = new URL("..", import.meta.url).pathname;
const src = join(web, "shop/dist");
const dst = join(web, "out");
const SKIP = new Set(["404.html", "_redirects"]);

const walk = (dir) =>
  readdirSync(dir).flatMap((n) => {
    const p = join(dir, n);
    return statSync(p).isDirectory() ? walk(p) : [p];
  });

const files = walk(src).map((p) => relative(src, p)).filter((r) => !SKIP.has(r));
const clashes = files.filter((r) => existsSync(join(dst, r)));
if (clashes.length) {
  console.error(`merge-shop: ${clashes.length} shop file(s) would overwrite the site:\n  ${clashes.join("\n  ")}`);
  process.exit(1);
}
for (const r of files) cpSync(join(src, r), join(dst, r));

const redirects = [readFileSync(join(dst, "_redirects"), "utf8").trimEnd(), "", "# --- shop (web/shop/public/_redirects) ---", readFileSync(join(src, "_redirects"), "utf8")];
writeFileSync(join(dst, "_redirects"), redirects.join("\n"));
console.log(`merge-shop: ${files.length} files into out/`);
