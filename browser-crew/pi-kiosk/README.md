# Kiosk-Setup: Raspberry Pi 4 + 10,4"-HDMI-Monitor

Ziel: Browser Crew startet nach dem Einschalten automatisch im Vollbild.
Status: Entwurf, noch nicht auf dem Gerät getestet.

## 1. Hardware
- Raspberry Pi 4 Model B, Anschluss **HDMI0** (neben dem USB-C-Netzteil).
- Micro-HDMI auf HDMI-Kabel zum 10,4"-Monitor.
- Das DSI-Flachbandkabel wird für diesen Aufbau nicht gebraucht.

## 2. Betriebssystem
- Raspberry Pi OS (64-bit) mit Desktop, Version Bookworm, mit dem Raspberry Pi Imager auf eine SD-Karte schreiben.
- Beim ersten Start Benutzer und WLAN einrichten.

## 3. Chromium und Dateien
```bash
sudo apt update
sudo apt install -y chromium
mkdir -p ~/browser-crew
# index.html aus dem Ordner browser-crew/ hierher kopieren, z. B. per scp oder USB-Stick
```

## 4. Autostart
Bookworm nutzt standardmäßig Wayland mit labwc. Datei anlegen:
```bash
mkdir -p ~/.config/labwc
nano ~/.config/labwc/autostart
```
Inhalt (Benutzername anpassen):
```bash
chromium --kiosk --noerrdialogs --disable-infobars \
  --disable-session-crashed-bubble --no-first-run \
  file:///home/DEIN_BENUTZER/browser-crew/index.html &
```
Falls der Desktop noch X11 nutzt (älteres Bookworm), stattdessen in `~/.config/lxsession/LXDE-pi/autostart` eine Zeile mit `@chromium --kiosk ... file:///...` eintragen.

## 5. Bildschirm dauerhaft an
- Energiesparen und Bildschirmschoner im Menü „Einstellungen“ ausschalten.
- Zusätzlich in `/boot/firmware/cmdline.txt` ans Ende der Zeile `consoleblank=0` schreiben (ein Leerzeichen vor dem Wort, alles bleibt in einer Zeile).

## 6. Monitor-Auflösung
- Der Pi liest die Auflösung des Monitors automatisch aus (EDID).
- Falls das Bild schwarz bleibt oder kein Signal hat: in `/boot/firmware/config.txt` die Zeile `hdmi_force_hotplug=1` ergänzen.
- Bei 800×600 in der Browser-Crew-Einstellung **2-fach (640 × 480)** wählen, damit die Pixel gleichmäßig bleiben.

## 7. Test
- Pi neu starten: Browser Crew muss im Vollbild erscheinen.
- Zahnrad (Stern) oben rechts öffnet die Einstellungen, Klick aufs Bild schaltet Vollbild um.

## Schnell-Setup mit Skript (getestet auf Raspberry Pi OS)

Auf dem Pi, aus dem geklonten Repo heraus (oder vom Stick/Bootfs kopiert):

```
sudo bash browser-crew/pi-kiosk/setup-browser-crew.sh
sudo reboot
```

Das Skript installiert Chromium, kopiert `browser-crew/index.html` nach `~/browser-crew/`,
legt den Labwc-Autostart mit Vollbild-Kiosk an (mit `--password-store=basic`, damit kein
Schlüsselbund-Dialog kommt) und schaltet den Desktop-Autologin ein.
