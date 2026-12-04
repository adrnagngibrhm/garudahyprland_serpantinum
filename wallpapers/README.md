# Wallpapers

Gambar wallpaper **tidak** disertakan di repo ini. Sebagian besar adalah fan art anime karya kreator lain (kebanyakan dari Pinterest), jadi bukan hak saya untuk menyebarkannya, dan ukurannya juga besar.

## Lokasi

Serpantinum hanya membaca folder **`~/Pictures/Wallpapers/`** (tanpa subfolder). Pilih wallpaper dengan `SUPER + W`. Video (`.mp4`) juga bisa jadi wallpaper hidup.

## Koleksi saya

Anime: Solo Leveling (Sung Jin-Woo), Attack on Titan (Eren, Mikasa, Levi), Naruto (Kakashi, Itachi, Sasuke, Naruto & Kurama), Jujutsu Kaisen (Gojo, Mahoraga vs Sukuna), Demon Slayer (Zenitsu), One Piece (Zoro), My Hero Academia (Deku), Bleach (Ichigo), Hunter x Hunter (Killua), Blue Lock (Isagi), Bocchi the Rock, Alya, Elaina, Shinoa, Persona 5 (Ren Amamiya), Lord of the Mysteries, Honkai Star Rail (Firefly).

Mobil: BMW, Nissan GT-R R34, McLaren Senna, Honda Civic. Lainnya: Spider-Man, awan senja, black hole.

Cari dengan nama-nama di atas di Pinterest, Wallhaven, atau MoeWalls (untuk video).

## Membuat wallpaper tetap HD

Banyak gambar dari Pinterest berukuran kecil (sekitar 736 px) dan kadang **disimpan miring 90°** supaya pas di layar HP. Kalau langsung dipakai, hasilnya buram atau terpotong.

```bash
sudo pacman -S waifu2x-ncnn-vulkan imagemagick
bash scripts/wallpaper-hd.sh             # default 1920x1200
bash scripts/wallpaper-hd.sh 2560x1600   # ukuran layar lain
```

Yang dilakukan skrip:
1. Gambar yang lebih kecil dari layar diperbesar dengan AI (waifu2x, model anime, 2× atau 4×). Hasilnya tetap tajam, tidak seperti pembesaran biasa.
2. Gambar landscape dipotong sedikit di tepi supaya penuh satu layar.
3. Gambar portrait ditaruh utuh di tengah dengan latar blur dari gambar yang sama.
4. File asli dipindah ke `~/Pictures/Wallpaper-asli/`, tidak dihapus. Video tidak disentuh.

**Gambar yang tersimpan miring:** putar dulu ke arah yang benar sebelum menjalankan skrip, misalnya `magick gambar.jpg -rotate -90 gambar.jpg` (atau `90`). Kalau tidak, skrip akan menganggapnya portrait.

Kalau thumbnail di `SUPER + W` belum berubah: `cd ~ && serpantinum reload`.
