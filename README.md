# SegmentCrew · Browser Crew

Eine Uhr, bei der eine Crew kleiner Arbeiter jede Minute die Leuchtsegmente umbaut: Sie klettern auf Leitern, reichen Balken weiter und setzen die neue Uhrzeit zusammen.

## Idee und Ursprung

Die Idee und der ursprüngliche Code stammen von **[SegmentCrew von pcupit](https://github.com/pcupit/SegmentCrew)**, einer Uhr für das ESP32 Cheap Yellow Display. Danke dafür!

Dieses Repo ist ein Fork und entwickelt die Idee für andere Plattformen weiter. Der hier übernommene ESP32-Stand liegt im Branch [`original-esp32`](https://github.com/SiegfriedEgger/SegmentCrew/tree/original-esp32), die aktuelle Fassung des Originals bei pcupit.

## Browser-Version

Eine einzelne HTML-Datei ([`index.html`](index.html)), ohne Abhängigkeiten, läuft offline und zeigt die Wiener Zeit.

**Direkt ausprobieren: <https://siegfriedegger.github.io/SegmentCrew/>**

Oder `index.html` herunterladen und im Browser öffnen.

- Zahnrad oben rechts: Modus Tag / Nacht / Automatisch (22–7 Uhr), Helligkeit getrennt für Tag und Nacht, Auflösung
- Klick aufs Bild oder Taste **F**: Vollbild
- Einstellungen werden im Browser gespeichert

Die Animationslogik ist aus `Crew.hpp`, `Segments.hpp`, `crew.cpp` und `Readout.hpp` des Originals portiert.

## Varianten

| Variante | Stand |
| --- | --- |
| HTML / Browser | fertig nutzbar, wird weiterentwickelt |
| Raspberry Pi (Kiosk) | [Anleitung und Skript](pi-kiosk/README.md) vorhanden |
| Screensaver für PCs, eventuell mit weiteren Animationen zur Auswahl | geplant |
| Apple-Version für sehr alte Geräte (Macintosh SE FDHD) | geplant |
| Amiga-Version (Amiga 600) | geplant |
| Commodore 64 | eigenes Repo: [c64-eventclock](https://github.com/SiegfriedEgger/c64-eventclock) (Arbeiter-Animation noch offen) |

## Lizenz

MIT, wie das Original. Siehe [LICENSE](LICENSE).
