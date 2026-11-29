#!/usr/bin/env bash
# Compila il motore di Ditto (fork di ATL) su Linux Mint 22 / Ubuntu 24.04.
# Uso:  sudo bash engine/build.sh
# Richiede circa un'ora e qualche GB di spazio. Installa tutto sotto /usr/local.

set -euo pipefail

QUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAVORO="${DITTO_BUILD_DIR:-$QUI/.build}"
ART_COMMIT=381138f574985b593eaaa64ad5660cfc4040d4b4
WOLFSSL_TAG=v5.8.2-stable
LIBUNWIND_TAG=v1.8.1
JOBS="$(nproc)"
mkdir -p "$LAVORO"

passo() { printf '\n==> %s\n' "$*"; }

passo "1/5 Pacchetti necessari"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q build-essential git meson ninja-build pkg-config autoconf automake libtool \
  default-jdk python-is-python3 zip \
  libegl-dev libbsd-dev libunwind-dev libelf-dev libicu-dev libssl-dev libexpat1-dev \
  liblz4-dev liblzma-dev libcap-dev libwebp-dev \
  libasound2-dev libavcodec-dev libdrm-dev libglib2.0-dev libgtk-4-dev libgudev-1.0-dev \
  libopenxr-dev libportal-dev libsqlite3-dev libwebkitgtk-6.0-dev libsecret-1-dev libspeechd-dev \
  libvulkan-dev wayland-protocols libwayland-dev glslang-tools \
  libswscale-dev libfontconfig-dev libgl-dev \
  libasm-java libgetopt-java

JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v javac)")")")"
export JAVA_HOME

passo "2/5 wolfSSL (con supporto JNI)"
if [ ! -e /usr/local/lib/libwolfssl.so ]; then
  [ -d "$LAVORO/wolfssl" ] || git clone -q --depth 1 -b "$WOLFSSL_TAG" https://github.com/wolfSSL/wolfssl.git "$LAVORO/wolfssl"
  cd "$LAVORO/wolfssl"
  autoreconf -i
  CFLAGS="-I$JAVA_HOME/include -I$JAVA_HOME/include/linux" ./configure --enable-shared \
    --disable-opensslall --disable-opensslextra --enable-aescbc-length-checks --enable-curve25519 \
    --enable-ed25519 --enable-ed25519-stream --enable-oldtls --enable-base64encode --enable-tlsx \
    --enable-scrypt --disable-examples --enable-crl --enable-jni --enable-sessioncerts
  make -j"$JOBS"
  make install
  ldconfig
fi

passo "2b/5 libunwind (Mint 22 ha la 1.6, al motore serve almeno la 1.8)"
if ! PKG_CONFIG_PATH=/usr/local/lib/pkgconfig pkg-config --atleast-version=1.8.0 libunwind; then
  [ -d "$LAVORO/libunwind" ] || git clone -q --depth 1 -b "$LIBUNWIND_TAG" https://github.com/libunwind/libunwind.git "$LAVORO/libunwind"
  cd "$LAVORO/libunwind"
  autoreconf -i
  ./configure --prefix=/usr/local --libdir=/usr/local/lib --disable-tests --disable-documentation
  make -j"$JOBS"
  make install
  ldconfig
fi
export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

passo "3/5 bionic_translation"
cd "$QUI/bionic"
[ -e "$LAVORO/bionic/build.ninja" ] || { rm -rf "$LAVORO/bionic"; meson setup "$LAVORO/bionic" --prefix=/usr/local --libdir=lib; }
meson compile -C "$LAVORO/bionic"
meson install -C "$LAVORO/bionic"
ldconfig

passo "4/5 art_standalone (la parte lunga)"
if [ ! -d "$LAVORO/art_standalone" ]; then
  git init -q "$LAVORO/art_standalone"
  git -C "$LAVORO/art_standalone" remote add origin https://gitlab.com/android_translation_layer/art_standalone.git
  git -C "$LAVORO/art_standalone" fetch -q --depth 1 origin "$ART_COMMIT"
  git -C "$LAVORO/art_standalone" checkout -q FETCH_HEAD
fi
cd "$LAVORO/art_standalone"
# Correzioni di Ditto per compilare con il compilatore di Mint 22 (gcc 13).
for patch in "$QUI"/patches/art/*.patch; do
  [ -e "$patch" ] || continue
  if git apply --reverse --check "$patch" 2>/dev/null; then continue; fi
  git apply "$patch"
done
make -j"$JOBS" ____LIBDIR=lib
make ____LIBDIR=lib install
ldconfig

passo "5/5 Android Translation Layer"
cd "$QUI/atl"
[ -e "$LAVORO/atl/build.ninja" ] || { rm -rf "$LAVORO/atl"; meson setup "$LAVORO/atl" --prefix=/usr/local --libdir=lib \
  -Dasm_jar_path=/usr/share/java/asm.jar -Dasm_tree_jar_path=/usr/share/java/asm-tree.jar \
  -Dgetopt_jar_path=/usr/share/java/gnu-getopt.jar; }
meson compile -C "$LAVORO/atl"
meson install -C "$LAVORO/atl"
ldconfig

passo "Fatto. Prova con: android-translation-layer /percorso/app.apk"
