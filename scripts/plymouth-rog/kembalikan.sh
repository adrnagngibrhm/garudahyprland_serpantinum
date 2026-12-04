#!/bin/bash
# Lepas Plymouth, kembali ke boot tanpa animasi. Jalankan: sudo bash ~/Backup/plymouth-rog/kembalikan.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Jalankan dengan sudo"; exit 1; }
sed -i -E "s/^(GRUB_CMDLINE_LINUX_DEFAULT=['\"])splash /\1/; s/^(GRUB_CMDLINE_LINUX_DEFAULT=.*) splash\b/\1/" /etc/default/grub
grep -E '^GRUB_CMDLINE_LINUX_DEFAULT=' /etc/default/grub
rm -f /etc/dracut.conf.d/50-plymouth.conf
pacman -Rns --noconfirm plymouth || true
rm -rf /usr/share/plymouth/themes/rog_arch /usr/share/plymouth/themes/rog_dev
grub-mkconfig -o /boot/grub/grub.cfg >/dev/null 2>&1
dracut-rebuild
echo ":: Plymouth sudah dilepas."
