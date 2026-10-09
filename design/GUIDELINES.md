# Bangkit — Panduan Desain

Bangkit bergaya **buku catatan**: latar krem, teks hitam hangat, satu warna aksen coklat muda. Sederhana, tegas, dan tenang.
Layar terasa seperti halaman jurnal harian: bisa dibaca sekilas di pagi hari saat masih mengantuk.

Sumber nilai: `design/tokens.json`. Layar acuan: `docs/Bangkit Screens.html`. Komponen: `design/components/`.

## Gaya bahasa

- Pakai "kamu"; aplikasi memakai "kami" hanya di permintaan izin dan kebijakan privasi.
- Kata sehari-hari. **"Hari berturut-turut"**, bukan "streak". "Pengingat", bukan "notifikasi" (kecuali menyebut pengaturan ponsel).
- Judul pendek, huruf kapital: TAHAN, PENGATURAN, BOLEH KAMI INGATKAN TIAP PAGI?
- Kalimat penjelas satu atau dua kalimat, huruf biasa.
- Tombol 1-3 kata, kata kerja di depan: Izinkan, Nanti saja, Simpan, Tutup, Kembali ke Beranda.
- Ramah, bukan menyalahkan. Hari terlewat: "Kemarin terlewat. Tidak apa-apa."
- Angka adalah pahlawan: hari berturut-turut paling besar di layar. Selalu sertai satuan ("hari").
- Tanpa emoji. Tanda seru hanya di sapaan atau perayaan.

## Fondasi visual

**Warna.** `screen` krem adalah kanvas. `ink` hitam adalah struktur: teks, garis tepi, kartu hari berturut-turut, tombol tahan.
`accent` coklat muda menandai satu hal yang perlu dilakukan: tombol utama, angka hari berturut-turut, cincin tahan, penanda aktif.
`paper` untuk kartu hadist dan catatan. Status (Belum/Selesai) selalu disertai teks. `error` merah hanya untuk peringatan dan aksi merusak (Keluar, Hapus akun). Putih murni (`surface`) hanya untuk tombol Google, sesuai pedoman merek Google.

**Kontras.** Teks kecil jangan `accent` di atas krem. `accent-deep` hanya untuk teks besar. Teks di atas `accent` selalu `ink`.
Teks redup (`muted`) hanya di atas `ink`.

**Huruf.** Dua keluarga, keduanya dipaket di `design/fonts`:
**Courier Prime** untuk seluruh antarmuka (nuansa mesin tik) dan **Amiri** untuk teks Arab. Label kecil minimal 12 sp.
Arab 26 sp dengan tinggi baris 50 supaya harakat tidak bertabrakan.

**Jarak.** Skala 2 dp. Margin samping 18, antar-blok 14. Dirancang pada lebar 360 dp.

**Bentuk.** Sudut tajam, garis tepi 1,5px `ink`. Satu-satunya bentuk bulat besar adalah tombol tahan, supaya jelas mana yang
harus ditekan. Lubang binder pada kartu hadist adalah satu-satunya hiasan bulat lain.

**Elevasi.** Tanpa blur. Tombol utama punya bayangan keras `0 4px 0` yang tenggelam 2px saat ditekan. Selebihnya datar.

**Kertas.** Kartu hadist dan catatan memakai garis buku tiap 28 dp (`ruled`). Kartu hadist punya margin titik-titik dan tiga lubang binder.
Layar penyemangat berupa kertas sobek miring -2 derajat.

**Putus-putus.** Garis putus-putus berarti "belum terisi": kotak hadist, stempel Belum, segmen belum dibaca, kartu petunjuk.

**Status.** Terisi = sudah. Putus-putus = belum. Ink = selesai di cincin tahan. Aksen = sedang berjalan/aktif.

## Ikon

Ikon bawaan Flutter gaya sharp (`Icons.*_sharp`), ukuran 20-28, warna `ink`. Api (`local_fire_department`) hanya untuk hari berturut-turut:
aksen bila aktif, `dashed` bila 0.

## Resep layar

- **Beranda:** Kepala (tanggal + BANGKIT + ikon pengaturan) → StreakCard → TodayProgress → catatan keadaan → HoldButton di tengah sisa ruang.
  Hanya satu catatan keadaan tampil sekaligus (petunjuk, selesai, terputus, atau sebagian).
- **Pembaca:** Tutup + posisi → tiga segmen → kartu hadist (geser) → panah mundur, "← Geser →", panah maju (aksen).
- **Pengaturan:** Kembali + judul → bagian "Pengingat harian" (sakelar, jam) → peringatan izin bila ditolak → bagian "Tentang".
- **Sheet bawah:** garis atas tebal, pegangan 40x4, judul kapital, penjelasan, satu tombol utama + satu tombol teks.
- **Masuk:** eyebrow (Masuk / Daftar · akun baru) + versi → judul 34 sp kapital → penjelasan → kartu contoh hadist → [kotak peringatan] →
  tombol Google (putih, 52) → "Belum punya akun? Daftar" → tombol teks "Lewati, pakai tanpa akun" → catatan persetujuan. Layar boleh digulir.
- **Profil (akun baru):** eyebrow → judul "Assalamu'alaikum" 30 sp → kartu akun (avatar 56) → kolom Nama panggilan → catatan → tombol utama "Mulai hari pertama".
- **Pengaturan > Akun:** kartu nama/email (avatar 40), Keluar dan Hapus akun berwarna `error`. Belum masuk: satu baris "Masuk dengan Google".
- **Layar penyemangat:** kertas sobek, "+1", angka hari, kalimat penyemangat, satu tombol Kembali ke Beranda.

## Keputusan PRD yang mengubah desain HTML

- Hadist ke-3 memakai hadist Bukhari/Muslim (bukan Al-Hakim).
- Tombol "Lanjut membaca" di layar penyemangat dihapus.
- Label kecil dinaikkan dari 10-11px ke 12 sp.
- Mode gelap ditunda.
- Layar Masuk dan Profil ditambahkan (`Bangkit Screens2.html`); tombol "Lewati, pakai tanpa akun" dan "Hapus akun" ditambahkan setelah desain (keputusan login opsional dan syarat Google Play).
- Sheet pemilih akun pada desain digantikan pemilih akun Google bawaan Android.
- Footer Pengaturan: "Hadist tersimpan offline / Hari berturut-turut disinkronkan ke akun" (atau "...tersimpan di ponsel ini" bila tanpa akun).
