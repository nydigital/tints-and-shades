import { defineConfig } from "astro/config";

export default defineConfig({
  devToolbar: {
    enabled: false
  },
  // Fork-Anpassung: laeuft unter farbe.nydigital.de im Unterordner /farbe3,
  // eingebettet als iframe in httpdocs/index.html.
  // Achtung: `base` greift nur bei Astro-generierten Bundle-Pfaden. Hartkodierte
  // Pfade in Templates, SCSS und public/ muessen von Hand /farbe3/ tragen — der
  // Workflow-Check in .github/workflows/deploy.yml prueft das bei jedem Build.
  site: "https://farbe.nydigital.de",
  base: "/farbe3"
});
