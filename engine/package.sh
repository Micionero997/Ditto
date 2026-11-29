#!/usr/bin/env bash
# Crea il pacchetto .deb di Ditto partendo da un motore gia' compilato con build.sh.
# Uso:  sudo bash engine/package.sh [versione]
# Risultato: dist/ditto_VERSIONE_amd64.deb

set -euo pipefail

QUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RADICE="$(dirname "$QUI")"
LAVORO="${DITTO_BUILD_DIR:-$QUI/.build}"
VERSIONE="${1:-0.1.0}"
ARCH="$(dpkg --print-architecture)"
STAGE="$LAVORO/stage"
P="$STAGE/usr/local"

[ -e "$LAVORO/atl/build.ninja" ] || { echo "Prima esegui engine/build.sh"; exit 1; }
rm -rf "$STAGE"
mkdir -p "$P"

echo "==> Raccolgo i file del motore"
make -C "$LAVORO/wolfssl" install DESTDIR="$STAGE" >/dev/null
[ -d "$LAVORO/libunwind" ] && make -C "$LAVORO/libunwind" install DESTDIR="$STAGE" >/dev/null
DESTDIR="$STAGE" meson install -C "$LAVORO/bionic" --no-rebuild >/dev/null
make -C "$LAVORO/art_standalone" ____PREFIX="$P" ____LIBDIR=lib install >/dev/null
DESTDIR="$STAGE" meson install -C "$LAVORO/atl" --no-rebuild >/dev/null

# Toglie quello che serve solo per compilare, non per usare le app.
rm -rf "$P/include" "$P/lib/pkgconfig" "$P/share/man" "$P/share/doc"
find "$P" \( -name '*.a' -o -name '*.la' \) -delete
find "$P" -type f \( -name '*.so*' -o -perm -u+x \) -exec sh -c 'file -b "$1" | grep -q ELF && strip --strip-unneeded "$1" 2>/dev/null || true' _ {} \;

echo "==> Aggiungo il programma ditto"
install -Dm755 "$RADICE/bin/ditto" "$STAGE/usr/bin/ditto"
install -Dm644 "$RADICE/data/ditto.desktop" "$STAGE/usr/share/applications/ditto.desktop"
install -Dm644 "$RADICE/data/ditto.svg" "$STAGE/usr/share/icons/hicolor/scalable/apps/ditto.svg"
install -Dm644 "$RADICE/LICENSE" "$STAGE/usr/share/doc/ditto/copyright"
install -Dm644 "$QUI/UPSTREAM.md" "$STAGE/usr/share/doc/ditto/UPSTREAM.md"
mkdir -p "$STAGE/etc/ld.so.conf.d"
echo "/usr/local/lib" >"$STAGE/etc/ld.so.conf.d/ditto.conf"

echo "==> Calcolo le dipendenze"
DIP="$(find "$STAGE" -type f -exec sh -c 'file -b "$1" | grep -q ELF && echo "$1"' _ {} \; |
  xargs -r env LD_LIBRARY_PATH="$P/lib:$P/lib/art" ldd 2>/dev/null |
  awk '/=> \// {print $3}' | grep -v "^$STAGE" | grep -v '^/usr/local' | sort -u |
  xargs -r -n1 readlink -f | { xargs -r dpkg -S 2>/dev/null || true; } | cut -d: -f1 | sort -u | paste -sd, | sed 's/,/, /g')"

mkdir -p "$STAGE/DEBIAN"
cat >"$STAGE/DEBIAN/control" <<CONTROL
Package: ditto
Version: $VERSIONE
Architecture: $ARCH
Maintainer: Ditto <noreply@github.com>
Section: utils
Priority: optional
Homepage: https://github.com/Micionero997/Ditto
Installed-Size: $(du -sk "$STAGE" | cut -f1)
Depends: $DIP, aapt, unzip, zenity, libnotify-bin, desktop-file-utils, xdg-utils
Description: App Android su Linux con un doppio click, senza emulatore
 Ditto apre i file .apk come normali programmi Linux usando un fork di
 Android Translation Layer. Nessun contenitore e nessun sistema Android acceso.
CONTROL

cat >"$STAGE/DEBIAN/postinst" <<'POSTINST'
#!/bin/sh
set -e
ldconfig
# Elimina la vecchia versione di prova basata su Waydroid, che avrebbe la precedenza.
if [ -f /usr/local/bin/ditto ] && grep -q waydroid /usr/local/bin/ditto 2>/dev/null; then
  rm -f /usr/local/bin/ditto /usr/local/share/applications/ditto.desktop
fi
update-desktop-database -q /usr/share/applications 2>/dev/null || true
gtk-update-icon-cache -q /usr/share/icons/hicolor 2>/dev/null || true
# Rende Ditto il programma predefinito per i file .apk.
LISTA=/usr/share/applications/mimeapps.list
if [ -f "$LISTA" ] && ! grep -q 'vnd.android.package-archive' "$LISTA"; then
  if grep -q '^\[Default Applications\]' "$LISTA"; then
    sed -i '/^\[Default Applications\]/a application/vnd.android.package-archive=ditto.desktop' "$LISTA"
  fi
elif [ ! -f "$LISTA" ]; then
  printf '[Default Applications]\napplication/vnd.android.package-archive=ditto.desktop\n' >"$LISTA"
fi
exit 0
POSTINST
cat >"$STAGE/DEBIAN/postrm" <<'POSTRM'
#!/bin/sh
set -e
ldconfig
sed -i '/vnd.android.package-archive=ditto.desktop/d' /usr/share/applications/mimeapps.list 2>/dev/null || true
exit 0
POSTRM
chmod 755 "$STAGE/DEBIAN/postinst" "$STAGE/DEBIAN/postrm"

mkdir -p "$RADICE/dist"
OUT="$RADICE/dist/ditto_${VERSIONE}_${ARCH}.deb"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT" >/dev/null
echo "==> Pronto: $OUT ($(du -h "$OUT" | cut -f1))"
