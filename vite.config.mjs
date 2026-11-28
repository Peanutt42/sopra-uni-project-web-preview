import { defineConfig } from "vite";
import handlebars from "vite-plugin-handlebars";
import { resolve } from "path";

import handlebars_context from "./src/handlebars_context.json" with { type: "json" };

export default defineConfig({
  plugins: [
    handlebars({
      context: handlebars_context,
    }),
  ],
  root: "src",
  publicDir: resolve(import.meta.dirname, "public"),
  build: {
    outDir: "../dist",
    emptyOutDir: true,
  },
});
