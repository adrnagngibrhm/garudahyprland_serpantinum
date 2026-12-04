#!/bin/bash
# Sesuaikan semua wallpaper gambar di ~/Pictures/Wallpapers ke ukuran layar (default 1920x1200) dan buat tetap tajam.
#   - Gambar kecil diperbesar dengan AI (waifu2x-ncnn-vulkan, model anime) lalu dipas ke layar.
#   - Gambar landscape: diperbesar lalu dipotong sedikit di tepi supaya penuh.
#   - Gambar portrait: gambar utuh di tengah, sisi kiri/kanan diisi versi blur dari gambar yang sama.
#   - File asli dipindah ke ~/Pictures/Wallpaper-asli (tidak dihapus). Video tidak disentuh.
# Pakai: bash ~/Backup/wallpaper-hd.sh            (proses gambar yang belum diproses)
#        bash ~/Backup/wallpaper-hd.sh 2560x1600  (ukuran layar lain)
set -euo pipefail
DIR="$HOME/Pictures/Wallpapers"
ASLI="$HOME/Pictures/Wallpaper-asli"
UKURAN="${1:-1920x1200}"
W="${UKURAN%x*}"; H="${UKURAN#*x}"
KERJA="$(mktemp -d "${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-hd.XXXXXX")"
trap 'rm -rf "$KERJA"' EXIT
mkdir -p "$ASLI"
AI=1; command -v waifu2x-ncnn-vulkan >/dev/null || { AI=0; echo "!! waifu2x-ncnn-vulkan belum terpasang: memakai pembesaran biasa (lebih buram)."; echo "   Pasang dulu: sudo pacman -S waifu2x-ncnn-vulkan"; }

# Nama baru untuk file yang namanya tidak rapi / tanpa ekstensi
declare -A GANTI=(
  ["sung jin woo_..hd wallpaper"]="sung-jin-woo"
  ["znts._#anime #animeart #animeai #ai #aiart #aiartcommunity #midjourney #midjourneyart #"]="zenitsu-3"
  ["Anime- #sololeveling 👑🔮🗿.jpeg"]="solo-leveling-2"
  ["-_-.jpeg"]="mobil-malam"
)

perbesar() {  # $1 masuk, $2 keluar(png), $3 faktor (1,2,4) — AI kalau ada
    if [ "$AI" = 1 ] && [ "$3" -gt 1 ]; then
        waifu2x-ncnn-vulkan -i "$1" -o "$2" -n 1 -s "$3" -f png >/dev/null 2>&1 && return 0
        echo "   (waifu2x gagal, pakai pembesaran biasa)"
    fi
    magick "$1" -filter Lanczos -resize "$3"00% "$2"
}

n=0; lewat=0
shopt -s nullglob
for f in "$DIR"/*; do
    [ -f "$f" ] || continue
    nama="$(basename "$f")"
    case "${nama,,}" in *.mp4|*.mkv|*.webm|*.mov|*.gif) continue ;; esac
    magick identify "$f[0]" >/dev/null 2>&1 || { echo "-- lewati (bukan gambar): $nama"; continue; }
    read -r iw ih < <(magick identify -format '%w %h\n' "$f[0]")
    # sudah pas ukuran layar -> lewati
    if [ "$iw" -eq "$W" ] && [ "$ih" -eq "$H" ]; then lewat=$((lewat+1)); continue; fi

    dasar="${GANTI[$nama]:-${nama%.*}}"
    keluar="$DIR/$dasar.jpg"
    [ -e "$ASLI/$nama" ] && { echo "-- lewati (sudah pernah diproses, asli ada di Wallpaper-asli): $nama"; continue; }

    potret=0; [ $((iw*H)) -lt $((ih*W)) ] && potret=1
    # faktor perbesaran yang dibutuhkan untuk menutup layar (landscape) atau tinggi layar (portrait)
    if [ "$potret" = 1 ]; then butuh=$(python3 -I -c "print($H/$ih)"); else butuh=$(python3 -I -c "print(max($W/$iw,$H/$ih))"); fi
    faktor=$(python3 -I -c "b=$butuh; print(1 if b<=1 else 2 if b<=2 else 4)")

    printf '>> %-40s %4sx%-4s %s x%s\n' "$nama" "$iw" "$ih" "$([ $potret = 1 ] && echo portrait || echo landscape)" "$faktor"
    besar="$KERJA/besar.png"
    perbesar "$f" "$besar" "$faktor"

    if [ "$potret" = 1 ]; then
        magick "$besar" -resize "${W}x${H}^" -gravity center -extent "${W}x${H}" -blur 0x28 -modulate 70 "$KERJA/latar.png"
        magick "$besar" -filter Lanczos -resize "x${H}" "$KERJA/depan.png"
        magick "$KERJA/latar.png" "$KERJA/depan.png" -gravity center -composite -quality 95 "$keluar.tmp.jpg"
    else
        magick "$besar" -filter Lanczos -resize "${W}x${H}^" -gravity center -extent "${W}x${H}" -quality 95 "$keluar.tmp.jpg"
    fi
    mv "$f" "$ASLI/$nama"
    mv "$keluar.tmp.jpg" "$keluar"
    n=$((n+1))
done
echo ":: Selesai: $n gambar diproses ke ${W}x${H}, $lewat sudah pas. Asli disimpan di $ASLI"
echo "   Buka SUPER + W. Kalau thumbnail belum berubah: cd ~ && serpantinum reload"
