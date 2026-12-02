# Isian Play Console — Bangkit (`id.nurkolis.bangkit`)

Diturunkan dari kode (manifest rilis hasil merge, `pubspec.yaml`, `firestore.rules`, `docs/firebase-setup.md`). Bertanda **[ISI]** hanya Anda yang tahu. Periksa ulang bila ada fitur atau SDK baru.

## Hasil audit

- **Izin di manifest rilis:** `INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `USE_BIOMETRIC`/`USE_FINGERPRINT` (ikut dari Firebase Auth, tidak dipakai langsung), `READ_GSERVICES`. **Tidak ada `AD_ID`**, lokasi, kontak, kamera, penyimpanan, atau `SCHEDULE_EXACT_ALARM`.
- **SDK:** Firebase Auth + Cloud Firestore + Google Sign-In saja. Tanpa Analytics, Crashlytics, iklan.
- **Target API 36**, minSdk 26. `versionName 1.0.0`, `versionCode 1` (naikkan di `pubspec.yaml` bagian `+N` setiap upload).
- **Data keluar dari ponsel hanya bila:** pengguna masuk dengan Google (profil: nickname, streak, best, lastSuccess, pengaturan pengingat) atau mengirim laporan kesalahan hadist (anonim).

## 1. App content

| Formulir | Jawaban |
|---|---|
| Privacy policy | URL hosting `privacy-policy.html` (lihat README langkah 2) |
| App access | **All functionality is available without special access** (akun opsional, tanpa login wajib) |
| Ads | **No** |
| Content rating (IARC) | Kategori *Utility/Productivity/Other*. Semua kekerasan/seksual/judi/zat: No. Konten agama bersifat informasi: jawab sesuai pertanyaan, hasil diharapkan Everyone. **[ISI email]** |
| Target audience | PRD menyasar 15–30 tahun. Disarankan **13+** (Google Sign-In butuh 13+). Bukan untuk anak, jadi bukan Families. **[PUTUSKAN]** |
| Data safety | Lihat bagian 2 |
| Government apps | No |
| Financial features | None |
| Health | No |
| Advertising ID | No (tidak ada izin `AD_ID`) |
| News / COVID-19 | No |
| Account deletion | Aplikasi **membuat akun** (Google). Isi: jalur di aplikasi *Pengaturan → Hapus akun*; URL web = `<URL kebijakan>#hapus-data` (ada di `privacy-policy.html` bagian 5). |

## 2. Data safety

Overview:
- Mengumpulkan data pengguna? **Yes** (hanya saat masuk atau kirim laporan).
- Semua terenkripsi saat transit? **Yes**.
- Cara meminta penghapusan data? **Yes**, URL = `<URL kebijakan>#hapus-data`.
- Tidak ada tipe data yang ditandai *Shared* (Firebase memproses atas nama kita).

| Tipe | Collected | Opsional | Tujuan | Sumber |
|---|---|---|---|---|
| Personal info → Name | Yes | Ya | App functionality, Account management | Nama Google + nama panggilan |
| Personal info → Email address | Yes | Ya | App functionality, Account management | Firebase Auth |
| Personal info → User IDs | Yes | Ya | App functionality, Account management | UID Firebase |
| App activity → App interactions | Yes | Ya | App functionality | streak, best, lastSuccess, pengingat |
| App activity → Other user-generated content | Yes | Ya | App functionality | note laporan kesalahan |
| Lokasi, kontak, foto, file, audio, keuangan, kesehatan, Device IDs, Advertising ID, crash/performa | **No** | — | — | — |

Ephemeral: **No** untuk semuanya.

**Yang perlu dicek sendiri:** halaman Google "Understand how Firebase handles data" (Authentication, Firestore). Bila di sana Firebase disebut mengumpulkan *Device or other IDs* atau *IP*, tambahkan tipenya (ubah `SELECTED` di `tools/data_safety_csv.py`).

Cara impor: Console → App content → Data safety → Manage → *Export to CSV* (template), lalu
```bash
python3 play-store/tools/data_safety_csv.py template.csv play-store/data-safety-import.csv
```
Isi `DELETION_URL` di skrip lebih dulu. Skrip berhenti bila ada ID yang tidak ada di template. Impor lalu **periksa ringkasan** di Console.

## 3. Release
- Mulai dari **Internal testing**, unggah `build/app/outputs/bundle/release/app-release.aab` (`make build-aab`). Aktifkan **Play App Signing**; `android/app/Bangkit.jks` adalah kunci upload.
- Akun developer **pribadi** baru: wajib *closed test* ≥12 penguji selama 14 hari sebelum produksi. **[ISI jenis akun]**
- Negara: Indonesia (tambah sesuai kebutuhan). Harga: Free.
- Setelah App Signing aktif, tambahkan SHA-1/SHA-256 **App signing key** dari Play Console (Setup → App signing) ke Firebase, kalau tidak masuk dengan Google gagal di versi dari Play (lihat `docs/firebase-setup.md`).

Sidik jari kunci upload (untuk Firebase):
- SHA-1: `EF:86:F7:D4:0E:95:E1:E0:43:78:D7:38:87:7E:71:CF:87:CB:E0:AB`
- SHA-256: `6F:FE:EE:AD:FD:16:9F:AD:99:FC:39:5F:A5:C2:4A:36:A9:2C:03:CF:79:BC:44:AC:78:A6:BB:69:97:C1:7A:5F`
