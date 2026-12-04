#!/bin/bash
# Pasang animasi boot Plymouth "rog_arch" (opendesktop.org/p/2357361).
# Jalankan: sudo bash ~/Backup/plymouth-rog/pasang.sh        (ganti tulisan: ... pasang.sh rog_dev)
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Jalankan dengan sudo"; exit 1; }
TEMA="${1:-rog_arch}"
SRC="$(cd "$(dirname "$0")" && pwd)"
[[ -f "$SRC/$TEMA/$TEMA.plymouth" ]] || { echo "Tema $TEMA tidak ada"; exit 1; }
DEF=/etc/default/grub

echo ":: 1/5 Memasang plymouth"
pacman -S --needed --noconfirm plymouth

echo ":: 2/5 Menyalin tema"
for t in rog_arch rog_dev; do rm -rf "/usr/share/plymouth/themes/$t"; cp -r "$SRC/$t" /usr/share/plymouth/themes/; done
plymouth-set-default-theme "$TEMA"
echo "   tema aktif: $(plymouth-set-default-theme)"

echo ":: 3/5 Memastikan plymouth masuk initramfs"
echo 'add_dracutmodules+=" plymouth "' > /etc/dracut.conf.d/50-plymouth.conf

echo ":: 4/5 Menambah 'splash' ke GRUB"
cp -a "$DEF" "$DEF.sebelum-plymouth.$(date +%Y%m%d%H%M%S)"
grep -qE "^GRUB_CMDLINE_LINUX_DEFAULT=.*\bsplash\b" "$DEF" || sed -i -E "s/^(GRUB_CMDLINE_LINUX_DEFAULT=['\"])/\1splash /" "$DEF"
grep -E '^GRUB_CMDLINE_LINUX_DEFAULT=' "$DEF"
grub-mkconfig -o /boot/grub/grub.cfg >/dev/null 2>&1 && echo "   grub.cfg diperbarui"

echo ":: 5/5 Membuat ulang initramfs (dracut, ±1 menit)"
dracut-rebuild
lsinitrd /boot/initramfs-linux-zen.img 2>/dev/null | grep -q "themes/$TEMA" && echo "   OK: tema ada di initramfs" || echo "   PERINGATAN: tema tidak ditemukan di initramfs"
echo ":: Selesai. Reboot untuk melihat animasinya."
