# Nordseetraum – statische Website

Moderne, schnelle und mobilfreundliche Neuauflage der digitalen Gästemappe
(vorher: https://nordsee0.wixsite.com/nordseetraum) – reines HTML/CSS/JS,
keine Frameworks, keine externen Schriften, kein Tracking.

## Struktur

```
index.html, anfahrt.html, …      ← fertige Seiten (werden generiert, nicht direkt bearbeiten)
src/seiten/*.html                ← HIER die Inhalte bearbeiten
assets/css/style.css             ← Design (Farben oben in :root)
assets/js/main.js                ← Menü, Bild-Lightbox, Abreise-Checkliste
assets/img/gross|klein/*.webp    ← Bilder (groß max. 1920 px, Vorschau max. 720 px)
tools/build.pl                   ← erzeugt die Seiten aus src/seiten
tools/server.pl                  ← lokale Vorschau
tools/bilder-laden.sh            ← einmaliger Bild-Download von Wix (nicht mehr nötig)
```

## Inhalte ändern

1. Datei in `src/seiten/` öffnen (z. B. `restaurants.html`) und Text anpassen.
   Oben im Kommentar stehen Titel, Untertitel, Titelbild und Beschreibung.
2. Seiten neu erzeugen:
   ```
   perl tools/build.pl
   ```
3. Vorschau ansehen:
   ```
   perl tools/server.pl      →  http://localhost:8080
   ```

Neue Seite: Datei in `src/seiten/` anlegen und in `tools/build.pl` oben bei
`@GRUPPEN` eintragen (Menü, Kacheln und Vor/Zurück-Links entstehen automatisch).

Platzhalter in den Inhalten:

- `{{BILD name | Bildunterschrift}}` – Bild aus `assets/img/gross/name.webp`
- `{{GALERIE … }}` – Bildergalerie, eine Zeile pro Bild: `name | Beschreibung`
  (`+name` = doppelt breit)

## Veröffentlichen

Einfach den gesamten Ordner (ohne `src/` und `tools/`, die schaden aber nicht)
auf einen beliebigen Webspace hochladen, z. B. Netlify, Cloudflare Pages,
GitHub Pages oder den Webspace Ihres Providers.

**Vor dem Livegang:** In `src/seiten/datenschutz.html` den Hosting-Anbieter eintragen
und die Datenschutzerklärung prüfen.
