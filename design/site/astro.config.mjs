import { defineConfig } from "astro/config";

export default defineConfig({
  site: "https://design.municipal.bot",
  outDir: "dist",
  redirects: {
    "/rhym": "/",
    "/typography": "/type",
    "/terminal": "/text",
    "/specimen": "/gui",
  },
  vite: {
    server: {
      allowedHosts: ["mew"],
    },
    resolve: {
      alias: {
        "@tokens": new URL("../tokens", import.meta.url).pathname,
      },
    },
  },
});
