# BkSwitch

`lib/widgets/bk_switch.dart`

Sakelar persegi (bukan `Switch` Material). Lacak 48x26 dengan garis `thick`, tombol 19x19, animasi 120ms.
- Hidup: lacak `ink`, tombol `accent`, tombol di kanan.
- Mati: lacak `screen`, tombol `ink`, tombol di kiri.
Tidak menangani ketukan sendiri; bungkus dengan baris yang bisa diketuk (`SettingsRow`) dan beri label teks di sebelahnya.
