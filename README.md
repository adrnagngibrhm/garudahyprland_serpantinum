# Garuda Hyprland + Serpantinum

Dotfiles laptop saya: **Garuda Linux** + **Hyprland 0.57 (config Lua)** + shell **[Serpantinum](https://github.com/ilyamiro/serpantinum)**. Layar 1920x1200, tema monokrom hitam-putih.

## Isi

| Folder | Tujuan di sistem | Isi |
|---|---|---|
| `hypr/` | `~/.config/hypr/` | `hyprland.lua`, `configs/*.lua` (keybind, windowrule, animasi, dll.), hypridle, hyprlock, `powermenu.sh` |
| `kitty/` | `~/.config/kitty/` | terminal kitty + tema hitam-putih |
| `serpantinum/` | `~/.config/serpantinum/` | `settings.json` (bar transparan, dock mati) |
| `mpv/` | `~/.config/mpv/` | pemutar video |
| `pipewire/` | `~/.config/pipewire/` | filter mic "Mic Bersih" (pengurang noise) |
| `fontconfig/` | `~/.config/fontconfig/` | emoji gaya iPhone (butuh paket AUR `ttf-apple-emoji`) |
| `bin/` | `~/.local/bin/` | `tangkap-layar`, `rekam-layar` (layar/mic/kamera), `pengingat-baterai`, `mode-proyektor` |
| `systemd/user/` | `~/.config/systemd/user/` | layanan pengingat baterai 20% / 10% / 5% |
| `scripts/` | bebas (saya taruh di `~/Backup/`) | update Serpantinum, kunci tema GRUB, Plymouth, wallpaper HD |
| `wallpapers/` | `~/Pictures/Wallpapers/` | lihat [wallpapers/README.md](wallpapers/README.md) |

## Pasang

```bash
git clone https://github.com/adrnagngibrhm/garudahyprland_serpantinum.git
cd garudahyprland_serpantinum
cp -r hypr kitty mpv pipewire serpantinum fontconfig ~/.config/
cp bin/* ~/.local/bin/ && chmod +x ~/.local/bin/{tangkap-layar,rekam-layar,pengingat-baterai,mode-proyektor}
cp systemd/user/*.service ~/.config/systemd/user/
systemctl --user enable --now pengingat-baterai.service
hyprctl reload
```

Backup dulu config lama sebelum menimpa. Lokasi cuaca di `serpantinum/settings.json` sengaja dikosongkan, Serpantinum akan mengisinya sendiri.

## Shortcut penting

| Tombol | Fungsi |
|---|---|
| `SUPER + T` | terminal kitty |
| `SUPER + A` | penelusuran Serpantinum (aplikasi / files / emoji, pindah tab dengan ← → atau tombol ‹ ›) |
| `SUPER + W` | pilih wallpaper |
| `SUPER + P` | mode proyektor/HDMI: mirror ↔ extended (kanan) |
| `SUPER + SHIFT + F` | layar penuh ↔ biasa |
| `SUPER + SHIFT + R` | menu rekam layar / kamera |
| `SUPER + SHIFT + N` | pindahkan jendela ke workspace kosong baru |

Daftar lengkap ada di `hypr/configs/keybinds.lua`.

## Skrip

- **`scripts/update-serpantinum.sh`**: Serpantinum dibangun lokal, jadi **tidak** ikut `garuda-update`. Skrip ini mengecek rilis terbaru (serpantinum + Ski, audio, gamma, core), mencocokkan checksum dengan `SHA256SUMS` resmi, build dengan template di `scripts/serpantinum-template/`, menyimpan 3 build terakhir, dan bisa `--kembali` ke versi sebelumnya. Jalankan **tanpa** sudo.
- **`scripts/serpantinum-template/patch-launcher.py`**: patch peluncur `SUPER + A` (emoji iPhone, panah kiri/kanan pindah tab). Ikut otomatis saat build lewat `update-serpantinum.sh`; untuk Serpantinum yang sudah terpasang: `sudo bash scripts/pasang-patch-launcher.sh` lalu `serpantinum restart`.
- **`scripts/wallpaper-hd.sh`**: perbesar wallpaper dengan AI (`waifu2x-ncnn-vulkan`) lalu potong pas ukuran layar.
- **`scripts/grub-blackice/`**: tema GRUB [BLACKICE](https://github.com/TomorrowX6/arch-grub). `kunci-tema.sh` menulis `/etc/default/grub.d/99-tema-saya.cfg` supaya tema tidak kembali ke bawaan Garuda setelah update paket `grub-theme-garuda`. Folder tema `blackice/` tidak disertakan, unduh dari repo aslinya.
- **`scripts/plymouth-rog/`**: animasi boot Plymouth [ROG](https://www.opendesktop.org/p/2357361) lewat dracut. Folder tema `rog_arch/` dan `rog_dev/` tidak disertakan, unduh dari halaman aslinya.

## Update seluruh sistem

```bash
sudo garuda-update                      # Garuda, Hyprland, quickshell, paket lain
bash scripts/update-serpantinum.sh      # Serpantinum (terpisah)
```
