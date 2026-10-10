# BkButton

`lib/widgets/bk_button.dart`

Tombol bersudut tajam dengan area sentuh besar. Satu widget, empat varian.

| Varian | Tampilan | Dipakai untuk | Tinggi |
| --- | --- | --- | --- |
| `primary` | `accent` + bayangan keras `hard`; ditekan: turun 2px, bayangan 2px | Aksi utama (Izinkan, Simpan · 07:00, Salin alamat email) | 52 |
| `ink` | Hitam penuh, teks `screen` | Aksi utama di layar penyemangat (Kembali ke Beranda) | 52 |
| `outline` | `screen` + garis `thick`; ditekan: `pressed` | Aksi sekunder (Tutup, Batal, Buka pengaturan ponsel) | 44; 52 di sheet |
| `text` | Tanpa latar dan garis | Aksi paling ringan (Nanti saja, Lewati, Batal) | 44 |
| `danger` | `error` merah penuh, teks `screen` | Aksi merusak yang dikonfirmasi (Hapus akun) | 52 |
| `google` | Putih (`surface`) + garis `ink`, logo Google di kiri via `leading` | Hanya Masuk/Daftar dengan Google; ikuti pedoman merek Google | 52 |

Props: `label`, `onPressed` (null = nonaktif), `variant`, `icon`, `leading` (widget kustom di kiri label, menggantikan `icon`), `trailingIcon` (ikon di kanan, mis. open_in_new), `height`, `expand` (bawaan: selebar induk).

Aturan:
- Satu `primary` atau `ink` per layar/sheet.
- Label 1-3 kata, kata kerja di depan. Teks `BkType.button` (15; 14 untuk tinggi 44).
- Ikon di kiri label, ukuran 20.
- Jangan tambahkan sudut membulat.
