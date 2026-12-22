/**
 * Build runner — generates all platform-specific token files.
 *
 * Usage: npx tsx build/index.ts
 */

import { writeFileSync, mkdirSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { buildCSS } from "./css";
import { buildTailwind } from "./tailwind";
import { buildTypst } from "./typst";
import { buildPilotCSS } from "./pilot";

const __dirname = dirname(fileURLToPath(import.meta.url));
const distDir = join(__dirname, "..", "dist");

mkdirSync(distDir, { recursive: true });

const outputs = [
  { name: "tokens.css", build: buildCSS },
  { name: "tailwind-theme.css", build: buildTailwind },
  { name: "tokens.typ", build: buildTypst },
  { name: "pilot-light.css", build: buildPilotCSS },
];

for (const { name, build } of outputs) {
  const content = build();
  const path = join(distDir, name);
  writeFileSync(path, content, "utf-8");
  const bytes = Buffer.byteLength(content);
  console.log(`  ${name} (${bytes} bytes)`);
}

// Sync the pilot light into web/: chrome.css (shared by the Next site and the
// shop) imports it, and Vercel builds web/ without this package.
const webCopy = join(__dirname, "..", "..", "web", "src", "styles", "pilot-light.css");
writeFileSync(webCopy, buildPilotCSS(), "utf-8");
console.log("  → web/src/styles/pilot-light.css");

console.log(`\nDone — ${outputs.length} files written to dist/`);
