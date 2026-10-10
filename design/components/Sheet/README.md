# BkSheet (showBkSheet / BkSheetFrame)

`lib/widgets/bk_sheet.dart`

Sheet bawah bergaya Bangkit: sudut tajam, garis atas `thick`, pegangan 40x4 `ink`, latar `screen`, latar belakang `scrim` 40%.
`showBkSheet(context, builder:)` mengembalikan nilai yang di-`pop`. Isi menyesuaikan area aman bawah dan bisa digulir.

Isi sheet: judul kapital (`headline`), penjelasan `body` berwarna `inkSoft`, satu `BkButton` primary, satu tombol `text`.
`showBkSheet` punya `borderColor` (merah untuk Hapus akun), `enableDrag`, dan `framed` (false bila isi sudah memakai `BkTitledSheet`).

**BkTitledSheet** — sheet berjudul panjang: kepala tetap (eyebrow kecil, judul kapital 18, tombol Tutup tanpa garis, garis bawah tebal) dan isi yang bisa digulir. Dipakai: Kebijakan privasi, Laporkan kesalahan.

Dipakai: izin notifikasi, jam pengingat, nama panggilan, keluar, hapus akun, lapor kesalahan, kebijakan privasi.
