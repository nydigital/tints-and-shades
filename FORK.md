# Fork-Anpassungen für farbe.nydigital.de

Dieser Fork von [edelstone/tints-and-shades](https://github.com/edelstone/tints-and-shades)
(MIT) betreibt das Tool unter **https://farbe.nydigital.de/**, eingebettet als iframe
im Unterordner **`/farbe3`**.

## Branches

| Branch | Inhalt |
|---|---|
| `main` | Quellcode mit den unten stehenden Anpassungen |
| `deploy` | **automatisch erzeugt** — nur das fertige `dist/`. Plesk zieht diesen Branch |
| `master` | eingefrorener Stand von Dezember 2021, war bis zur Umstellung live. Rollback |

Niemals `master` überschreiben, solange kein anderer Rollback existiert.

## Was gegenüber dem Original geändert wurde

**1. Auslieferung aus `/farbe3` statt aus dem Domain-Root**

`astro.config.mjs` setzt `base: "/farbe3"` und `site: "https://farbe.nydigital.de"`.

`base` greift aber **nur** bei Pfaden, die Astro selbst erzeugt (`/_astro/…`).
Hartkodierte Pfade schreibt es nicht um — die mussten von Hand angepasst werden:

- `src/components/Head.astro` — Favicon, Icon, Apple-Touch-Icon, Manifest
- `src/components/Header.astro` — Titel-Link
- `src/components/Footer.astro` — About-Links
- `src/styles/fonts.scss` — die vier Work-Sans-Dateien
- `src/shared/about.html` — die `#colors=`-Beispiellinks
- `public/manifest.webmanifest` — die drei Icon-Pfade
- `src/data/site.ts` — `url` und `shareImage`

> Genau diese Pfad-Sorte hat die Seite schon einmal zerlegt: alle CSS- und JS-Dateien
> liefen auf 404, weil das HTML sie ab Domain-Root gesucht hat, sie aber in `/farbe3`
> lagen. Deshalb gibt es jetzt `tools/check-build.sh` (siehe unten).

**2. Google Analytics und Carbon Ads entfernt**

Beide waren fest verdrahtet und luden im iframe, bevor das Usercentrics-Banner der
Elternseite überhaupt beantwortet war — und liefen auf die Konten des Original-Autors.

Entfernt aus: `Head.astro` (gtag), `Header.astro` und `Footer.astro` (Anzeigenblöcke),
`src/scripts/app.js` (Ad-Refresh-Listener), `src/styles/styles.scss` (`@use 'ads'`).
`src/styles/ads.scss` wurde gelöscht.

**3. `public/CNAME` gelöscht** — enthielt `maketintsandshades.com`.

**4. Eigener Deploy-Workflow** — `.github/workflows/deploy.yml` baut und schreibt
das Ergebnis nach `deploy`, statt nach GitHub Pages zu deployen.

Unverändert bleiben `LICENSE` und die Nennung von Michael Edelstone.

## Lokal bauen und prüfen

```bash
npm ci
npm run build
./tools/check-build.sh dist
npx astro preview --port 4321     # -> http://localhost:4321/farbe3/
```

Es gibt **kein** `npm run preview` in diesem Projekt — `npx astro preview` verwenden.

`tools/check-build.sh` bricht ab, wenn `dist/index.html` fehlt, wenn ein Pfad ausserhalb
von `/farbe3/` liegt oder wenn Tracker zurückgekehrt sind. Dasselbe Skript läuft in der
GitHub Action, bevor irgendetwas veröffentlicht wird.

## Updates aus dem Original holen

```bash
git remote add upstream https://github.com/edelstone/tints-and-shades.git
git fetch upstream
git merge upstream/main
```

Konflikte sind in den oben genannten Dateien zu erwarten. Nach dem Merge lokal bauen
und `tools/check-build.sh` laufen lassen — was durchrutscht, fängt spätestens die
Action ab, und `deploy` behält so lange den letzten funktionierenden Stand.
