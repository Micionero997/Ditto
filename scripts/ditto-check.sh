#!/usr/bin/env bash
# Ditto - verifica del sistema
# Controlla se questo computer ha quello che serve per far girare le app Android.
# Non modifica nulla: legge soltanto. Uso:  bash scripts/ditto-check.sh

set -u

ok=0; warn=0; fail=0
verde=$'\e[32m'; giallo=$'\e[33m'; rosso=$'\e[31m'; reset=$'\e[0m'
[ -t 1 ] || { verde=""; giallo=""; rosso=""; reset=""; }

bene()  { printf '%s[ OK ]%s %s\n' "$verde" "$reset" "$1"; ok=$((ok+1)); }
avviso(){ printf '%s[ !! ]%s %s\n' "$giallo" "$reset" "$1"; warn=$((warn+1)); }
male()  { printf '%s[ NO ]%s %s\n' "$rosso" "$reset" "$1"; fail=$((fail+1)); }

echo "Ditto - verifica del sistema"
echo "----------------------------"

# 1. Distribuzione
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  nome="${PRETTY_NAME:-sconosciuta}"
  case "${ID:-} ${ID_LIKE:-}" in
    *linuxmint*|*ubuntu*|*debian*) bene "Distribuzione: $nome" ;;
    *) avviso "Distribuzione: $nome (Ditto e' pensato per Linux Mint, Ubuntu e Debian)" ;;
  esac
else
  avviso "Non riesco a leggere il nome della distribuzione"
fi

# 2. Processore
arch="$(uname -m)"
case "$arch" in
  x86_64)
    bene "Processore: $arch"
    if grep -qm1 -E '\bsse4_2\b' /proc/cpuinfo 2>/dev/null; then
      bene "Il processore supporta SSE4.2 (serve per tradurre le app scritte per ARM)"
    else
      avviso "Processore senza SSE4.2: molte app scritte solo per telefoni ARM non partiranno"
    fi ;;
  aarch64) bene "Processore: $arch (ARM, le app girano senza traduzione)" ;;
  *) male "Processore $arch non supportato" ;;
esac

# 3. Kernel e binder (il canale con cui parlano tra loro i pezzi di Android)
echo "Kernel: $(uname -r)"
binder=no
if grep -qw binder /proc/filesystems 2>/dev/null; then
  binder=si
elif [ -e /dev/binderfs ] || [ -e /dev/binder ]; then
  binder=si
elif modinfo binder_linux >/dev/null 2>&1; then
  binder=modulo
fi
case "$binder" in
  si)     bene "Binder disponibile nel kernel" ;;
  modulo) bene "Binder disponibile come modulo (verra' caricato all'avvio di Ditto)" ;;
  *)      male "Binder non trovato. Su Mint di solito basta: sudo apt install linux-modules-extra-$(uname -r)" ;;
esac

# 4. Container LXC
if command -v lxc-start >/dev/null 2>&1; then
  bene "LXC installato"
else
  avviso "LXC non installato (lo installera' il pacchetto di Ditto)"
fi

# 5. Sessione grafica
sess="${XDG_SESSION_TYPE:-sconosciuta}"
case "$sess" in
  wayland) bene "Sessione grafica: Wayland" ;;
  x11)
    if command -v cage >/dev/null 2>&1 || command -v weston >/dev/null 2>&1; then
      bene "Sessione grafica: X11, con compositor Wayland annidato gia' presente"
    else
      avviso "Sessione grafica: X11. Serve un compositor annidato (cage o weston), lo installera' Ditto"
    fi ;;
  *) avviso "Sessione grafica non riconosciuta ($sess)" ;;
esac

# 6. Scheda video
gpu=""
if command -v lspci >/dev/null 2>&1; then
  gpu="$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -n 3)"
fi
if [ -n "$gpu" ]; then
  if echo "$gpu" | grep -qi nvidia && [ -e /proc/driver/nvidia/version ]; then
    avviso "Scheda NVIDIA con driver proprietario: la grafica Android usera' il processore (piu' lenta)"
  else
    bene "Scheda video compatibile con l'accelerazione grafica"
  fi
else
  avviso "Non riesco a rilevare la scheda video"
fi

# 7. Memoria e spazio
mem_kb="$(awk '/MemTotal/ {print $2}' /proc/meminfo 2>/dev/null || echo 0)"
mem_gb=$(( mem_kb / 1024 / 1024 ))
if [ "$mem_kb" -ge 3800000 ]; then bene "Memoria RAM: circa ${mem_gb} GB"
else avviso "Memoria RAM: circa ${mem_gb} GB (consigliati almeno 4 GB)"; fi

libero_kb="$(df -Pk /var/lib 2>/dev/null | awk 'NR==2 {print $4}')"
libero_gb=$(( ${libero_kb:-0} / 1024 / 1024 ))
if [ "${libero_kb:-0}" -ge 6000000 ]; then bene "Spazio libero: ${libero_gb} GB"
else avviso "Spazio libero: ${libero_gb} GB (consigliati almeno 6 GB)"; fi

# 8. Waydroid (il motore che Ditto usa sotto)
if command -v waydroid >/dev/null 2>&1; then
  bene "Motore Waydroid gia' installato"
else
  avviso "Motore Waydroid non installato (lo installera' Ditto)"
fi

echo "----------------------------"
echo "Risultato: $ok a posto, $warn avvisi, $fail problemi."
if [ "$fail" -gt 0 ]; then
  echo "Ci sono problemi da risolvere prima di usare Ditto."
  exit 1
fi
echo "Questo computer puo' far girare Ditto."
