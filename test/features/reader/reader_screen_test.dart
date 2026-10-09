import 'package:bangkit/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'geser membaca 3 hadist lalu layar penyemangat dengan satu tombol',
    (tester) async {
      final app = await pumpApp(
        tester,
        saved: const {
          'permissionAsked': true,
          'streak': 18,
          'best': 31,
          'lastSuccess': '2026-10-08',
          'day': '2026-10-08',
          'count': 3,
        },
      );
      await holdToOpen(tester);
      expect(find.text('1 / 3'), findsOneWidget);
      expect(
        find.text(app.progress.todayHadith.first.translation),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Hadist berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Hadist berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 3'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(app.progress.done, isTrue);
      expect(app.progress.streak, 19);
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('19 HARI'), findsOneWidget);
      expect(find.text('Kembali ke Beranda'), findsOneWidget);
      expect(find.text('Lanjut membaca'), findsNothing);

      await tester.tap(find.text('Kembali ke Beranda'));
      await tester.pumpAndSettle();
      expect(find.text('BACA LAGI'), findsOneWidget);
      expect(
        find.textContaining('Hari ini selesai.', findRichText: true),
        findsOneWidget,
      );
    },
  );

  testWidgets('panah mundur nonaktif di hadist pertama', (tester) async {
    await pumpApp(tester);
    await holdToOpen(tester);
    final prev = tester.widget<BkIconButton>(
      find.byWidgetPredicate(
        (w) => w is BkIconButton && w.semanticLabel == 'Hadist sebelumnya',
      ),
    );
    expect(prev.opacity, 0.3);
    expect(prev.onPressed, isNull);
  });

  testWidgets(
    'Tutup kembali ke Beranda tanpa menghapus kemajuan; dibuka lagi dilanjutkan',
    (tester) async {
      final app = await pumpApp(tester);
      await holdToOpen(tester);
      await tester.tap(find.bySemanticsLabel('Hadist berikutnya'));
      await tester.pumpAndSettle();
      expect(app.progress.count, 2);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.text('LANJUT'), findsOneWidget);
      expect(
        find.textContaining('Tinggal 1 hadist lagi.', findRichText: true),
        findsOneWidget,
      );

      await holdToOpen(tester, label: 'LANJUT');
      // Dilanjutkan dari hadist terakhir (ke-3), bukan dari awal.
      expect(find.text('3 / 3'), findsOneWidget);
      // Hadist ke-3 menyelesaikan hari: biarkan jeda layar penyemangat berlalu.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('Kembali ke Beranda'), findsOneWidget);
    },
  );
}
