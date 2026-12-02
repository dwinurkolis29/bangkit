# Bangkit

Aplikasi pengingat hadist anti-mager: **tahan** satu tombol 2 detik, **baca** 3 hadist dengan menggeser, lalu jaga
**hari berturut-turut**. Jalan penuh tanpa internet. Akun Google (Firebase) itu pilihan, hanya untuk menyimpan hari berturut-turut agar aman saat ganti ponsel.

- Produk: [`docs/PRD …`](docs/PRD%20Aplikasi%20Pengingat%20Hadist%20Anti-Mager%20(Flutter).md)
- Desain layar: [`docs/Bangkit Screens.html`](docs/Bangkit%20Screens.html) · token: [`design/tokens.json`](design/tokens.json)
- Arsitektur: [`docs/architecture/2026-10-09-flutter-architecture-design.md`](docs/architecture/2026-10-09-flutter-architecture-design.md)
- Aturan kode: [`CLAUDE.md`](CLAUDE.md)
- Mengaktifkan login Google: [`docs/firebase-setup.md`](docs/firebase-setup.md) (tanpa ini aplikasi tetap jalan tanpa akun)

## Menjalankan

```bash
make setup        # flutter pub get
make run          # jalankan (device=<id> untuk memilih perangkat)
make check        # analyze + test (jalankan sebelum commit)
make help         # semua perintah
```

Target yang sering dipakai selain itu:

| Perintah | Fungsi |
| --- | --- |
| `make install` | Build debug lalu pasang ke HP lewat adb (data aplikasi tetap) |
| `make clear-data` / `make uninstall` | Kosongkan data / hapus aplikasi di HP (uji pembukaan pertama) |
| `make logs` / `make shot` | Log Flutter dan tangkapan layar dari HP |
| `make sha` | SHA-1/SHA-256 kunci debug untuk didaftarkan di Firebase |
| `make firebase-rules` | Pasang `firebase/firestore.rules` ke proyek Firebase (perlu `firebase login`) |
| `make icons` | Buat ulang semua ikon dari `assets/bangkit.svg` (butuh Pillow) |
| `make test-one file=test/core/progress only="nama tes"` | Satu berkas/folder tes |
| `make jks` | Buat keystore rilis Android (baca catatan di Makefile) |

`make` memakai `fvm flutter` (lihat `FLUTTER` di `Makefile`); ganti dengan `make FLUTTER=flutter …` bila tidak memakai FVM.

## Struktur

```
lib/
  core/        config, account (login), sync (cloud), hadith, progress (streak), reminder (notifikasi), storage, router, utils
  theme/       token design system (Bk*)
  widgets/     komponen design system
  features/    home, reader, settings, auth   (masing-masing presentation/)
test/          mencerminkan lib/
design/        tokens.json, GUIDELINES.md, components/, fonts/
firebase/      firestore.rules
```

## Sebelum rilis (dari PRD)

- [ ] Hadist di `assets/hadith.json` **belum ditinjau ahli hadist**; saat ini draf awal (15 hadist, target ±50). Jangan rilis tanpa tinjauan.
- [ ] Alamat email "Laporkan kesalahan hadist": ganti `AppConfig.reportEmail` di `lib/core/config/app_config.dart`.
- [ ] Proyek Firebase + `google-services.json` + SHA-1/SHA-256 + aturan Firestore (`docs/firebase-setup.md`); tanpa ini login tidak muncul.
- [ ] URL kebijakan privasi dan URL permintaan hapus data untuk formulir Data safety Google Play.
- [ ] Teks kebijakan privasi final untuk toko aplikasi (ringkasan sementara ada di `info_sheets.dart`).
- [ ] Berkas font Courier Prime di `design/fonts/` (lihat `design/fonts/README.md`).
- [x] Ikon aplikasi (Android adaptif + bertema + notifikasi, iOS): lihat `design/brand/README.md`.
- [ ] Tangkapan layar, deskripsi toko, penandatanganan rilis Android.
