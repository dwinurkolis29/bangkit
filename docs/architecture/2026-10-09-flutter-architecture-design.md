# Bangkit (Flutter) — Spec Arsitektur & Struktur Folder

Oct 9, 2026 · Status: **diterapkan** · Produk: [`PRD`](../PRD%20Aplikasi%20Pengingat%20Hadist%20Anti-Mager%20(Flutter).md)

Dokumen ini mengunci keputusan arsitektur agar proyek mudah dirawat. Strukturnya mengikuti konsep proyek
`fama-brutalism` (feature-first, `core/` + `features/`, design system terpisah, `design/` + `CLAUDE.md` sebagai aturan,
`test/` mencerminkan `lib/`), disederhanakan untuk aplikasi kecil dengan 3 layar.

## 1. Tujuan dan batasan

| Topik | Keputusan | Sumber |
| --- | --- | --- |
| State management | `provider` + `ChangeNotifier`, tanpa code-gen | PRD bagian 7 |
| Struktur | Feature-first; `data/` fitur hanya bila ada isinya | konsep fama-brutalism |
| Data | Ponsel: `shared_preferences` + `assets/hadith.json`. Salinan opsional di cloud bila masuk (Firebase Auth + Firestore) | PRD bagian 6-8, F-05 |
| Akun | Google lewat Firebase; **boleh dilewati**; offline-first | Keputusan 2026-10-09 |
| Navigasi | `Navigator` bawaan dengan nama route | PRD bagian 7 |
| Notifikasi | `flutter_local_notifications` + `timezone` (+ `flutter_timezone`) | PRD F-04 |
| Tema | Terang saja | PRD bagian 5 |
| Platform | Android lebih dulu, iOS menyusul; potret | PRD bagian 6 |

**Bukan tujuan (YAGNI):** Clean Architecture penuh, code generation, Riverpod/Bloc, server sendiri, database SQL, Supabase, Firebase Analytics/Crashlytics, login wajib, mode gelap,
lokalisasi `gen-l10n` (satu bahasa: Indonesia; teks tinggal di widget, pindahkan ke arb bila bahasa kedua diputuskan).

## 2. Struktur folder

```
lib/
  main.dart                    // bootstrap
  app.dart                     // BangkitApp
  core/
    config/app_config.dart
    hadith/                    // hadith.dart, hadith_repository.dart
    progress/                  // progress.dart, streak_service.dart, progress_controller.dart
    reminder/                  // reminder_planner.dart, notification_gateway.dart, reminder_controller.dart
    account/                   // auth_gateway.dart, firebase_auth_gateway.dart, account_controller.dart
    sync/                      // cloud_profile.dart, cloud_store.dart, firestore_cloud_store.dart
    storage/app_prefs.dart
    router/                    // routes.dart, app_router.dart
    utils/                     // clock.dart, date_labels.dart
    widgets/                   // (kosong sampai ada helper lintas fitur non-design-system)
  theme/                       // bk_colors, bk_typography, bk_spacing, bk_borders, app_theme, theme.dart
  widgets/                     // Bk* + widgets.dart
  features/
    home/presentation/         // home_screen.dart, widgets/{hold_button,streak_card,today_progress,permission_sheet}
    reader/presentation/       // reader_screen.dart, widgets/{hadith_card,celebrate_overlay}
    settings/presentation/     // settings_screen.dart, widgets/{settings_row,account_section,logout_sheet,delete_account_sheet,nickname_sheet,report_sheet,denied_notice,time_sheet}
    auth/presentation/         // auth_screen.dart, profile_screen.dart
test/                          // core/, features/, helpers/
design/                        // tokens.json, GUIDELINES.md, components/, fonts/
assets/hadith.json
firebase/                      // firestore.rules, firebase.json
```

### 2.1 Isi satu fitur

```
features/<fitur>/
  data/                        // hanya bila fitur punya model/repository sendiri
  presentation/
    <layar>_screen.dart        // satu file per layar
    widgets/                   // widget khusus fitur, bukan design system
```

### 2.2 Aturan dependensi

Lihat `CLAUDE.md` bagian "Aturan dependensi". Ringkas: fitur tidak saling import; kebutuhan bersama naik ke `core/`;
navigasi lewat nama route; `core/router` adalah composition root.

Pengecualian yang disengaja: tidak ada. (Beranda dan Pengaturan sama-sama membaca `ProgressController`/`ReminderController`
dari `core/`, bukan dari fitur lain.)

## 3. Aliran data

```
Screen (context.watch<Controller>())
  └─ Controller (ChangeNotifier)           // core/progress, core/reminder
       ├─ AppPrefs                         // simpan/baca ponsel
       ├─ StreakService / ReminderPlanner  // aturan, fungsi murni
       └─ NotificationGateway (abstrak)    // LocalNotificationGateway di aplikasi, FakeGateway di tes
```

- **Layar** hanya merender dan meneruskan aksi (`context.read<Controller>().x()`).
- **ProgressController** memegang kemajuan hari ini + hari berturut-turut (F-02, F-03). Aturan ada di `StreakService`.
- **ReminderController** memegang sakelar, jam, dan izin (F-04). Ia mendengarkan `ProgressController`; saat hari selesai
  atau ganti hari, jadwal dihitung ulang (pengingat hari yang sudah selesai dibatalkan).
- **Jadwal pengingat:** 7 hari ke depan dijadwalkan sekaligus (`zonedSchedule` sekali per hari, bukan berulang) supaya isi
  kalimat bisa mengikuti keadaan (ajakan pagi / jumlah hari / mulai lagi) dan hari selesai dilewati. Dijadwalkan ulang
  setiap aplikasi dibuka atau kembali aktif.
- **Akun (F-05):** `AccountController` memegang pengguna, nama panggilan, dan status Lewati. Ia mendengarkan `ProgressController`;
  bila ada akun dan data berubah, salinan ditulis ke Firestore **tanpa ditunggu** (cache offline Firestore mengantre). Saat masuk dan
  saat aplikasi dibuka kembali, salinan cloud dibaca dan digabung lewat `StreakService.merge` (fungsi murni). Layar tidak pernah menunggu jaringan.
- **Layar awal:** `BangkitApp._initialRoute`: perlu profil → Profil; perlu masuk (Firebase siap, belum masuk, belum Lewati) → Masuk; selain itu Beranda.
  Memakai `onGenerateInitialRoutes` agar hanya satu layar awal.
- **Status sinkron:** `AccountController` menghitung penulisan yang belum dikonfirmasi server (`unsyncedChanges`); dipakai Pengaturan (baris status) dan sheet Keluar.
- **Pengingat di akun:** `ReminderController` memberi tahu akun saat jam/sakelar berubah; akun menulisnya ke cloud dan, saat masuk ke akun lama, menimpa pengaturan ponsel.
- **Tanpa Firebase:** `main` membungkus `Firebase.initializeApp()` dengan try/catch. Gagal atau `google-services.json` tidak ada → `AuthGateway.isAvailable` false →
  tidak ada layar Masuk dan tidak ada bagian Akun; aplikasi jalan seperti sebelum akun ada.
- **Waktu:** semua lewat `Clock` yang bisa diganti di tes. Hari mengikuti tanggal di ponsel (PRD bagian 8).

## 4. Penanganan keadaan khusus

| Keadaan | Penanganan |
| --- | --- |
| Hari terlewat | `effectiveStreak` = 0; `broken` = true; Beranda tampil angka lama dicoret dan pesan ramah |
| Tanggal ponsel diundur | `StreakService.complete` tidak mengubah angka |
| Izin notifikasi ditolak | `ReminderController.isDenied` → peringatan di Pengaturan + tombol ke pengaturan ponsel; aplikasi tetap penuh |
| Ditutup di tengah baca | `count` tersimpan; Pembaca dibuka lagi mulai dari hadist terakhir |
| Ditutup paksa | Penyimpanan ditulis setiap perubahan; tes memverifikasi |
| Offline saat menyimpan ke akun | Penulisan tertahan > 3 dtk dianggap belum terkirim: Pengaturan menampilkan "Offline · N perubahan belum terkirim"; konfirmasi Keluar memperingatkan dan menawarkan "Tetap keluar" |
| Gagal masuk | `AuthFailed.network` membedakan "Tidak ada koneksi internet" dari "Terjadi kesalahan di pihak kami" (izin, konfigurasi) |
| Laporan kesalahan | `ReportGateway.submit` tidak ditunggu (antre offline); toast langsung; tanpa Firebase muncul "Laporan belum bisa dikirim" |
| Masuk lalu ditutup sebelum isi nama | `needsProfile`: dibuka lagi langsung ke layar Profil |
| Data cloud tak terbaca saat masuk | Keluar lagi dan tampilkan "Gagal masuk"; tidak menimpa apa pun |
| Keluar | Data ponsel dikosongkan; salinan tetap di cloud. Bila offline, perubahan terakhir yang belum terkirim bisa hilang (menunggu maks 3 detik) |
| Hapus akun | Konfirmasi ulang Google → hapus dokumen → hapus akun Auth → kosongkan ponsel. Gagal di tengah: pesan di sheet, tidak ada data ponsel yang hilang |

## 5. Pengujian

Mencerminkan `lib/`:

- Unit: `StreakService` (berurutan, terlewat, tanggal mundur, jam musim panas), `ReminderPlanner`, `HadithRepository` (+ validasi `hadith.json`).
- Controller: `ProgressController`, `ReminderController` (`FakeGateway`), `AccountController` (`FakeAuth`, `FakeCloud`), `StreakService.merge`.
- Widget: alur Beranda → Pembaca → layar penyemangat, Masuk/Profil (Lewati, memuat, gagal, batal, akun baru/lama), Pengaturan (jam, sakelar, izin ditolak, sheet, Akun, Keluar, Hapus akun).
- Perintah: `make check`.
