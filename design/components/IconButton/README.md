# BkIconButton

`lib/widgets/bk_icon_button.dart`

Tombol ikon persegi bergaris `thick`.

Props: `icon`, `semanticLabel` (**wajib**), `onPressed`, `size` (bawaan 44), `iconSize` (22), `filled`, `opacity`.

- Bawaan: latar `screen`, garis `ink`; ditekan: `pressed`.
- `filled`: latar `accent` tanpa garis, turun 2px saat ditekan. Hanya untuk tombol "berikutnya" di Pembaca (52, ikon 24).
- Nonaktif di ujung daftar: `opacity: 0.3` dan `onPressed: null`.
- Area sentuh minimal 44x44.
