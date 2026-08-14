#!/usr/bin/env bash
#
# Prueft das Build-Ergebnis, BEVOR es veroeffentlicht wird.
#
# Hintergrund: farbe.nydigital.de liefert dieses Tool aus dem Unterordner /farbe3
# aus, eingebettet als iframe. Astro setzt `base` nur bei selbst erzeugten
# Bundle-Pfaden — hartkodierte Pfade in Templates, SCSS und public/ nicht.
# Genau daran ist die Seite schon einmal lautlos zerbrochen: alle CSS- und
# JS-Dateien liefen auf 404, weil das HTML sie ab Domain-Root gesucht hat.
#
# Dieses Skript macht daraus einen lauten Fehler statt einer kaputten Website.
#
# Aufruf:  tools/check-build.sh [dist-verzeichnis]
# Laeuft mit BSD-grep (macOS) und GNU-grep (CI) gleichermassen.

set -uo pipefail

DIST="${1:-dist}"
BASE="/farbe3"
fail=0

err() {
  echo "::error::$1"
  printf '\n  FEHLER: %s\n' "$1" >&2
}

show() { printf '%s\n' "$1" | sort -u | sed 's/^/      /' >&2; }

echo "Pruefe $DIST/ gegen Basis-Pfad $BASE ..."

# 1) Hat der Build ueberhaupt eine Startseite erzeugt?
#    Fing genau den Bruch ab, der 2024 unbemerkt durchlief.
if [ ! -f "$DIST/index.html" ]; then
  err "$DIST/index.html fehlt — der Build hat keine Startseite erzeugt."
  fail=1
fi

# 2) Root-absolute Pfade in HTML
hits=$(grep -rhoE '(href|src)="/[^"]*' "$DIST" --include='*.html' 2>/dev/null \
       | grep -vE "\"($BASE/|//)" || true)
if [ -n "$hits" ]; then
  err "Root-absolute Pfade in HTML — gehoeren unter $BASE/ :"
  show "$hits"
  fail=1
fi

# 3) Root-absolute Pfade im Webmanifest
hits=$(grep -rhoE '"src":[[:space:]]*"/[^"]*' "$DIST" --include='*.webmanifest' 2>/dev/null \
       | grep -v "\"$BASE/" || true)
if [ -n "$hits" ]; then
  err "Root-absolute Icon-Pfade im Webmanifest — gehoeren unter $BASE/ :"
  show "$hits"
  fail=1
fi

# 4) Root-absolute url() in CSS — die Falle, in der die Work-Sans-Schriften sitzen
hits=$(grep -rhoE "url\((['\"])?/[^)]*" "$DIST" --include='*.css' 2>/dev/null \
       | grep -v "$BASE/" || true)
if [ -n "$hits" ]; then
  err "Root-absolute url() in CSS — gehoeren unter $BASE/ :"
  show "$hits"
  fail=1
fi

# 5) Tracker und Werbung duerfen nicht zurueckkehren (z.B. nach einem
#    Merge aus dem Original-Repo)
hits=$(grep -rlE 'googletagmanager|carbonads|gtag\(' "$DIST" 2>/dev/null || true)
if [ -n "$hits" ]; then
  err "Google Analytics oder Carbon Ads im Build gefunden in:"
  show "$hits"
  fail=1
fi

if [ "$fail" -ne 0 ]; then
  printf '\n  Build NICHT veroeffentlichen.\n\n' >&2
  exit 1
fi

echo "OK — Startseite vorhanden, alle Pfade unter $BASE/, keine Tracker."
