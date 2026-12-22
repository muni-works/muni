import { defineConfig } from "astro/config";
import react from "@astrojs/react";

export default defineConfig({
  site: "https://muni.works",
  trailingSlash: "always",
  // React only to render the main site's header and footer (web/src/components/layout) at build time
  integrations: [react()],
  vite: {
    // those components live outside this project; resolve their react to ours so there's one copy
    resolve: { dedupe: ["react", "react-dom"] },
    server: { fs: { allow: [".."] } },
  },
});
