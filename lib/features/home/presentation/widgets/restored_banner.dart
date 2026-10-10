import 'package:flutter/material.dart';

import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Setelah masuk ke akun lama: kabar bahwa hari berturut-turut sudah dipulihkan
/// dan digabung dengan bacaan di ponsel. Bisa ditutup.
class RestoredBanner extends StatelessWidget {
  const RestoredBanner({
    super.key,
    required this.streak,
    required this.onClose,
  });

  final int streak;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          BkSpace.s12,
          BkSpace.s8,
          BkSpace.s6,
          BkSpace.s8,
        ),
        decoration: const BoxDecoration(
          color: BkColors.screen,
          border: BkBorders.all,
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_done_sharp, size: 22, color: BkColors.ink),
            const SizedBox(width: BkSpace.s10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$streak hari berturut-turut dipulihkan.',
                    style: BkType.bodySm.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 1),
                  const Text(
                    'Digabung dengan bacaan di ponsel ini.',
                    style: BkType.caption,
                  ),
                ],
              ),
            ),
            BkIconButton(
              icon: Icons.close_sharp,
              semanticLabel: 'Tutup',
              borderless: true,
              iconSize: 20,
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}
