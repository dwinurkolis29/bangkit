# Rilis Google Play — Bangkit

Ikuti `PLAYBOOK` dari XyberAgenda (urutan dan jebakan umum). Berkas di folder ini:

| Berkas | Isi |
|---|---|
| `listing.md` | Nama, deskripsi singkat/lengkap, catatan rilis |
| `play-console-forms.md` | Hasil audit + jawaban semua formulir App content |
| `privacy-policy.html` | Kebijakan privasi untuk di-hosting (ada placeholder, lihat bawah) |
| `app-icon-512.png` | Ikon 512×512 |
| `feature-graphic-1024x500.png` | Feature graphic |
| `screenshots/` | 5 screenshot ponsel 1080×2240 (Beranda, hadist, selesai, Beranda selesai, Pengaturan) |
| `tools/feature_graphic.py`, `tools/data_safety_csv.py` | Pembuat grafis dan CSV Data safety |

## Status

Siap: AAB bertanda tangan (`make build-aab` → `build/app/outputs/bundle/release/app-release.aab`, 46 MB, kunci `Bangkit.jks`),
audit izin/SDK, ikon, feature graphic, teks listing, jawaban formulir, draf kebijakan privasi.

## Yang harus Anda kerjakan

1. **Isi placeholder** di `privacy-policy.html`: `[NAMA PENGEMBANG]`, `[EMAIL-KONTAK]` (`grep -n "\[" play-store/privacy-policy.html`).
2. **Hosting** kebijakan privasi di URL HTTPS publik tanpa login (GitHub Pages, Netlify, domain sendiri). Cek: `curl -sIL <URL>` harus 200.
3. **Perbarui aplikasi:** `lib/core/config/app_config.dart` → `privacyPolicyUrl` masih `https://example.com/...`. Ganti ke URL asli.
   Sheet privasi (`lib/core/widgets/privacy_sheet.dart`) masih memuat kotak "Ringkasan ini draf desain, wajib ditinjau tim legal". Putuskan teks akhirnya, lalu **build ulang AAB** (naikkan `+N` di `pubspec.yaml` bila sudah pernah diunggah).
4. **Tinjauan ahli hadist** (CLAUDE.md, PRD bagian 8 dan 10): layar Pengaturan menyatakan hadist "ditinjau ahli hadist". Pastikan benar sebelum rilis, atau ubah kalimatnya.
5. **Screenshot:** sudah ada 5, diambil tanpa akun (aplikasi sementara dengan ID paket berbeda, sudah dicopot; data ponsel Anda tidak tersentuh). Unggah semuanya di Console.
6. **Firebase:** tambahkan SHA-1/SHA-256 kunci upload dan App signing key (lihat `play-console-forms.md` bagian 3); pastikan `firebase/firestore.rules` terbaru sudah terpasang (`make firebase-rules`).
7. **Data safety CSV:** butuh template dari Console (tidak bisa dibuat dari sini). Lihat `play-console-forms.md` bagian 2.
8. Keputusan: kategori, target usia (disarankan 13+), email kontak Console, jenis akun developer (pribadi baru = closed test 14 hari).
9. **Cadangkan** `android/app/Bangkit.jks` dan `android/key.properties` (di-ignore git) ke password manager/penyimpanan offline. Kunci hilang = tidak bisa memperbarui lewat kunci itu.

## Catatan teknis

`android/app/build.gradle.kts` menandatangani rilis lewat `keystore.gradle.kts` bila `android/key.properties` ada (tanpanya memakai kunci debug).
`android/app/keystore.gradle.kts` (hasil `make jks`, templatenya sudah diperbaiki di Makefile) di-apply bila `key.properties` ada.
