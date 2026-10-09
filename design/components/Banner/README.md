# BkBanner dan BkHintCard

`lib/widgets/bk_banner.dart`

**BkBanner** — catatan singkat berlatar `paper` dengan garis tebal 3px di kiri.
Props: `bold` (bagian tebal di depan), `text` (lanjutan, boleh kosong), `accent` (garis `accent`, selain itu `ink`).
- Hari ini selesai → `accent`.
- Kemarin terlewat dan Tinggal N hadist lagi → `ink`.
- Hanya satu banner keadaan tampil sekaligus di Beranda.

**BkHintCard** — kartu petunjuk bergaris putus-putus `thick` di atas kertas bergaris, ikon + satu kalimat tebal.
Hanya pembukaan pertama; hilang setelah tombol tahan dipakai sekali.
