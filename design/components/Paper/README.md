# BkPaper dan BkDottedLine

`lib/widgets/bk_paper.dart`

**BkPaper** — latar kertas bergaris (garis `ruled` tiap 28 dp, baris ke-28). Props: `color` (bawaan `paper`), `lineColor`, `border`.
- `binder: true` menambah margin titik-titik di x=26 dan tiga lubang binder di kiri (kartu hadist). Isi diberi inset kiri `BkPaper.binderGutter + s12`.

**BkDottedLine** — garis vertikal titik-titik setinggi induk (sisi kiri layar penyemangat).

Dipakai oleh: kartu hadist, kartu petunjuk (`BkHintCard`), layar penyemangat.
