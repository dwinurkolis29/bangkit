# PRD: Aplikasi Pengingat Hadist Anti-Mager (Flutter)

Oct 9, 2026 · @made

## 1. Ringkasan dan latar belakang

Bangkit adalah aplikasi Flutter yang sengaja dibuat sederhana: tahan satu tombol, baca hadist, geser ke hadist berikutnya, dan jaga hari berturut-turut (streak) agar tidak mager.

**Masalah.** Banyak anak muda menunda pekerjaan, ibadah, dan belajar karena malas. Pengingat biasa mudah diabaikan dan isinya tidak menyentuh.

**Solusi.** Pengingat berisi hadist tentang kerja keras, memanfaatkan waktu, dan sabar. Pengguna menahan tombol sebentar sebelum hadist terbuka, sehingga ada jeda sadar dan awal kebiasaan. Tiap hari membaca, angka hari berturut-turut bertambah.

**Prinsip: simpel dan mudah dipakai orang awam**

- Satu tombol utama di layar utama; tidak perlu panduan panjang.
- Hanya 3 layar inti dan 4 fitur utama; akun opsional menambah 2 layar yang boleh dilewati.
- Akun itu pilihan: bisa dipakai penuh tanpa akun dan tanpa internet. Masuk dengan Google hanya untuk menyimpan hari berturut-turut agar aman saat ganti ponsel.
- Di layar memakai kata sehari-hari, misalnya "Hari berturut-turut" untuk streak.
- Fitur tambahan baru dibuat setelah ada pengguna nyata yang memintanya.

| Informasi | Isi |
| --- | --- |
| Platform | Android lebih dulu, iOS menyusul (Flutter) |
| Bahasa | Indonesia |
| Konten | Hadist: teks Arab, terjemahan, dan sumber |
| Versi dokumen | 0.8 (desain akun lengkap: Screens3) |

Angka target di dokumen ini adalah usulan dan bisa diubah.

## 2. Tujuan dan indikator keberhasilan

Tujuan MVP: orang awam bisa membuka hadist pertama sendiri dalam kurang dari 1 menit, lalu kembali membaca setiap hari.

**Tujuan**

1. Membantu pengguna memulai kebiasaan kecil melawan rasa malas.
2. Membuat kebiasaan itu terlihat lewat angka hari berturut-turut.
3. Menyajikan hadist yang jelas, ringkas, dan bersumber.

**Ukuran keberhasilan (usulan, 3 bulan setelah rilis)**

| Ukuran | Target | Cara melihat |
| --- | --- | --- |
| Mudah dipakai | 5 dari 5 orang awam berhasil membuka hadist tanpa bantuan | Uji langsung sebelum rilis |
| Pengguna kembali dalam 7 hari | 20% | Statistik di Play Console dan App Store Connect |
| Rating toko aplikasi | 4,3 atau lebih | Play Store dan App Store |

**Di luar cakupan MVP**

- Tafsir, Al-Qur'an, atau kitab hadist lengkap.
- Fitur sosial, iklan, dan pembayaran. Akun wajib juga di luar cakupan: akun hanya opsional.
- Fitur lain seperti favorit, berbagi, dan widget (lihat bagian 4).

## 3. Target pengguna

Pengguna utamanya remaja dan dewasa muda Muslim usia 15-30 tahun yang sering menunda dan ingin lebih disiplin tanpa merasa digurui. Tidak perlu paham teknologi.

**Contoh pengguna: Rizky, 20 tahun, mahasiswa.** Sering bangun siang dan menunda tugas. Ia butuh dorongan singkat 1-2 menit di pagi hari, dengan cara yang tidak ribet dan tidak membosankan.

**Alur harian**

1. Rizky menerima pengingat atau membuka aplikasi.
2. Ia menahan tombol besar di layar utama sampai lingkaran penuh.
3. Hadist terbuka; ia membaca dan menggeser ke hadist berikutnya.
4. Setelah 3 hadist, angka hari berturut-turut bertambah dan muncul kalimat penyemangat.
5. Ia menutup aplikasi. Selesai.

Jika tahanan dilepas lebih awal, tidak terjadi apa-apa dan ia bisa mencoba lagi. Jika satu hari terlewat, hitungan mulai dari awal dengan pesan yang ramah, bukan menyalahkan.

## 4. Kebutuhan fungsional

MVP hanya berisi 4 fitur yang membentuk inti pengalaman: tahan, baca, geser, dan hari berturut-turut. Sisanya ditunda.

| ID | Fitur | Ringkasan | Prioritas |
| --- | --- | --- | --- |
| F-05 | Akun Google (opsional) | Masuk atau lewati; hari berturut-turut disalin ke akun | MVP |
| F-01 | Tahan untuk membuka | Hadist terbuka setelah tombol ditahan 2 detik | MVP |
| F-02 | Geser hadist | Baca hadist satu per satu dengan menggeser | MVP |
| F-03 | Hari berturut-turut (streak) | Hitungan hari berturut-turut membaca | MVP |
| F-04 | Pengingat harian | Satu notifikasi per hari pada jam pilihan | MVP |
| - | Favorit, bagikan hadist, tema hadist, widget layar utama, statistik | Dibuat hanya jika pengguna memintanya | Nanti |

### F-01 Tahan untuk membuka

*Sebagai pengguna, saya ingin satu tombol yang jelas, agar saya langsung tahu apa yang harus dilakukan.*

- Layar utama menampilkan satu tombol bulat besar bertulisan "Tahan untuk membaca".
- Saat ditahan, lingkaran di sekeliling tombol terisi dan ponsel bergetar halus. Penuh dalam 2 detik.
- Jika dilepas sebelum penuh, lingkaran kembali kosong dan tidak terjadi apa-apa.
- Setelah penuh, hadist pertama langsung terbuka. Jari boleh dilepas; hadist tetap terbuka dan bebas digeser.
- Pada pembukaan pertama ada satu kartu petunjuk ("Tahan tombol, lalu geser untuk membaca") yang hilang setelah tombol dipakai sekali.

### F-02 Geser hadist

*Sebagai pengguna, saya ingin membaca hadist satu per satu dengan menggeser, agar terasa ringan.*

- Setiap kartu menampilkan teks Arab, terjemahan Indonesia, sumber (kitab dan nomor), dan derajat hadist (misalnya Shahih).
- Geser kiri atau kanan, atau pakai tombol panah, untuk pindah hadist; penanda posisi (misalnya 2 / 3) selalu terlihat.
- Tombol "Tutup" selalu terlihat dan kembali ke layar utama tanpa menghapus kemajuan hari itu. Saat dibuka lagi, bacaan dilanjutkan dari hadist terakhir.
- Teks yang panjang bisa digulir di dalam kartu.
- Setiap hari ditampilkan 3 hadist pilihan acak.

### F-03 Hari berturut-turut (streak)

*Sebagai pengguna, saya ingin melihat berapa hari saya konsisten, agar semangat menjaganya.*

- Hari dianggap berhasil jika 3 hadist sudah ditampilkan.
- Layar utama menampilkan angka hari berturut-turut yang besar, angka terbaik, status hari ini (belum, sebagian, atau selesai), dan tiga kotak penanda hadist yang sudah dibaca.
- Angka bertambah 1 saat hari berhasil, disertai kalimat penyemangat singkat. Layar penyemangat punya satu tombol: Kembali ke Beranda.
- Jika ada hari yang terlewat, hitungan kembali ke 0 dan menjadi 1 setelah hari itu selesai; angka sebelumnya tampil dicoret dengan pesan ramah (Kemarin terlewat. Tidak apa-apa.).
- Data tersimpan di ponsel dan tidak hilang saat aplikasi ditutup.

### F-04 Pengingat harian

*Sebagai pengguna, saya ingin diingatkan setiap hari, agar tidak lupa membaca.*

- Satu pengingat per hari, bawaan pukul 07.00; pengingat bisa dimatikan lewat sakelar Ingatkan saya, dan jam bisa diganti di Pengaturan (pilihan cepat 05.00, 07.00, 21.00).
- Isi notifikasi berupa ajakan singkat yang ramah, bukan teguran. Tiga kalimat diputar bergantian: ajakan pagi, jumlah hari berturut-turut, dan ajakan mulai lagi saat hari terlewat.
- Izin notifikasi diminta sekali pada pembukaan pertama dengan penjelasan satu kalimat dan dua tombol: Izinkan dan Nanti saja.
- Jika hari itu sudah selesai, pengingat hari itu tidak perlu muncul.
- Jika izin ditolak, aplikasi tetap bisa dipakai penuh; Pengaturan menampilkan peringatan dan tombol menuju pengaturan ponsel.

### F-05 Akun Google (opsional)

*Sebagai pengguna, saya ingin hari berturut-turut saya aman saat ganti ponsel, tanpa dipaksa membuat akun.*

- Pembukaan pertama menampilkan layar Masuk. Ada tombol **Masuk dengan Google** dan tautan **Lewati** di kanan atas. Memilih Lewati tidak ditanya lagi; Pengaturan tetap menawarkan Masuk.
- Satu tombol Google untuk Masuk dan Daftar. Akun baru menambah satu langkah: konfirmasi **nama panggilan** (terisi usulan dari nama Google). Nama dipakai di notifikasi.
- Akun lama: data cloud digabung ke ponsel. Yang berhasil paling baru menang; angka terbaik diambil yang terbesar. Jika perangkat lain sudah menyelesaikan hari ini, hari ini ikut selesai.
- Setelah masuk, perubahan hari berturut-turut disalin ke cloud dan dicocokkan lagi saat aplikasi dibuka. Tampilan selalu membaca dari ponsel, jadi tetap jalan offline; salinan terkirim saat internet kembali.
- Gagal masuk punya dua pesan: **Tidak ada koneksi internet.** (offline) dan **Gagal masuk dengan Google. Terjadi kesalahan di pihak kami.** (selain itu). Membatalkan pemilih akun tidak menampilkan pesan.
- Layar Masuk bisa dibuka dari Pengaturan (panah kembali, tanpa Lewati, teks "Simpan kemajuanmu.").
- Masuk ke akun lama yang punya kemajuan: Beranda menampilkan banner "N hari berturut-turut dipulihkan. Digabung dengan bacaan di ponsel ini." (bisa ditutup).
- Beranda menyapa sesuai jam ponsel: "Pagi/Siang/Sore/Malam, {nama}" bila masuk; "Selamat pagi/…" bila tamu.
- Jam pengingat dan sakelar Ingatkan saya ikut tersimpan di akun dan dipulihkan saat masuk di ponsel lain.
- Pengaturan > Akun: nama, email, status sinkron ("Tersinkron" atau "Offline · N perubahan belum terkirim"), **Nama panggilan** (bisa diubah, maks 20 huruf), **Keluar**, dan **Hapus akun**.
- **Keluar** meminta konfirmasi: data di ponsel dikosongkan, salinan tetap di akun. Bila ada perubahan belum terkirim (offline) tampil peringatan dan tombol "Tetap keluar".
- **Hapus akun** (syarat Google Play) meminta konfirmasi dengan daftar yang dihapus, lalu konfirmasi ulang lewat Google; menghapus data cloud dan akun. Ada keadaan "Menghapus…" (tidak bisa ditutup) dan "Gagal menghapus akun".
- Belum masuk: Pengaturan menampilkan baris "Masuk dengan Google" dan footer "Belum masuk · Semua data tersimpan di ponsel ini".
- Toast singkat: "Nama panggilan disimpan.", "Laporan terkirim. Terima kasih.", "Akun dan semua datanya sudah dihapus."
- Yang disimpan di cloud hanya: nama panggilan, hari berturut-turut, angka terbaik, tanggal terakhir berhasil, serta jam dan sakelar pengingat. Email dan nama Google hanya ada di Firebase Authentication. Tidak ada riwayat bacaan, iklan, atau analitik.

### F-06 Laporkan kesalahan hadist

*Sebagai pengguna, saya ingin melaporkan hadist yang keliru, agar isinya terjaga.*

- Pengaturan > Laporkan kesalahan hadist membuka sheet: pilih salah satu dari 3 hadist hari ini, jenis kesalahan (Teks Arab, Terjemahan, Sumber atau derajat, Lainnya), keterangan opsional (maks 500 huruf), lalu **Kirim laporan**.
- Laporan dikirim ke koleksi Firestore `reports` dan bersifat anonim (tanpa identitas akun). Tamu juga bisa mengirim. Saat offline laporan diantre dan terkirim nanti. Aplikasi tidak bisa membaca kembali laporan; peninjau membacanya lewat Firebase Console.
- Setelah terkirim tampil toast "Laporan terkirim. Terima kasih."

## 5. Alur dan desain antarmuka

&#91;embedded content: alur tahan-baca-streak · 2 keputusan, 2 jalur ulang\]

Melepas tahanan lebih awal tidak membuat apa-apa dan pengguna tinggal mencoba lagi; hari berturut-turut bertambah setelah tahan penuh dan 3 hadist ditampilkan.

**Daftar layar (3 inti + 2 untuk akun opsional)**

| Layar | Isi | Fitur |
| --- | --- | --- |
| Masuk | Masuk/Daftar dengan Google, Lewati (atau panah kembali dari Pengaturan), kebijakan privasi | F-05 |
| Profil (akun baru) | Konfirmasi nama panggilan | F-05 |
| Beranda | Angka hari berturut-turut, status hari ini, tombol tahan besar, ikon pengaturan di pojok | F-01, F-03 |
| Pembaca hadist | Kartu hadist yang digeser, tombol panah, penanda posisi, tombol Tutup | F-02 |
| Pengaturan | Sakelar dan jam pengingat, sumber hadist, Laporkan kesalahan hadist, Kebijakan privasi | F-04 |

Tidak ada menu bawah atau tab; semua dimulai dari Beranda. Pembaca hadist terbuka layar penuh dan ditutup dengan tombol Tutup.

**Panduan tampilan (usulan)**

- Gaya buku catatan: latar krem, teks hitam hangat, dan satu warna aksen coklat muda untuk tombol utama dan angka hari berturut-turut.
- MVP hanya mode terang (sesuai desain); mode gelap ditunda.
- Teks Arab 26 sp (font Amiri), terjemahan 16 sp, dan mengikuti ukuran huruf ponsel; huruf antarmuka memakai Courier Prime; label kecil minimal 12 sp (desain perlu disesuaikan dari 10-11 px).
- Tombol dan area sentuh besar; bahasa ramah dan tanpa istilah teknis.
- Desain layar beserta semua kondisinya ada di `Bangkit Screens3.html` (menggantikan versi sebelumnya) dan menjadi acuan tampilan.

## 6. Kebutuhan non-fungsional

Aplikasi harus cepat dibuka, jalan tanpa internet, dan mengumpulkan data pribadi sesedikit mungkin.

| Kategori | Kebutuhan |
| --- | --- |
| Kecepatan | Terbuka dalam 2 detik di ponsel Android kelas menengah; tombol tahan bereaksi seketika; geser terasa mulus |
| Offline | Semua fungsi jalan tanpa internet |
| Privasi | Akun opsional. Tanpa akun: data hanya di ponsel. Dengan akun: hanya nama panggilan dan hari berturut-turut di cloud; tanpa iklan dan analitik; hapus akun dari dalam aplikasi; kebijakan privasi di toko aplikasi |
| Mudah dipakai | Huruf dan tombol besar, kontras jelas, mengikuti ukuran huruf ponsel |
| Platform | Android 8.0 ke atas (prioritas MVP) dan iOS 13 ke atas (menyusul); tampilan potret |
| Stabilitas | Hitungan hari berturut-turut tidak hilang saat aplikasi ditutup paksa |

## 7. Spesifikasi teknis (Flutter)

Inti berjalan di dalam aplikasi. Satu-satunya layanan luar adalah Firebase untuk akun opsional (tanpa server sendiri).

| Kebutuhan | Pilihan | Catatan |
| --- | --- | --- |
| Framework | Flutter versi stable terbaru | Satu kode untuk Android dan iOS |
| State management | provider | Cukup untuk 3 layar; tidak perlu Riverpod atau Bloc |
| Penyimpanan data | shared\_preferences | Sumber data tampilan: hari berturut-turut dan jam pengingat; tetap jalan offline |
| Akun (opsional) | firebase\_auth, google\_sign\_in | Masuk dengan Google; dilewati bila Firebase belum dikonfigurasi |
| Cloud (opsional) | cloud\_firestore, firebase\_core | Dokumen `users/{uid}` dan koleksi `reports`; cache offline bawaan; aturan di `firebase/firestore.rules`; panduan di `docs/firebase-setup.md` |
| Buka tautan | url\_launcher | Hanya untuk "Baca versi lengkap" kebijakan privasi |
| Isi hadist | Satu file JSON di folder assets | Dibaca saat aplikasi dibuka |
| Notifikasi | flutter\_local\_notifications + timezone + flutter\_timezone | Pengingat harian dari dalam ponsel; zona waktu mengikuti ponsel |
| Getar dan gestur | Bawaan Flutter (HapticFeedback, GestureDetector, AnimationController, PageView) | Tanpa package tambahan |
| Pindah layar | Navigator bawaan | Hanya 3 layar |
| Font dan ikon | Courier Prime dan Amiri dipaket di folder assets; ikon bawaan Flutter gaya sharp | Font tidak diunduh agar tetap jalan tanpa internet |

**Sengaja tidak dipakai di MVP:** server sendiri, database SQL, Supabase, Firebase Analytics/Crashlytics/Remote Config, login wajib, dan arsitektur berlapis. Firebase hanya Auth + Firestore.

**Cara kerja intinya**

- **Tahan untuk membuka:** `AnimationController` 2 detik berjalan maju saat jari menekan dan mundur saat dilepas. Saat penuh, layar pembaca dibuka dan ponsel bergetar.
- **Geser hadist:** `PageView` dengan satu kartu per hadist; jumlah kartu yang sudah tampil dihitung untuk syarat 3 hadist.
- **Hari berturut-turut:** satu fungsi kecil menerima tanggal hari ini dan data tersimpan, lalu mengembalikan angka baru. Mudah diuji.
- **Akun:** tampilan selalu membaca dari ponsel (offline-first). Cloud adalah salinan: ditulis saat data berubah, dibaca dan digabung saat masuk dan saat aplikasi dibuka kembali. Aturan gabung ada di satu fungsi murni yang diuji.
- **Pengingat:** dijadwalkan ulang setiap kali aplikasi dibuka; izin notifikasi diminta sekali pada pembukaan pertama.

**Struktur folder**

```text
lib/
  main.dart
  screens/      # beranda, pembaca, pengaturan
  models/       # hadist
  services/     # streak, notifikasi, memuat hadist
assets/
  hadith.json
```

## 8. Data dan konten hadist

Data cukup berupa satu file hadist dan beberapa angka yang disimpan di ponsel; kualitas hadist adalah hal terpenting.

**Data yang disimpan di ponsel**

| Data | Isi |
| --- | --- |
| Hari berturut-turut | Angka saat ini dan angka terbaik |
| Tanggal terakhir berhasil | Untuk mengecek apakah ada hari yang terlewat |
| Jumlah hadist hari ini | Untuk syarat 3 hadist |
| Jam pengingat | Bawaan 07.00 |
| Nama panggilan dan status Lewati | Hanya bila memakai akun / memilih Lewati |

**Data di cloud (hanya bila masuk)**

| Field | Isi |
| --- | --- |
| nickname | Nama panggilan |
| streak, best | Hari berturut-turut dan angka terbaik |
| lastSuccess | Tanggal terakhir berhasil |
| reminderOn, reminderHour, reminderMinute | Pengaturan pengingat (opsional; akun lama belum punya) |

**Laporan kesalahan (koleksi `reports`, anonim)**

| Field | Isi |
| --- | --- |
| hadithId, source | Hadist yang dilaporkan |
| type | arabic, translation, source, atau other |
| note | Keterangan (maks 500 huruf) |
| appVersion, createdAt | Versi aplikasi dan waktu server |

**Format file `hadith.json` (contoh isian)**

```json
{
  "id": 1,
  "arabic": "<teks Arab berharakat>",
  "translation": "<terjemahan bahasa Indonesia>",
  "source": "<kitab dan nomor hadist>",
  "grade": "<derajat hadist>"
}
```

**Aturan konten**

1. Ambil hadist dari kitab induk yang dikenal dengan derajat shahih atau hasan, dan cantumkan sumbernya di tiap kartu.
2. Setiap hadist dan terjemahannya ditinjau ustadz atau ahli hadist sebelum dimasukkan.
3. Terjemahan ditulis sendiri dari teks Arab (diputuskan), lalu ditinjau ahli hadist; jangan menyalin terjemahan berhak cipta tanpa izin.
4. Target MVP: sekitar 50 hadist bertema kemalasan, waktu, kerja keras, dan sabar.

**Sumber hadist yang disarankan**

Untuk sekitar 50 hadist, memilih dan menyalin manual dari kitab lebih aman dan lebih sederhana daripada memakai API atau kumpulan data besar.

| Kebutuhan | Saran | Catatan |
| --- | --- | --- |
| Memilih hadist | Arba'in an-Nawawi, Riyadhus Shalihin, dan hadist muttafaq 'alaih (disepakati Bukhari dan Muslim) | Ringkas, bertema akhlak dan amal, derajat kuat |
| Teks Arab dan nomor | Shahih al-Bukhari dan Shahih Muslim; nomor dicek di sunnah.com | Selalu cocokkan dengan kitab cetak atau ustadz |
| Terjemahan Indonesia | Ditulis sendiri dari teks Arab lalu ditinjau ahli hadist (diputuskan) | Terjemahan modern umumnya berhak cipta |
| Derajat hadist | Ikuti penilaian kitab induk dan pensyarah, ditinjau ustadz | Cantumkan di kartu hadist |

- sunnah.com menyediakan API, tetapi kunci akses diminta lewat isu di GitHub, dan pengembang lain meminta salinan data offline ([contoh permintaan](https://github.com/sunnah-com/api/issues/2860)). Untuk 50 hadist, cara ini tidak perlu.
- Ada banyak proyek komunitas di GitHub berisi hadist dengan terjemahan Indonesia ([daftar proyek](https://github.com/topics/hadith-api)). Boleh untuk uji coba, tetapi asal terjemahan dan lisensinya harus dipastikan sebelum dipakai di aplikasi yang dirilis.
- Tampilkan nama kitab dan nomor hadist di setiap kartu agar pengguna bisa memeriksa sendiri.

**Opsi pengambilan data hadist (API)**

Diputuskan: opsi A untuk MVP. Opsi B dan C tidak dipakai di MVP dan hanya dipertimbangkan setelahnya.

| Opsi | Cara kerja | Kelebihan | Kekurangan | Keputusan |
| --- | --- | --- | --- | --- |
| A. File lokal | Hadist dipilih dan diketik manual ke `hadith.json` di folder assets | Offline, tanpa server, mutu terkontrol, bebas risiko lisensi API | Menambah hadist butuh pembaruan aplikasi | Dipakai di MVP |
| B. API saat penyiapan data | Draf hadist diambil dari API di komputer developer, ditinjau ahli, lalu disimpan ke `hadith.json` | Cepat mengumpulkan draf dan nomor rujukan | Tetap perlu tinjauan ahli dan cek lisensi | Tidak dipakai di MVP |
| C. API saat aplikasi berjalan | Aplikasi mengambil hadist dari internet setiap dibuka | Hadist bisa bertambah tanpa rilis ulang | Perlu internet, cache lokal, penanganan error, dan kepastian lisensi; bertentangan dengan prinsip offline | Ditunda setelah MVP |

**Alur untuk opsi B**

1. Pilih kandidat API dan cek syarat pakainya (lihat daftar periksa di bawah).
2. Ambil sekitar 100 hadist kandidat bertema kemalasan, waktu, kerja keras, dan sabar.
3. Saring menjadi sekitar 50 hadist dengan derajat shahih atau hasan.
4. Ahli hadist memeriksa teks Arab, terjemahan, nomor, dan derajat.
5. Simpan hasilnya ke `hadith.json` dan masukkan ke folder assets.

**Kandidat API (belum dipilih)**

- sunnah.com API: sumber rujukan yang paling dikenal; kunci akses diminta lewat isu di GitHub dan perlu persetujuan.
- Proyek komunitas di GitHub, misalnya `hadis-api-id` (REST API hadist dengan terjemahan Indonesia): praktis untuk uji coba; status pemeliharaan dan lisensi terjemahannya belum diperiksa.

**Daftar periksa sebelum memilih API**

- [ ] Lisensi data dan terjemahan Indonesia mengizinkan pemakaian di aplikasi yang dirilis.
- [ ] Cara mendapat akses (kunci, persetujuan) dan batas jumlah permintaan jelas.
- [ ] Tersedia teks Arab berharakat, terjemahan Indonesia, nomor, dan derajat hadist.
- [ ] Proyek masih dipelihara dan datanya bisa dicocokkan dengan kitab asli.
- [ ] Untuk opsi C saja: ada rencana cache offline dan penanganan saat internet mati.

**Aturan gabung saat masuk (F-05)**

- Berhasil paling baru menang; jika tanggal sama, angka lebih besar menang.
- Angka terbaik = yang terbesar dari ponsel, cloud, dan hasil.
- Cloud menyatakan hari ini sudah berhasil: hari ini ikut selesai di ponsel.
- Pengaturan pengingat dari akun menggantikan milik ponsel saat masuk (bila akun sudah punya); akun baru membawa pengaturan ponsel ke cloud.
- Keluar mengosongkan data ponsel agar tidak tercampur dengan akun lain.

**Aturan hari berturut-turut**

- Hari berhasil jika 3 hadist sudah ditampilkan.
- Hari mengikuti tanggal di ponsel. Jika tanggal terakhir berhasil adalah kemarin, angka bertambah; jika lebih lama, mulai dari 1.
- Jika tanggal ponsel diundur ke masa lalu, angka tidak bertambah.

## 9. Rencana rilis dan pengujian

MVP sederhana ini diperkirakan selesai dalam sekitar 5 minggu oleh satu developer Flutter; angka ini perkiraan awal.

| Tahap | Perkiraan | Hasil |
| --- | --- | --- |
| 1. Persiapan | Minggu 1 | Desain 3 layar (sudah ada), peninjau hadist ditetapkan, dan sekitar 50 hadist yang sudah ditinjau |
| 2. Pembuatan | Minggu 2-3 | Tahan, geser, hari berturut-turut, dan pengingat berjalan |
| 3. Uji dan perbaikan | Minggu 4 | Uji ke 5 orang awam dan perbaikan masalah yang ditemukan |
| 4. Rilis | Minggu 5 | Publikasi ke Play Store; App Store menyusul setelah Android stabil |

**Pengujian**

- **Unit test:** hitungan hari berturut-turut (hari berurutan, hari terlewat, tanggal mundur).
- **Uji di ponsel asli:** minimal 2-3 ponsel Android (iPhone saat iOS dirilis), termasuk notifikasi setelah ponsel dimulai ulang.
- **Uji orang awam:** 5 orang mencoba tanpa dibantu; jika ada yang bingung, tampilan diperbaiki.
- **Tinjau konten:** semua hadist diperiksa ustadz atau ahli hadist sebelum rilis.

**Publikasi**

Siapkan akun developer Google Play (Apple Developer Program saat iOS dirilis), ikon, tangkapan layar, deskripsi singkat, dan kebijakan privasi.

## 10. Risiko dan asumsi

Risiko terbesar adalah kesalahan isi hadist dan pengguna yang berhenti setelah beberapa hari.

| Risiko | Mitigasi |
| --- | --- |
| Kesalahan kutipan atau derajat hadist | Sumber kitab induk, tinjauan ahli, tombol lapor kesalahan lewat email |
| Pengguna bosan dan berhenti | Pesan penyemangat yang ramah, tambah hadist lewat pembaruan berkala |
| Pengguna kehilangan hari berturut-turut saat ganti ponsel | Akun Google opsional dengan salinan di cloud |
| Konfigurasi login Google salah (SHA-1/SHA-256, web client) | Panduan `docs/firebase-setup.md`; aplikasi tetap jalan tanpa akun bila gagal |
| Kebijakan Google Play untuk akun (hapus akun, Data safety) | Hapus akun ada di Pengaturan; isi formulir Data safety |
| Hari berturut-turut terputus lalu pengguna merasa gagal | Mulai lagi dengan pesan positif; pertimbangkan pemulihan streak setelah MVP |
| Notifikasi tidak muncul karena izin atau hemat baterai | Jadwalkan ulang setiap aplikasi dibuka; jelaskan manfaat izin |
| Hak cipta terjemahan | Pakai terjemahan berlisensi atau tulis sendiri lalu tinjau |
| Belum ada peninjau hadist | Cari peninjau sebelum minggu 1 berakhir; tanpa peninjau, hadist tidak dirilis |

**Asumsi**

- Pengguna mau meluangkan 1-2 menit per hari.
- Tiga hadist per hari adalah takaran yang pas; nilai ini diuji saat uji orang awam.
- Seorang ahli hadist bisa ditemukan untuk meninjau isi (saat ini belum ada).

## 11. Lampiran

**Pertanyaan terbuka**

- [x] Tahan hanya di awal untuk membuka pembaca; setelah terbuka, hadist bebas digeser. (diputuskan)
- [x] Android lebih dulu; iOS menyusul setelah Android stabil. (diputuskan)
- [x] Nama aplikasi: Bangkit. (diputuskan)
- [x] 3 hadist per hari agar hari dianggap berhasil. (diputuskan)
- [x] Terjemahan ditulis sendiri lalu ditinjau ahli hadist. (diputuskan)
- [x] Hadist ke-3 di desain diganti dengan hadist dari Bukhari atau Muslim. (diputuskan; desain perlu diperbarui)
- [x] Tombol Lanjut membaca dihapus. (diputuskan; desain perlu diperbarui)
- [x] Label kecil minimal 12 sp. (diputuskan; desain perlu diperbarui)
- [x] Mode gelap ditunda. (diputuskan)
- [x] Akun Google memakai Firebase (Auth + Firestore), bukan Supabase. (diputuskan)
- [x] Login boleh dilewati. (diputuskan)
- [x] Pengambilan data hadist memakai opsi A, file lokal. (diputuskan)
- [ ] Siapa ahli hadist yang akan meninjau isi? (belum ditemukan; harus ada sebelum rilis)
- [ ] Alamat email untuk Laporkan kesalahan hadist.
- [ ] Teks kebijakan privasi untuk toko aplikasi (kini juga mencakup akun Google dan data di cloud).
- [ ] Proyek Firebase, sidik jari SHA-1/SHA-256, dan `google-services.json` (lihat `docs/firebase-setup.md`).
- [ ] URL web permintaan hapus akun/data untuk formulir Data safety Google Play.
- [ ] URL kebijakan privasi lengkap (tombol "Baca versi lengkap" memakai placeholder `AppConfig.privacyPolicyUrl`) dan teks final yang ditinjau tim legal.
- [ ] Siapa yang membaca laporan di koleksi `reports` dan alurnya (sementara: lewat Firebase Console).
- [ ] Apakah iOS perlu Sign in with Apple (periksa pedoman App Store saat iOS dikerjakan).

**Glosarium**

| Istilah | Arti |
| --- | --- |
| Mager | Malas gerak; cenderung menunda |
| Streak | Jumlah hari berturut-turut pengguna memenuhi target baca (di layar disebut "Hari berturut-turut") |
| MVP | Versi paling sederhana yang sudah bisa dipakai dan diuji |
| Derajat hadist | Tingkat keshahihan hadist, misalnya shahih atau hasan |

**Riwayat revisi**

| Versi | Tanggal | Perubahan |
| --- | --- | --- |
| 0.1 | 2026-10-09 | Draft awal |
| 0.2 | 2026-10-09 | Disederhanakan: 4 fitur, 3 layar, tanpa server dan database |
| 0.3 | 2026-10-09 | Keputusan: tahan hanya di awal, Android lebih dulu; ditambah saran sumber hadist |
| 0.4 | 2026-10-09 | Disesuaikan dengan desain layar (Bangkit\_Screens.html) |
| 0.5 | 2026-10-09 | Ditambah opsi pengambilan data hadist lewat API |
| 0.6 | 2026-10-09 | Keputusan: nama Bangkit, terjemahan ditulis sendiri, opsi data A, tombol Lanjut membaca dihapus, mode gelap ditunda |
| 0.7 | 2026-10-09 | Akun Google opsional (F-05) dengan Firebase Auth + Firestore; login boleh dilewati; layar Masuk dan Profil; hapus akun |
| 0.8 | 2026-10-10 | Desain Screens3: sapaan sesuai jam, banner pemulihan, status sinkron, ubah nama panggilan, konfirmasi Keluar/Hapus akun, jam pengingat di akun, pesan gagal berbeda, laporan kesalahan (F-06) ke Firestore, kebijakan privasi dengan tautan lengkap |
