# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# Proyek: Bangkit (Flutter)

Aplikasi pengingat hadist anti-mager: tahan satu tombol, baca 3 hadist, jaga hari berturut-turut.
Sumber kebenaran produk: `docs/PRD Aplikasi Pengingat Hadist Anti-Mager (Flutter).md`.
Sumber kebenaran tampilan: `design/tokens.json` dan `docs/Bangkit Screens.html`.

## Perintah

Semua lewat `Makefile` (memakai `fvm flutter` bila FVM ada; paksa `make FLUTTER=flutter …` bila tidak). `make help` menampilkan semuanya.

```bash
make setup                                  # flutter pub get
make check                                  # analyze + test; jalankan setelah tiap batch
make test-one file=test/core/progress       # satu berkas/folder tes
make test-one file=test/core/progress only="nama tes"   # satu tes (--plain-name)
make format                                 # dart format lib/ test/
make run device=<id>                        # jalankan; install/logs/shot/clear-data untuk HP lewat adb
make icons                                  # buat ulang ikon dari assets/bangkit.svg (butuh Pillow)
make firebase-rules                         # pasang firebase/firestore.rules (perlu firebase login)
```

Platform: Android lebih dulu, iOS menyusul. Rilis Android: `make jks` membuat keystore + `android/key.properties`
(sudah di-ignore) + `android/app/keystore.gradle.kts`; berkas terakhir baru aktif bila di-`apply(from = ...)` di `build.gradle.kts`.
`android/app/google-services.json` tidak masuk git; tanpanya aplikasi tetap jalan tanpa akun.

## Alur data (gambaran besar)

- `main.dart` merakit semuanya secara manual (tanpa DI container): `AppPrefs` → `HadithRepository` → `ProgressController`,
  lalu `AccountController` (membungkus `AuthGateway` + `CloudStore`; bila `Firebase.initializeApp` gagal dipakai `_NoCloudStore`)
  dan `ReminderController` (membungkus `NotificationGateway`, mengamati `ProgressController` dan `AccountController`).
  Hasilnya diteruskan ke `BangkitApp` sebagai `ChangeNotifierProvider.value`; `ReportGateway` ikut sebagai `Provider`.
- Layar hanya membaca/menulis lewat controller itu. Aturan murni (`StreakService`, `ReminderPlanner`, gabung `CloudProfile`) dipisah dari controller supaya tes unit tidak butuh platform.
- Siklus hidup di `app.dart`: tiap aplikasi dibuka atau kembali dari latar → `progress.onResume()`, `reminder.start()` (jadwal ulang), `account.sync()`.
  Rute awal dipilih dari `account.needsProfile` / `needsAuth`.
- Tes memakai pasangan fake dari `test/helpers/fakes.dart` (`FakeAuth`, `FakeCloud`, `FakeGateway`, `FakeReports`) lewat `pumpApp`, yang merakit ulang graf yang sama dengan `main.dart`.

## Baca sebelum mengubah

- `docs/architecture/2026-10-09-flutter-architecture-design.md` — struktur folder, aturan dependensi, aliran data.
- `design/tokens.json` — satu-satunya sumber warna, huruf, jarak, garis, bayangan.
- `design/GUIDELINES.md` — gaya bahasa, fondasi visual, resep layar.
- `design/components/<Nama>/README.md` — spesifikasi tiap komponen. Baca yang relevan SEBELUM membuat atau mengubah widget.

## Struktur kode

```
lib/
  main.dart            // bootstrap: buka penyimpanan, buat controller, runApp
  app.dart             // BangkitApp: Provider, tema, navigasi, siklus hidup
  core/                // lintas fitur, bukan UI design system
    config/            // AppConfig (target harian, jam bawaan, email lapor)
    account/           // AuthGateway (+Firebase), AccountController: masuk opsional, keluar, hapus akun, sinkron
    sync/              // CloudProfile, CloudStore (+Firestore): salinan hari berturut-turut, nama, pengingat di cloud
    report/            // ReportGateway (+Firestore): laporan kesalahan hadist anonim ke koleksi reports
    hadith/            // Hadith + HadithRepository (assets/hadith.json)
    progress/          // Progress, StreakService (aturan), ProgressController
    reminder/          // ReminderPlanner (jadwal+kalimat), NotificationGateway, ReminderController
    storage/           // AppPrefs (satu-satunya pemilik kunci shared_preferences)
    router/            // Routes + AppRouter (composition root navigasi)
    utils/             // Clock, DateLabels
    widgets/           // helper non-design-system lintas fitur (privacy_sheet: dipakai layar Masuk dan Pengaturan)
  theme/               // token design system: BkColors, BkType, BkSpace, borders/shadows, AppTheme
  widgets/             // komponen design system Bk*, satu per file + widgets.dart (barrel)
  features/
    home/presentation/       // Beranda (F-01, F-03)
    reader/presentation/     // Pembaca hadist (F-02)
    settings/presentation/   // Pengaturan (F-04) + bagian Akun
    auth/presentation/       // Masuk dan Profil akun baru (F-05)
firebase/              // firestore.rules, firebase.json
test/                  // mencerminkan lib/ ; helpers/ berisi fake (FakeAuth, FakeCloud, FakeGateway) dan pumpApp
design/                // tokens.json, GUIDELINES.md, components/, fonts/, brand/ (ikon, lihat brand/README.md)
tool/icons/            // generate_icons.py: membuat semua ikon dari assets/bangkit.svg
docs/                  // PRD, desain HTML, arsitektur, firebase-setup.md
assets/hadith.json     // isi hadist (opsi A PRD: file lokal)
```

Subfolder `data/` di dalam fitur hanya dibuat bila fitur punya model atau repository sendiri.
Saat ini semua data milik lintas fitur sehingga tinggal di `core/`.

## Aturan wajib

1. **Jangan hardcode nilai tampilan.** Warna, ukuran huruf, jarak, tebal garis, bayangan selalu dari `lib/theme/`
   (`BkColors`, `BkType`, `BkSpace`, `BkBorderWidth`, `BkBorders`, `BkShadows`, `BkSize`).
   Tidak boleh ada `Color(0xFF...)` atau `EdgeInsets.all(16)` lepas di widget fitur.
   Ukuran internal satu komponen (mis. 216 tombol tahan, 22x30 kotak penanda) boleh jadi konstanta di file komponen itu.
2. **Nama token dipertahankan** camelCase: `ink-soft` → `BkColors.inkSoft`, `s14` → `BkSpace.s14`, `body-sm` → `BkType.bodySm`.
   Mengubah nilai: ubah `design/tokens.json` dulu, lalu samakan `lib/theme/`.
3. **Prefix `Bk`** untuk semua widget dan kelas tema design system.
4. **Konversi token:** `lineHeight` px → `height: lineHeight / fontSize`; `letterSpacing` em → piksel (`em × fontSize`);
   shadow CSS `0 4px 0 #d6cec2` → `BoxShadow(offset: Offset(0, 4), blurRadius: 0)`.
5. **Huruf kapital:** grup title/headline/label tampil kapital; pemanggil menulis teks normal dan widget yang memanggil `.toUpperCase()`
   (`BkLabel`, atau langsung di judul layar).
6. **Label kecil minimal 12 sp**, Arab 26 sp (Amiri), terjemahan 16 sp. Semua mengikuti ukuran huruf ponsel; layout harus tahan skala besar
   (pakai `Flexible`/`FittedBox`, jangan lebar tetap untuk teks).
7. **Satu warna aksen.** Aksen (`accent`) hanya untuk aksi utama, angka hari berturut-turut, cincin tahan, penanda aktif, tanda Selesai.
   Teks kecil jangan aksen; pakai `ink`.
8. **Bentuk:** semua kotak bersudut tajam, garis tepi `thick` 1,5px `ink`. Bulat hanya tombol tahan dan lubang binder kartu.
9. **Widget kustom, bukan Material default**, ketika tampilannya berbeda (sakelar, tombol, sheet).
10. **Aksesibilitas:** area sentuh minimal 44x44; `BkIconButton` wajib `semanticLabel`; status selalu disertai teks, tidak hanya warna;
    tombol tahan punya alternatif ketuk dua kali lewat Semantics.
11. **Mode terang saja** (PRD: mode gelap ditunda). Jangan membuat tema gelap kecuali diminta.
12. **Ikon:** ikon bawaan Flutter gaya sharp (`Icons.*_sharp`). Tanpa paket ikon tambahan.
13. **Bahasa layar:** Indonesia sehari-hari, ramah, bukan menggurui. "Hari berturut-turut", bukan "streak".
14. **Akun itu pilihan; offline-first.** Aplikasi harus jalan penuh tanpa akun dan tanpa internet. Layar selalu membaca dari ponsel
    (`ProgressController`); cloud hanya salinan. Jangan membuat layar bergantung pada jaringan, dan jangan `await` penulisan Firestore dari UI
    (offline akan menggantung). Firebase hanya **Auth + Firestore**: tanpa Analytics, Crashlytics, atau Remote Config tanpa keputusan PRD.
    Bila `google-services.json` belum ada, `AuthGateway.isAvailable` false dan semua jalur akun tersembunyi.
    Data yang boleh ke cloud: nama panggilan, hari berturut-turut, angka terbaik, tanggal terakhir berhasil, jam dan sakelar pengingat;
    plus laporan kesalahan anonim di `reports`. Jangan tambah field tanpa memperbarui PRD, `firestore.rules`, dan kebijakan privasi.
15. **State management: `provider`** dengan `ChangeNotifier` (keputusan PRD). Bukan Riverpod atau Bloc.
16. **Package:** `provider`, `shared_preferences`, `flutter_local_notifications`, `timezone`, `flutter_timezone`
    (zona waktu pengingat), dan untuk akun opsional `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`, dan `url_launcher` (hanya buka tautan kebijakan privasi).
    Menambah paket lain butuh keputusan.

## Aturan dependensi

```
features/*  ──▶ core/, theme/, widgets/
core/       ──▶ theme/, widgets/        (hanya core/widgets; core/router mengenal layar fitur)
widgets/    ──▶ theme/
```

1. Fitur **tidak** meng-import fitur lain. Kebutuhan bersama dipindah ke `core/`.
2. Navigasi antar fitur memakai nama route di `core/router/routes.dart`, bukan import layar.
3. `core/router/app_router.dart` adalah composition root navigasi: satu-satunya bagian `core/` yang boleh meng-import layar fitur.
4. Logika aturan (streak, gabung data cloud, jadwal pengingat) tinggal di fungsi murni (`StreakService`, `ReminderPlanner`) agar mudah diuji;
   controller hanya menyimpan, memberi tahu UI, dan memanggil platform lewat antarmuka (`NotificationGateway`).
5. Widget yang dipakai >1 fitur dan bagian design system → `lib/widgets/` (prefix `Bk`) + README di `design/components`.
   Widget satu fitur → `features/<fitur>/presentation/widgets/`.

## Cara kerja

- Kerjakan per batch kecil. Setelah tiap batch jalankan `make check` (analyze + test) dan perbaiki semua temuan.
- Setiap logika aturan baru wajib ada tes unit; setiap layar/alur baru wajib ada tes widget di `test/features/<fitur>/`.
- Gunakan `test/helpers/pump_app.dart` (`pumpApp`, `holdToOpen`) dan `fakes.dart`; jangan memanggil platform asli di tes.
  Catatan tes animasi: `tester.pump()` sekali dulu sebelum `pump(Duration)`, karena ticker baru mulai pada frame pertama.
- Jika README komponen dan kebiasaan Flutter bertentangan, ikuti README. Jika ada yang ambigu, tanyakan, jangan menebak nilai.
- Ikon aplikasi dibuat oleh `tool/icons/generate_icons.py` (jangan edit PNG ikon dengan tangan); notifikasi Android memakai `ic_stat_bangkit`, bukan ikon peluncur.
- Hadist: jangan menambah atau mengubah isi `assets/hadith.json` tanpa tinjauan ahli hadist (PRD bagian 8 dan 10).
- Jangan mengubah isi `docs/Bangkit Screens3.html` (desain acuan; `Screens.html` dan `Screens2.html` adalah versi lama).
- Setiap kali `firebase/firestore.rules` berubah, pasang ulang ke proyek (perlu izin pemilik proyek); kode yang menulis field baru gagal bila aturan lama masih terpasang.
- Toast memakai `showBkToast`/`showBkToastOn` (ScaffoldMessenger); tes yang memunculkan toast harus `pump(3 detik)` di akhir agar tidak ada timer menggantung.
- Sentuhan Firebase hanya lewat `AuthGateway` dan `CloudStore`; tes memakai `FakeAuth` dan `FakeCloud`, bukan Firebase asli.
- Tes layar yang tinggi (layar Masuk/Profil/Pengaturan dengan akun) memakai `pumpApp(..., logicalHeight: 1400)` karena font tes lebih lebar.
- `initialRoute` harus lewat `onGenerateInitialRoutes` (satu layar awal); jangan kembali ke `initialRoute` saja, Flutter akan menumpuk Beranda di bawahnya.
