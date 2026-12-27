# Browser Crew

Browser-Version von SegmentCrew: eine einzelne HTML-Datei (`index.html`), zeigt die Wiener Zeit. Keine Abhängigkeiten, läuft offline.

- Zahnrad oben rechts: Einstellungen (Modus Tag / Nacht / Automatisch 22–7 Uhr, Helligkeit getrennt für Tag und Nacht, Auflösung).
- Klick aufs Bild oder Taste **F**: Vollbild.
- Einstellungen werden im Browser gespeichert (localStorage).

Portiert aus `include/Crew.hpp`, `include/Segments.hpp`, `src/crew.cpp` und `include/Readout.hpp` (MIT).

## Status und Ziele

Dies ist ein Entwicklungsschritt, kein fertiges Produkt.

- **Screensaver:** Diese Seite dient als Testumgebung für einen späteren Bildschirmschoner (.saver / .scr), der die Seite in einer WebView einbettet.
- **Alter Macintosh (SE FDHD, 512×342, 1 Bit):** Die reine Logik (`Crew.hpp`, `Segments.hpp`) ist Kandidat für eine Toolbox-App. Gleitkomma-Rechnung und die kubische `entrances()`-Suche müssen auf einem 68000 ohne FPU wahrscheinlich vereinfacht werden.
- **Commodore 64 (nächste Version):** 1-MHz-6510, 8 Bit, keine Gleitkommazahlen, Hardware-Sprites. Dafür braucht es Festkomma-Rechnung, eine kleinere Planung für `entrances()` und einen Renderer für die 320×200-Hires-Bitmap. Diese Seite dient als Referenz für das erwartete Verhalten.
