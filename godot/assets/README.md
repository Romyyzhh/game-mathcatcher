# Aset Gambar (opsional)

Game ini menggambar semua visual secara prosedural, jadi tetap berjalan tanpa
satu pun file PNG di folder ini. Jika Anda men-generate aset AI, simpan dengan
nama dan ukuran berikut; node akan otomatis memakai tekstur tersebut.

| File | Ukuran | Keterangan |
| --- | --- | --- |
| `backgrounds/main_menu_bg.png` | 1280x720 | Latar menu utama |
| `backgrounds/lv1_forest_bg.png` | 1920x720 | Parallax Level 1 (forest) |
| `backgrounds/lv2_cave_bg.png` | 1920x720 | Parallax Level 2 (cave) |
| `backgrounds/lv3_castle_bg.png` | 1920x720 | Parallax Level 3 (castle) |
| `sprites/nara_spritesheet.png` | 512x512, grid 4x4 (128x128) | Nara: idle / lari / lompat-jatuh / tangkap-hurt |
| `sprites/bat_spritesheet.png` | 384x128, 3 frame | Kelelawar (cadangan) |
| `sprites/raja_kacau_spritesheet.png` | 512x256, 4 frame | Boss (cadangan) |
| `tiles/platform_tileset.png` | 512x256, grid 64x64 | Tileset (cadangan) |
| `ui/items_and_icons.png` | 512x256, grid 64x64 | Ikon item (cadangan) |

Catatan: `nara_spritesheet.png` dibaca otomatis oleh `Player.gd` bila ada.
Latar `main_menu_bg.png` dan `lv*_bg.png` dibaca oleh `MainMenu.gd` dan
`scripts/Backdrop.gd`. File lain disiapkan untuk pengembangan lanjutan.
