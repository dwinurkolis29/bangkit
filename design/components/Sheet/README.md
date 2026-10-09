# BkSheet (showBkSheet / BkSheetFrame)

`lib/widgets/bk_sheet.dart`

Sheet bawah bergaya Bangkit: sudut tajam, garis atas `thick`, pegangan 40x4 `ink`, latar `screen`, latar belakang `scrim` 40%.
`showBkSheet(context, builder:)` mengembalikan nilai yang di-`pop`. Isi menyesuaikan area aman bawah dan bisa digulir.

Isi sheet: judul kapital (`headline`), penjelasan `body` berwarna `inkSoft`, satu `BkButton` primary, satu tombol `text`.
Dipakai: izin notifikasi, jam pengingat, lapor kesalahan, kebijakan privasi.
