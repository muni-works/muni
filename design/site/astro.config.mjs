import { defineConfig } from "astro/config";

export default defineConfig({
  site: "https://design.municipal.bot",
  outDir: "dist",
  redirects: {
    "/rhym": "/",
    "/typography": "/type",
    "/terminal": "/text",
    "/specimen": "/gui",
    "/pages": "/components/pages",
    "/consoles": "/components/machine",
  },
  vite: {
    server: {
      allowedHosts: ["mew"],
    },
    resolve: {
      dedupe: ["three"],
      alias: {
        "@tokens": new URL("../tokens", import.meta.url).pathname,
      },
    },
  },
});
