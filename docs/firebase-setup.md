# Menyiapkan Firebase untuk Bangkit

Akun itu **pilihan**. Tanpa langkah di bawah, aplikasi tetap terbangun dan jalan penuh tanpa akun
(layar Masuk dan bagian Akun di Pengaturan tidak tampil). Lakukan langkah ini hanya saat siap mengaktifkan login Google.

Yang dipakai: **Firebase Authentication** (Google) dan **Cloud Firestore**. Tidak ada Analytics, Crashlytics, atau iklan.

## 1. Buat proyek dan aplikasi Android

1. Buka <https://console.firebase.google.com> → **Add project** (matikan Google Analytics).
2. **Add app → Android**. Package name: `id.nurkolis.bangkit`.
3. Tambahkan sidik jari **SHA-1 dan SHA-256** (wajib, tanpa ini login Google gagal):

   ```bash
   # kunci debug (untuk make run)
   keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android -keypass android
   ```

   Untuk rilis, tambahkan juga sidik jari kunci rilis, dan sidik jari **App signing key** dari Play Console
   (Setup → App signing) bila memakai Play App Signing.
4. Unduh **`google-services.json`** dan taruh di `android/app/google-services.json`.
   Plugin Gradle `google-services` aktif otomatis bila berkas ini ada.

## 2. Aktifkan Authentication

**Build → Authentication → Sign-in method → Google → Enable.** Isi email dukungan proyek.
Setelah itu unduh ulang `google-services.json`: harus memuat `oauth_client` bertipe 3 (web client), yang dipakai
`google_sign_in` sebagai `serverClientId`. Jika tidak ada, tambahkan **Web app** di proyek lalu unduh ulang.

## 3. Buat Firestore dan pasang aturan

1. **Build → Firestore Database → Create database** (mode produksi, pilih lokasi terdekat, mis. `asia-southeast2` Jakarta).
2. Pasang aturan dari `firebase/firestore.rules`:

   ```bash
   cd firebase
   firebase login
   firebase use --add          # pilih proyek
   firebase deploy --only firestore:rules
   ```

   Atau salin isi `firestore.rules` ke **Firestore → Rules** di console lalu **Publish**.

## 4. Coba

```bash
make run device=<id>
```

Pembukaan pertama menampilkan layar Masuk. Pilih akun → (akun baru) isi nama panggilan → Beranda.
Cek di console: **Firestore → users → {uid}** berisi `nickname`, `streak`, `best`, `lastSuccess`, `updatedAt`.

## Data yang disimpan di cloud

| Field | Isi |
| --- | --- |
| `nickname` | Nama panggilan (maks 24 karakter) |
| `streak` | Hari berturut-turut terakhir |
| `best` | Angka terbaik |
| `lastSuccess` | Tanggal terakhir berhasil, `yyyy-MM-dd` |
| `reminderOn`, `reminderHour`, `reminderMinute` | Pengaturan pengingat (opsional) |
| `updatedAt` | Waktu server |

Tidak disimpan: email (hanya di Firebase Auth), riwayat bacaan, hitungan hadist hari ini, isi hadist.
Hadist tetap di dalam APK (`assets/hadith.json`).

## Laporan kesalahan hadist

Laporan masuk ke koleksi **`reports`** (anonim: tanpa identitas akun). Aturan: boleh **dibuat** (juga oleh tamu) dengan isi yang dibatasi
jenis dan ukurannya; tidak boleh dibaca, diubah, atau dihapus dari aplikasi. Baca laporan lewat **Firestore → reports** di console.
Field: `hadithId`, `source`, `type` (`arabic`/`translation`/`source`/`other`), `note` (maks 500), `appVersion`, `createdAt`.
Setiap kali `firebase/firestore.rules` berubah, pasang ulang (`firebase deploy --only firestore:rules`); tanpa itu penulisan field baru ditolak.

## Syarat Google Play

- **Hapus akun dari dalam aplikasi**: sudah ada (Pengaturan → Akun → Hapus akun; menghapus dokumen Firestore dan akun Auth).
  Play Console juga meminta **URL web** untuk permintaan hapus akun/data di formulir Data safety.
- **Data safety**: deklarasikan Email, Nama, dan User ID (dikumpulkan, dipakai untuk fungsi aplikasi dan manajemen akun, tidak dibagikan, tidak dijual).
- **Kebijakan privasi**: URL publik wajib (teks final belum ada, lihat PRD bagian 11).

## iOS (nanti)

Belum diverifikasi. Perlu `GoogleService-Info.plist`, URL scheme `REVERSED_CLIENT_ID` di `Info.plist`, dan iOS minimum yang
dipersyaratkan paket Firebase (15). App Store kemungkinan mewajibkan **Sign in with Apple** bila ada login pihak ketiga;
periksa pedoman terbaru saat iOS mulai dikerjakan.

## Pemecahan masalah

| Gejala | Penyebab umum |
| --- | --- |
| Layar Masuk tidak muncul sama sekali | `google-services.json` belum ada atau Firebase gagal mulai (lihat log `Firebase tidak aktif`) |
| "Gagal masuk dengan Google" langsung setelah memilih akun | SHA-1/SHA-256 belum didaftarkan, atau package name tidak cocok |
| Pemilih akun menutup sendiri | `google-services.json` tanpa `oauth_client` tipe 3 (Google belum di-enable) |
| Gagal membaca/menulis dokumen | Aturan Firestore belum dipasang, atau database belum dibuat |
