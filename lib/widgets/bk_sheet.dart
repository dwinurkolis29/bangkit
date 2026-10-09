import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Membuka sheet bawah bergaya Bangkit: sudut tajam, garis atas tebal, pegangan kecil.
Future<T?> showBkSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    useSafeArea: true,
    backgroundColor: BkColors.screen,
    barrierColor: BkColors.scrim,
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    builder: (context) => BkSheetFrame(child: builder(context)),
  );
}

/// Isi sheet: pegangan di atas lalu [child]; menyesuaikan area aman bawah.
class BkSheetFrame extends StatelessWidget {
  const BkSheetFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(border: BkBorders.top),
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
              const Center(
                child: SizedBox(
                  width: 40,
                  height: 4,
                  child: ColoredBox(color: BkColors.ink),
                ),
              ),
              const SizedBox(height: BkSpace.s14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
