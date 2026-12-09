#!/bin/bash
# Terapkan patch peluncur (emoji iPhone + panah kiri/kanan) ke Serpantinum yang sudah terpasang.
# Jalankan: sudo bash ~/Backup/pasang-patch-launcher.sh
# Batalkan: sudo bash ~/Backup/pasang-patch-launcher.sh --kembali
set -euo pipefail
[ "$EUID" -eq 0 ] || { echo "Jalankan dengan sudo: sudo bash $0"; exit 1; }
RUMAH=$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)
DIR_SKRIP="$(cd "$(dirname "$0")" && pwd)"
L=/usr/share/serpantinum/src/quickshell/launcher/Launcher.qml
ASLI="$RUMAH/Backup/Launcher.qml.asli-$(pacman -Q serpantinum | awk '{print $2}')"

if [ "${1:-}" = "--kembali" ]; then
    [ -f "$ASLI" ] || { echo "Cadangan $ASLI tidak ada"; exit 1; }
    cp "$ASLI" "$L"; echo ":: Peluncur dikembalikan ke aslinya."
else
    [ -f "$ASLI" ] || { cp "$L" "$ASLI"; chown "${SUDO_USER:-root}": "$ASLI"; echo ":: Cadangan asli: $ASLI"; }
    python3 -I "$DIR_SKRIP/serpantinum-template/patch-launcher.py" "$L"
fi
echo ":: Selesai. Muat ulang Serpantinum (tanpa sudo):  cd ~ && serpantinum restart"
