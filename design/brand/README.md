# Merek dan ikon aplikasi

Sumber: `assets/bangkit.svg` (lambang: cincin tahan putus-putus, tombol hitam dengan bayangan keras, fajar terbit, buku terbuka).
Semua ikon dibuat dari geometri SVG itu oleh `tool/icons/generate_icons.py`; jangan mengedit PNG hasilnya dengan tangan.

```bash
python3 tool/icons/generate_icons.py      # butuh Pillow (pip install pillow)
```

## Keputusan

- **Tanpa teks.** Tulisan "BANGKIT" dan "HADIST · STREAK" pada SVG tidak dipakai di ikon: tidak terbaca di ukuran kecil, dan produk memakai istilah "hari berturut-turut", bukan "streak". Nama aplikasi sudah tampil di bawah ikon oleh peluncur.
- **Tanpa kartu dan bingkai.** Bingkai buku catatan di SVG dibuang; peluncur sudah memberi bentuk (lingkaran, squircle, kotak bulat).
- **Latar krem `screen` (#F6F1E8)** di semua ikon; satu-satunya warna lain adalah `ink` dan aksen `accent` dari `design/tokens.json`.
- **Zona aman:** diameter cincin = 60% kanvas pada lapisan adaptif Android (zona aman 66/108), 74-78% pada ikon penuh.

## Keluaran

| Platform | Berkas | Isi |
| --- | --- | --- |
| Android | `res/mipmap-*/ic_launcher.png` | Ikon biasa (latar krem penuh) |
| Android | `res/drawable-*/ic_launcher_foreground.png` | Lapisan depan ikon adaptif (transparan) |
| Android | `res/drawable-*/ic_launcher_monochrome.png` | Siluet untuk ikon bertema (Android 13+) |
| Android | `res/drawable-*/ic_stat_bangkit.png` | Ikon kecil notifikasi (putih, tanpa cincin) |
| Android | `res/mipmap-anydpi-v26/ic_launcher.xml`, `values/colors.xml` | Perakit ikon adaptif dan warna latar |
| iOS | `ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png` | Semua ukuran, tanpa alpha |
| Toko | `design/brand/icon_1024.png`, `play_store_512.png` | Master 1024 dan ikon Play Store |

Layar peluncuran Android memakai latar krem yang sama (`launch_background.xml`).

## Mengubah lambang

Ubah `assets/bangkit.svg`, samakan geometri di `generate_icons.py` (konstanta di bagian atas berkas), jalankan ulang, lalu `make check`
(tes `test/branding/app_icons_test.dart` menjaga ukuran, alpha, dan kelengkapan berkas).
