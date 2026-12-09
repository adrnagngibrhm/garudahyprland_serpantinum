#!/bin/bash
# Update Serpantinum dari GitHub + patch bar transparan (bar.opacity).
# Pakai:  bash ~/Backup/update-serpantinum.sh            cek & update kalau ada versi baru
#         bash ~/Backup/update-serpantinum.sh --paksa    build ulang walau versi sama
#         bash ~/Backup/update-serpantinum.sh --kembali  pasang lagi versi sebelumnya
set -euo pipefail
[ "$EUID" -eq 0 ] && { echo "Jalankan TANPA sudo (sudo diminta sendiri saat memasang)."; exit 1; }
REPO=ilyamiro
TEMPLATE="$HOME/Backup/serpantinum-template"
BUILDS="$HOME/Backup/serpantinum-builds"
KERJA="$HOME/.cache/serpantinum-update"
BAR=/usr/share/serpantinum/src/quickshell/bar/Bar.qml

terbaru() { curl -fsSL --connect-timeout 15 --retry 3 "https://api.github.com/repos/$REPO/$1/releases/latest" | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].lstrip("v"))'; }
mulai_ulang() {
    echo ":: Memulai ulang Serpantinum"
    serpantinum kill >/dev/null 2>&1 || true
    sleep 2
    (cd "$HOME" && setsid -f serpantinumd start >/dev/null 2>&1)
    sleep 3
}
pasang() {  # $1 = folder berisi paket
    sudo pacman -U --needed "$1"/serpantinum-*.pkg.tar.zst
    mulai_ulang
    echo ":: Terpasang: $(pacman -Q serpantinum)"
    if grep -q 'Config.rawSettings.bar.opacity / 100.0' "$BAR"; then echo ":: Patch bar: OK"; else echo "!! Patch bar TIDAK ada di $BAR"; fi
    grep -h 'patch-launcher' "$KERJA"/*/build.log 2>/dev/null | tail -2 | sed 's/^/:: /'
}

SEKARANG=$(pacman -Q serpantinum | awk '{print $2}')

if [ "${1:-}" = "--kembali" ]; then
    mapfile -t ADA < <(ls -1 "$BUILDS" | sort -V)
    LAMA=""
    for v in "${ADA[@]}"; do [ "$v" = "$SEKARANG" ] && break; LAMA="$v"; done
    [ -z "$LAMA" ] && { echo "Tidak ada versi lebih lama dari $SEKARANG di $BUILDS"; echo "Tersedia: ${ADA[*]}"; exit 1; }
    echo ":: Kembali dari $SEKARANG ke $LAMA"
    sudo pacman -U "$BUILDS/$LAMA"/serpantinum-*.pkg.tar.zst
    mulai_ulang; echo ":: Terpasang: $(pacman -Q serpantinum)"; exit 0
fi

echo ":: Mengecek versi terbaru..."
VER=$(terbaru serpantinum)
echo "   terpasang: $SEKARANG   terbaru: $VER"
if [ "${SEKARANG%-*}" = "$VER" ] && [ "${1:-}" != "--paksa" ]; then
    echo ":: Sudah versi terbaru. Tidak ada yang perlu dilakukan."; exit 0
fi
SKI=$(terbaru Ski); AUDIO=$(terbaru serpantinum-audio); GAMMA=$(terbaru serpantinum-gamma); CORE=$(terbaru serpantinum-core)
echo "   komponen: ski $SKI, audio $AUDIO, gamma $GAMMA, core $CORE"
# versi sama dengan yang terpasang (mis. --paksa): naikkan pkgrel agar pacman mau memasang ulang
REL=1; [ "${SEKARANG%-*}" = "$VER" ] && REL=$(( ${SEKARANG##*-} + 1 ))

echo ":: Catatan rilis v$VER:"
curl -fsSL --connect-timeout 15 "https://api.github.com/repos/$REPO/serpantinum/releases/latest" | python3 -I -c 'import json,sys; b=(json.load(sys.stdin).get("body") or "").strip().splitlines(); print("\n".join("   "+l for l in b[:15]) or "   (kosong)")'
read -rp ":: Lanjut build & pasang v$VER? [y/N] " j; [[ "$j" =~ ^[yY]$ ]] || { echo "Batal."; exit 0; }

DIR="$KERJA/$VER"; rm -rf "$DIR"; mkdir -p "$DIR"
cp "$TEMPLATE"/PKGBUILD "$TEMPLATE"/serpantinum.install "$TEMPLATE"/patch-launcher.py "$DIR"/
cd "$DIR"
sed -i -E "s/^pkgver=.*/pkgver=$VER/; s/^pkgrel=.*/pkgrel=$REL/; s/^_skiver=.*/_skiver=$SKI/; s/^_audiover=.*/_audiover=$AUDIO/; s/^_gammaver=.*/_gammaver=$GAMMA/; s/^_corever=.*/_corever=$CORE/" PKGBUILD
echo ":: Mengunduh sumber & menghitung checksum"
updpkgsums >/dev/null
for x in "Ski $SKI ski" "serpantinum-audio $AUDIO serpantinum-audio" "serpantinum-gamma $GAMMA serpantinum-gamma" "serpantinum-core $CORE serpantinum-core"; do
    set -- $x; f="$3-$2-x86_64-linux.tar.gz"
    resmi=$(curl -fsSL --connect-timeout 15 "https://github.com/$REPO/$1/releases/download/v$2/SHA256SUMS" | grep -F "$f" | cut -d' ' -f1)
    [ -n "$resmi" ] && [ "$resmi" = "$(sha256sum "$f" | cut -d' ' -f1)" ] || { echo "!! Checksum $f tidak cocok dengan SHA256SUMS resmi. Dibatalkan."; exit 1; }
done
echo "   checksum komponen cocok dengan SHA256SUMS resmi"
echo ":: Build (patch bar diterapkan; build GAGAL dan tidak ada yang dipasang kalau patch tidak cocok lagi)"
if ! makepkg -f >"$DIR/build.log" 2>&1; then
    echo "!! Build gagal. Serpantinum $SEKARANG tetap terpasang, tidak ada yang berubah."
    echo "   Log: $DIR/build.log"; tail -5 "$DIR/build.log"; exit 1
fi
SIMPAN="$BUILDS/$VER-$REL"; mkdir -p "$SIMPAN"; mv "$DIR"/*.pkg.tar.zst "$SIMPAN"/
pasang "$SIMPAN"
# simpan 3 versi terakhir saja
ls -1 "$BUILDS" | sort -V | head -n -3 | while read -r v; do rm -rf "$BUILDS/$v"; done
rm -rf "$DIR"
echo ":: Selesai. Kalau ada masalah: bash ~/Backup/update-serpantinum.sh --kembali"
