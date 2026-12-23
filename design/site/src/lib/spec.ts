// The written specs live in design/*.md and design/media/*.md. The site renders
// them as they are, so a page can never disagree with its spec.
import { createMarkdownProcessor } from "@astrojs/markdown-remark";

const files = import.meta.glob(["../../../media/*.md", "../../../*.md"], { query: "?raw", import: "default", eager: true }) as Record<string, string>;
const processor = await createMarkdownProcessor({ syntaxHighlight: false });

const routes: Record<string, string> = { "SYSTEM.md": "/decisions", "PILOT-LIGHT.md": "/pilot-light", "motion.md": "/sound" };

/** Render a spec, or only the "## " sections named in `only`. */
export async function spec(name: string, only?: string[]): Promise<string> {
  const raw = files[`../../../${name}`];
  if (!raw) throw new Error(`no spec ${name}`);
  let body = raw.replace(/^# .*\n+/, "");
  if (only) {
    const parts = body.split(/^(?=## )/m);
    body = only.map((title) => {
      const part = parts.find((p) => p.startsWith(`## ${title}\n`));
      if (!part) throw new Error(`${name} has no section "${title}"`);
      return part;
    }).join("\n");
  }
  const { code } = await processor.render(body);
  return code
    .replace(/<table>/g, '<div class="scroll"><table>')
    .replace(/<\/table>/g, "</table></div>")
    .replace(/href="(?:media\/|\.\.\/)?([\w-]+\.md)(#[\w-]+)?"/g, (_, f, hash = "") => `href="${routes[f] ?? "/" + f.replace(".md", "")}${hash}"`);
}
