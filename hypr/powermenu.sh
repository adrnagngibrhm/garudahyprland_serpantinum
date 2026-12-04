#!/bin/bash
# Menu daya, dipanggil saat tombol power ditekan sebentar.
echo "$(date +%T) dipanggil" >> "${XDG_RUNTIME_DIR:-/tmp}/powermenu.log"
pgrep -x wofi >/dev/null && exit 0
MATI="⏻  Shutdown"; ULANG="󰜉  Reboot"; TIDUR="󰒲  Sleep"; BATAL="󰜺  Cancel"
PILIH=$(printf '%s\n%s\n%s\n%s\n' "$MATI" "$ULANG" "$TIDUR" "$BATAL" | wofi --dmenu --hide-search --prompt "Menu daya" --width 320 --height 290 --cache-file /dev/null) || exit 0
case "$PILIH" in
    "$MATI")  systemctl poweroff ;;
    "$ULANG") systemctl reboot ;;
    "$TIDUR") systemctl suspend ;;
    *) exit 0 ;;
esac
