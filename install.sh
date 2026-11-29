#!/usr/bin/env bash
# Installatore di Ditto per Linux Mint, Ubuntu e Debian.
# Uso:  sudo bash install.sh
# Chiede la password una volta sola. Installa il motore Android (Waydroid), la finestra
# annidata per X11 (cage) e il programma ditto, poi associa i file .apk a Ditto.

set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Esegui questo installatore con: sudo bash install.sh"
  exit 1
fi

QUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UTENTE="${SUDO_USER:-}"

echo "==> 1/5 Aggiungo l'archivio software di Waydroid"
# shellcheck disable=SC1091
. /etc/os-release
# Linux Mint usa i nomi di Ubuntu per gli archivi (es. Mint 22 = noble).
CODENAME="${UBUNTU_CODENAME:-${DEBIAN_CODENAME:-${VERSION_CODENAME:-}}}"
if ! command -v waydroid >/dev/null 2>&1; then
  apt-get update -q
  apt-get install -y -q curl ca-certificates
  if [ -n "$CODENAME" ]; then
    curl -fsSL https://repo.waydro.id | bash -s "$CODENAME"
  else
    curl -fsSL https://repo.waydro.id | bash
  fi
fi

echo "==> 2/5 Installo il motore Android e i programmi necessari"
apt-get install -y -q waydroid cage libnotify-bin zenity desktop-file-utils xdg-utils

echo "==> 3/5 Scarico il sistema Android (circa 1 GB, puo' richiedere alcuni minuti)"
if [ ! -e /var/lib/waydroid/images/system.img ] && [ ! -e /usr/share/waydroid-extra/images/system.img ]; then
  waydroid init -s VANILLA
else
  echo "    Sistema Android gia' presente, salto il download."
fi
systemctl enable --now waydroid-container.service

echo "==> 4/5 Installo il programma ditto"
install -Dm755 "$QUI/bin/ditto" /usr/local/bin/ditto
install -Dm644 "$QUI/data/ditto.desktop" /usr/local/share/applications/ditto.desktop
install -Dm644 "$QUI/data/ditto.svg" /usr/local/share/icons/hicolor/scalable/apps/ditto.svg
update-desktop-database /usr/local/share/applications >/dev/null 2>&1 || true
gtk-update-icon-cache -q /usr/local/share/icons/hicolor >/dev/null 2>&1 || true

echo "==> 5/5 Associo i file .apk a Ditto"
if [ -n "$UTENTE" ] && [ "$UTENTE" != "root" ]; then
  sudo -u "$UTENTE" -H xdg-mime default ditto.desktop application/vnd.android.package-archive
else
  echo "    Non so per quale utente farlo. Esegui tu:"
  echo "    xdg-mime default ditto.desktop application/vnd.android.package-archive"
fi

echo
echo "Fatto. Ora puoi fare doppio click su un file .apk."
echo "La prima volta Android impiega circa un minuto ad accendersi."
