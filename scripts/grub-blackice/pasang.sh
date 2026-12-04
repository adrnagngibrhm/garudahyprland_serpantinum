#!/bin/bash
# Pasang tema GRUB BLACKICE (github.com/TomorrowX6/arch-grub). Jalankan: sudo bash ~/Backup/grub-blackice/pasang.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Jalankan dengan sudo"; exit 1; }
SRC="$(cd "$(dirname "$0")" && pwd)/blackice"
TUJUAN=/usr/share/grub/themes/blackice
DEF=/etc/default/grub
cp -a "$DEF" "$DEF.sebelum-blackice.$(date +%Y%m%d%H%M%S)"
rm -rf "$TUJUAN"; mkdir -p "$TUJUAN"; cp -r "$SRC"/. "$TUJUAN"/
sed -i -E "s|^#?GRUB_THEME=.*|GRUB_THEME=\"$TUJUAN/theme.txt\"|" "$DEF"
sed -i -E 's|^#?GRUB_GFXMODE=.*|GRUB_GFXMODE="1920x1200,1920x1080,auto"|' "$DEF"
grep -E '^GRUB_(THEME|GFXMODE)=' "$DEF"
grub-mkconfig -o /boot/grub/grub.cfg 2>&1 | grep -iE 'theme|tema|error|galat|done|selesai' || true
echo ":: Selesai. Tema GRUB BLACKICE terpasang, terlihat saat reboot."
