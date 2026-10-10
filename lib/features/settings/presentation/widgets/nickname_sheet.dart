import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Ubah nama panggilan. Mengembalikan nama baru (sudah dipangkas) bila "Simpan" ditekan.
Future<String?> showNicknameSheet(BuildContext context, String current) {
  return showBkSheet<String>(
    context,
    builder: (_) => _NicknameContent(current: current),
  );
}

class _NicknameContent extends StatefulWidget {
  const _NicknameContent({required this.current});

  final String current;

  @override
  State<_NicknameContent> createState() => _NicknameContentState();
}

class _NicknameContentState extends State<_NicknameContent> {
  late final TextEditingController _c = TextEditingController(
    text: widget.current,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _save() {
    final nick = _c.text.trim();
    if (nick.isEmpty) return;
    Navigator.pop(context, nick);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Naik bersama papan ketik.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Nama panggilan'.toUpperCase(),
            style: BkType.headline.copyWith(fontSize: 18),
          ),
          const SizedBox(height: BkSpace.s14),
          BkTextField(
            controller: _c,
            maxLength: AppConfig.maxNicknameLength,
            showCounter: true,
            helper: 'Dipakai di sapaan Beranda dan notifikasi.',
            autofocus: true,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: BkSpace.s14),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _c,
            builder: (context, value, _) {
              final empty = value.text.trim().isEmpty;
              return Opacity(
                opacity: empty ? 0.4 : 1,
                child: BkButton(
                  label: 'Simpan',
                  onPressed: empty ? null : _save,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
