import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'bk_icon_button.dart';

/// Membuka sheet bawah bergaya Bangkit: sudut tajam, garis atas tebal, pegangan kecil.
///
/// Isi sheet dibungkus [BkSheetFrame]; untuk sheet berjudul panjang (kebijakan privasi,
/// laporan) pakai [BkTitledSheet] di dalam [builder].
Future<T?> showBkSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
  bool enableDrag = true,
  Color borderColor = BkColors.ink,
  bool framed = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: dismissible,
    enableDrag: dismissible && enableDrag,
    useSafeArea: true,
    backgroundColor: BkColors.screen,
    barrierColor: BkColors.scrim,
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    builder:
        (context) =>
            framed
                ? BkSheetFrame(
                  borderColor: borderColor,
                  child: builder(context),
                )
                : builder(context),
  );
}

/// Isi sheet sederhana: pegangan di atas lalu [child]; menyesuaikan area aman bawah.
class BkSheetFrame extends StatelessWidget {
  const BkSheetFrame({
    super.key,
    required this.child,
    this.borderColor = BkColors.ink,
  });

  final Widget child;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: borderColor, width: BkBorderWidth.thick),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            BkSpace.s18,
            BkSpace.s10,
            BkSpace.s18,
            BkSpace.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BkSheetHandle(),
              const SizedBox(height: BkSpace.s14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Pegangan kecil di atas sheet (40x4).
class BkSheetHandle extends StatelessWidget {
  const BkSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox(
      width: 40,
      height: 4,
      child: ColoredBox(color: BkColors.ink),
    ),
  );
}

/// Sheet berjudul: kepala tetap (eyebrow kecil + judul + tombol Tutup, garis bawah
/// tebal), isi bisa digulir. Untuk isi panjang.
class BkTitledSheet extends StatelessWidget {
  const BkTitledSheet({
    super.key,
    required this.title,
    required this.child,
    this.eyebrow,
    this.onClose,
  });

  final String title;
  final String? eyebrow;
  final Widget child;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(border: BkBorders.top),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: BkSpace.s10, bottom: BkSpace.s4),
              child: BkSheetHandle(),
            ),
            Container(
              padding: const EdgeInsets.only(
                left: BkSpace.s18,
                right: BkSpace.s6,
                bottom: BkSpace.s8,
              ),
              decoration: const BoxDecoration(border: BkBorders.bottom),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (eyebrow != null)
                          Text(eyebrow!.toUpperCase(), style: BkType.label),
                        Text(
                          title.toUpperCase(),
                          style: BkType.headline.copyWith(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                  BkIconButton(
                    icon: Icons.close_sharp,
                    semanticLabel: 'Tutup',
                    borderless: true,
                    onPressed: onClose ?? () => Navigator.maybePop(context),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  BkSpace.s18,
                  BkSpace.s14,
                  BkSpace.s18,
                  BkSpace.s34,
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
