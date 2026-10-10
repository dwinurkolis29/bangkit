import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Pesan singkat di bawah layar: papan `ink`, garis aksen 5px di kiri, tanda centang.
/// Tahan sampai pindah layar (dikelola ScaffoldMessenger), jadi aman dipanggil
/// sebelum navigasi.
void showBkToast(BuildContext context, String message) {
  showBkToastOn(ScaffoldMessenger.of(context), message);
}

/// Versi untuk [ScaffoldMessengerState] yang sudah ditangkap sebelum `await`.
void showBkToastOn(ScaffoldMessengerState messenger, String message) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 2600),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(BkSpace.s12, 0, BkSpace.s12, 36),
        shape: const RoundedRectangleBorder(),
        content: Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: BkSpace.s14,
              vertical: BkSpace.s12,
            ),
            decoration: const BoxDecoration(
              color: BkColors.ink,
              border: Border(
                left: BorderSide(color: BkColors.accent, width: 5),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_sharp, size: 20, color: BkColors.accent),
                const SizedBox(width: BkSpace.s12),
                Expanded(
                  child: Text(
                    message,
                    style: BkType.bodySm.copyWith(
                      color: BkColors.screen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
}
