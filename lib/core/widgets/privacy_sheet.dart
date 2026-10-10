import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../config/app_config.dart';

/// "Kebijakan privasi": ringkasan singkat (draf, wajib ditinjau tim legal) dan
/// tombol ke versi lengkap. Dipakai di layar Masuk dan Pengaturan.
// TODO(PRD bagian 11): teks final dan URL kebijakan lengkap belum ada.
Future<void> showPrivacySheet(BuildContext context) {
  return showBkSheet<void>(
    context,
    framed: false,
    builder: (_) => const _PrivacyContent(),
  );
}

class _PrivacyContent extends StatelessWidget {
  const _PrivacyContent();

  static const _sections = <(String, String)>[
    (
      'Yang disimpan',
      'Nama dan email dari akun Google, nama panggilan, hari berturut-turut, dan jam pengingat.',
    ),
    (
      'Yang tidak disimpan',
      'Lokasi, kontak, dan isi ponsel lainnya. Tidak ada iklan.',
    ),
    (
      'Tanpa akun',
      'Jika tidak masuk, semua data hanya ada di ponsel ini dan tidak dikirim ke mana pun.',
    ),
    (
      'Menghapus data',
      'Pilih Hapus akun di Pengaturan untuk menghapus semua datamu dari server.',
    ),
  ];

  Future<void> _openFull() async {
    try {
      await launchUrl(
        Uri.parse(AppConfig.privacyPolicyUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('Gagal membuka kebijakan privasi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BkTitledSheet(
      eyebrow: 'Diperbarui ${AppConfig.privacyUpdated}',
      title: 'Kebijakan privasi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (title, body) in _sections) ...[
            BkLabel(title, strong: true, color: BkColors.ink),
            const SizedBox(height: BkSpace.s4),
            Text(body, style: BkType.bodySm.copyWith(height: 21 / 13)),
            const SizedBox(height: BkSpace.s16),
          ],
          const BkDashedBorder(
            strokeWidth: BkBorderWidth.thick,
            dash: 6,
            gap: 4,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: BkSpace.s12,
                vertical: BkSpace.s10,
              ),
              child: Text(
                'Ringkasan ini draf desain. Isi akhir wajib ditinjau tim legal.',
                style: BkType.caption,
              ),
            ),
          ),
          const SizedBox(height: BkSpace.s16),
          BkButton(
            label: 'Baca versi lengkap',
            variant: BkButtonVariant.outline,
            trailingIcon: Icons.open_in_new_sharp,
            height: 48,
            onPressed: _openFull,
          ),
        ],
      ),
    );
  }
}
