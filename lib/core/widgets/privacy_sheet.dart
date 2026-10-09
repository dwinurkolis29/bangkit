import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// "Kebijakan privasi": ringkasan singkat yang sejalan dengan PRD bagian 6.
// TODO(PRD bagian 11): teks kebijakan privasi final (URL untuk toko aplikasi) belum ada.
Future<void> showPrivacySheet(BuildContext context) {
  return showBkSheet<void>(context, builder: (_) => const _PrivacyContent());
}

class _PrivacyContent extends StatelessWidget {
  const _PrivacyContent();

  static const _points = [
    'Akun itu pilihan. Tanpa akun, semua data hanya di ponsel ini.',
    'Masuk dengan Google dipakai untuk menyimpan hari berturut-turut agar aman saat ganti ponsel.',
    'Yang kami simpan di akun: nama panggilan, hari berturut-turut, angka terbaik, dan tanggal terakhir berhasil. Tidak ada riwayat bacaan, tidak ada iklan, tidak ada analitik.',
    'Hadist tersimpan di aplikasi dan bisa dibaca tanpa internet.',
    'Kamu bisa keluar kapan saja atau menghapus akun beserta datanya dari Pengaturan.',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BkLabel('Kebijakan privasi'),
        const SizedBox(height: BkSpace.s6),
        Text('Datamu, kendalimu'.toUpperCase(), style: BkType.headline),
        const SizedBox(height: BkSpace.s10),
        for (final point in _points)
          Padding(
            padding: const EdgeInsets.only(bottom: BkSpace.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('— ', style: BkType.body),
                Expanded(child: Text(point, style: BkType.body)),
              ],
            ),
          ),
        const SizedBox(height: BkSpace.s6),
        BkButton(
          label: 'Tutup',
          variant: BkButtonVariant.outline,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
