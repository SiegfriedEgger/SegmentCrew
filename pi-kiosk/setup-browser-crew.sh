#!/bin/bash
# Einrichtung: Browser Crew im Vollbild beim Start des Raspberry Pi
# Aufruf auf dem Pi (einmalig):  sudo bash /boot/firmware/browser-crew/setup-browser-crew.sh
set -e

if [ "$(id -u)" -ne 0 ]; then
  echo "Bitte mit sudo ausführen: sudo bash $0"
  exit 1
fi

KIOSK_USER="${SUDO_USER:-pi}"
HOME_DIR="$(getent passwd "$KIOSK_USER" | cut -d: -f6)"
APP_DIR="$HOME_DIR/browser-crew"
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Benutzer: $KIOSK_USER, Ziel: $APP_DIR"

echo "==> Chromium installieren (falls nötig)"
apt-get update
apt-get install -y chromium || apt-get install -y chromium-browser

echo "==> Browser Crew kopieren"
mkdir -p "$APP_DIR"
cp "$SRC_DIR/../index.html" "$APP_DIR/index.html"
chown -R "$KIOSK_USER:$KIOSK_USER" "$APP_DIR"

echo "==> Autostart (labwc) einrichten"
AUTOSTART_DIR="$HOME_DIR/.config/labwc"
mkdir -p "$AUTOSTART_DIR"
cat > "$AUTOSTART_DIR/autostart" <<EOF
# Browser Crew im Vollbild (Kiosk)
chromium --password-store=basic --kiosk --start-fullscreen --noerrdialogs --disable-infobars --disable-session-crashed-bubble --no-first-run --check-for-update-interval=31536000 file://$APP_DIR/index.html &
EOF
chown -R "$KIOSK_USER:$KIOSK_USER" "$HOME_DIR/.config/labwc"

echo "==> Desktop-Autologin aktivieren"
if command -v raspi-config >/dev/null 2>&1; then
  raspi-config nonint do_boot_behaviour B4 || true
fi

echo "==> Fertig. Bitte den Pi neu starten: sudo reboot"
