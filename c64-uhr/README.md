# C64-Uhr (VICE)

Uhr für den Commodore 64 mit Minuten-Ticker, blinkendem Doppelpunkt,
Scroll-Text unten und Pixel-Verschiebung gegen Einbrennen.

## Dateien

- `uhra.s`: Maschinencode-Version (ca65-Quelltext), Startadresse `$0810`
- `uhr.bas`: BASIC-Version (ältere Fassung, nur zum Vergleich)
- `c64uhr.cfg`: Speicherlayout für ld65
- `build.sh`: baut `UHR.prg` und `uhr.d64`

## Bauen

Benötigt `cc65` und die VICE-Tools (`c1541`):

```
sudo apt install cc65 vice
cd c64-uhr
./build.sh
```

## In VICE starten

1. VICE öffnen, `uhr.d64` über *Autostart disk image* laden.
2. Beim Prompt `zeit?` die Uhrzeit als vier Ziffern eintippen (hhmm, ohne Enter).
3. Die Uhr läuft. Der C64 hat keine Echtzeituhr, die Zeit läuft ab der Eingabe weiter.

## Stand

- Uhr mit Minuten-Ticker und Eingabe: getestet in VICE.
- Scroll-Text und Pixel-Verschiebung: nur im Simulator geprüft.
- Arbeiter-Animation: noch nicht umgesetzt (Sprites / Textzeichen / Amiga und Mac SE als Alternativen offen).
