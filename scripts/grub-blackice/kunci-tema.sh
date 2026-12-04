#!/bin/bash
# Kunci tema GRUB agar tidak direset update grub-theme-garuda.
# Pakai: sudo bash ~/Backup/grub-blackice/kunci-tema.sh            (BLACKICE)
#        sudo bash ~/Backup/grub-blackice/kunci-tema.sh hitam-putih
#        sudo bash ~/Backup/grub-blackice/kunci-tema.sh garuda      (hapus kunci, kembali ke bawaan Garuda)
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Jalankan dengan sudo"; exit 1; }
TEMA="${1:-blackice}"
F=/etc/default/grub.d/99-tema-saya.cfg
if [[ "$TEMA" == "garuda" ]]; then
    rm -f "$F"; echo ":: Kunci dihapus, tema mengikuti /etc/default/grub (Garuda)."
else
    T="/usr/share/grub/themes/$TEMA/theme.txt"
    [[ -f "$T" ]] || { echo "Tema tidak ada: $T"; exit 1; }
    GFX=auto; [[ "$TEMA" == "blackice" ]] && GFX="1920x1200,1920x1080,auto"
    cat > "$F" <<CFG
# Dibaca SETELAH /etc/default/grub, jadi menang walau paket grub-theme-garuda mereset file itu.
GRUB_THEME="$T"
GRUB_GFXMODE="$GFX"
CFG
    echo ":: Tema dikunci: $TEMA ($GFX)"
fi
grub-mkconfig -o /boot/grub/grub.cfg 2>&1 | grep -E 'Found theme|tema|error|galat' || true
