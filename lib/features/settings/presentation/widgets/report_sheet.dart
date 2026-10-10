import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/progress/progress_controller.dart';
import '../../../../core/report/report_gateway.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Laporkan kesalahan hadist: pilih hadist hari ini, jenis kesalahan, keterangan.
/// Mengembalikan true bila laporan dikirim.
Future<bool> showReportSheet(BuildContext context) async {
  final sent = await showBkSheet<bool>(
    context,
    framed: false,
    builder: (_) => const _ReportContent(),
  );
  return sent ?? false;
}

class _ReportContent extends StatefulWidget {
  const _ReportContent();

  @override
  State<_ReportContent> createState() => _ReportContentState();
}

class _ReportContentState extends State<_ReportContent> {
  int _hadith = 0;
  ReportType _type = ReportType.translation;
  bool _unavailable = false;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _send() {
    final hadith = context.read<ProgressController>().todayHadith[_hadith];
    try {
      context.read<ReportGateway>().submit(
        ProblemReport(
          hadithId: hadith.id,
          hadithSource: hadith.source,
          type: _type,
          note: _note.text,
        ),
      );
      Navigator.pop(context, true);
    } on ReportUnavailable {
      setState(() => _unavailable = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = context.watch<ProgressController>().todayHadith.length;

    return BkTitledSheet(
      title: 'Laporkan kesalahan',
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BkLabel('Hadist hari ini'),
            const SizedBox(height: BkSpace.s8),
            Row(
              children: [
                for (var i = 0; i < count; i++) ...[
                  if (i > 0) const SizedBox(width: BkSpace.s6),
                  Expanded(
                    child: BkChoiceButton(
                      label: '${i + 1} / ${AppConfig.dailyTarget}',
                      selected: _hadith == i,
                      onTap: () => setState(() => _hadith = i),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: BkSpace.s14),
            const BkLabel('Jenis kesalahan'),
            const SizedBox(height: BkSpace.s4),
            for (final t in ReportType.values)
              BkRadioRow(
                label: t.label,
                selected: _type == t,
                onTap: () => setState(() => _type = t),
              ),
            const SizedBox(height: BkSpace.s14),
            _NotePad(controller: _note),
            if (_unavailable) ...[
              const SizedBox(height: BkSpace.s14),
              const BkAlertBox(
                icon: Icons.error_sharp,
                bold: 'Laporan belum bisa dikirim.',
                text: 'Coba lagi nanti.',
              ),
            ],
            const SizedBox(height: BkSpace.s14),
            BkButton(label: 'Kirim laporan', onPressed: _send),
          ],
        ),
      ),
    );
  }
}

/// Kolom keterangan di atas kertas bergaris dengan garis tebal di kiri.
class _NotePad extends StatelessWidget {
  const _NotePad({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: BkColors.ink, width: 3)),
      ),
      child: BkPaper(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            BkSpace.s12,
            BkSpace.s10,
            BkSpace.s12,
            BkSpace.s10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BkLabel('Keterangan (opsional)'),
              TextField(
                controller: controller,
                minLines: 3,
                maxLines: 5,
                maxLength: AppConfig.maxReportNoteLength,
                cursorColor: BkColors.accent,
                style: BkType.body.copyWith(height: 28 / 14),
                decoration: const InputDecoration(
                  counterText: '',
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: 'mis. kata ketiga di teks Arab tertukar',
                  hintStyle: TextStyle(color: BkColors.muted),
                  contentPadding: EdgeInsets.only(top: BkSpace.s4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
