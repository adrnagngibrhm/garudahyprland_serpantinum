#!/bin/bash
# Kembali ke tema GRUB hitam-putih. Jalankan: sudo bash ~/Backup/grub-blackice/kembalikan.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Jalankan dengan sudo"; exit 1; }
DEF=/etc/default/grub
sed -i -E 's|^#?GRUB_THEME=.*|GRUB_THEME="/usr/share/grub/themes/hitam-putih/theme.txt"|' "$DEF"
sed -i -E 's|^#?GRUB_GFXMODE=.*|GRUB_GFXMODE=auto|' "$DEF"
grub-mkconfig -o /boot/grub/grub.cfg >/dev/null 2>&1
grep -E '^GRUB_(THEME|GFXMODE)=' "$DEF"; echo ":: Kembali ke tema hitam-putih."
