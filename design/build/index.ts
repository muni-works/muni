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
import { buildMedia } from "./media";
import { buildSystemCSS, buildSystemTypst, buildTerminal, buildDTCG } from "./system";

const __dirname = dirname(fileURLToPath(import.meta.url));
const distDir = join(__dirname, "..", "dist");

mkdirSync(distDir, { recursive: true });

const outputs = [
  { name: "tokens.css", build: buildCSS },
  { name: "tailwind-theme.css", build: buildTailwind },
  { name: "tokens.typ", build: buildTypst },
  { name: "pilot-light.css", build: buildPilotCSS },
  { name: "system.css", build: buildSystemCSS },
  { name: "system.typ", build: buildSystemTypst },
  { name: "tokens.json", build: buildDTCG },
  ...Object.entries(buildMedia()).map(([name, content]) => ({ name, build: () => content })),
  ...Object.entries(buildTerminal()).map(([name, content]) => ({ name, build: () => content })),
];

for (const { name, build } of outputs) {
  const content = build();
  const path = join(distDir, name);
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, content, "utf-8");
  const bytes = Buffer.byteLength(content);
  console.log(`  ${name} (${bytes} bytes)`);
}

// Copy the pilot light into web/ only when asked (npm run sync:web). Vercel builds
// web/ without this package, so the site needs its own copy once it adopts the
// tokens; until then a normal build must not touch the live site.
if (process.argv.includes("--web")) {
  const webCopy = join(__dirname, "..", "..", "web", "src", "styles", "pilot-light.css");
  writeFileSync(webCopy, buildPilotCSS(), "utf-8");
  console.log("  → web/src/styles/pilot-light.css");
}

console.log(`\nDone — ${outputs.length} files written to dist/`);
