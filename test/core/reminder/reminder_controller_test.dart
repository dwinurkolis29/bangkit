import 'package:bangkit/core/progress/progress_controller.dart';
import 'package:bangkit/core/reminder/reminder_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  final now = DateTime(2026, 10, 9, 6);

  Future<(ReminderController, ProgressController, FakeGateway)> make({
    bool granted = true,
    Map<String, Object> saved = const {},
  }) async {
    final prefs = await memoryPrefs(saved);
    final gateway = FakeGateway(granted: granted);
    final progress = ProgressController(
      prefs: prefs,
      hadith: fakeHadith(),
      clock: () => now,
    );
    final reminder = ReminderController(
      prefs: prefs,
      gateway: gateway,
      progress: progress,
      clock: () => now,
    );
    return (reminder, progress, gateway);
  }

  test('bawaan: aktif pukul 07:00', () async {
    final (r, _, _) = await make();
    expect(r.isOn, isTrue);
    expect((r.hour, r.minute), (7, 0));
  });

  test('start menjadwalkan 7 hari ke depan', () async {
    final (r, _, g) = await make();
    await r.start();
    expect(g.slots.length, 7);
    expect(g.slots.first.at, DateTime(2026, 10, 9, 7));
  });

  test('izin diberikan lewat kartu pertama', () async {
    final (r, _, g) = await make();
    await r.answerPermissionPrompt(allow: true);
    expect(r.permissionAsked, isTrue);
    expect(r.isOn, isTrue);
    expect(r.isDenied, isFalse);
    expect(g.permissionRequests, 1);
    expect(g.slots, isNotEmpty);
  });

  test(
    '"Nanti saja": pengingat mati, peringatan tampil, tidak meminta izin',
    () async {
      final (r, _, g) = await make(granted: false);
      await r.answerPermissionPrompt(allow: false);
      expect(r.isOn, isFalse);
      expect(r.isDenied, isTrue);
      expect(g.permissionRequests, 0);
      expect(g.slots, isEmpty);
    },
  );

  test(
    'izin ditolak ponsel: tidak ada jadwal dan aplikasi tetap jalan',
    () async {
      final (r, _, g) = await make(granted: false);
      await r.answerPermissionPrompt(allow: true);
      expect(r.isOn, isFalse);
      expect(r.isDenied, isTrue);
      expect(g.slots, isEmpty);
    },
  );

  test(
    'sakelar dimatikan lalu dinyalakan kembali meminta izin bila perlu',
    () async {
      final (r, _, g) = await make();
      await r.answerPermissionPrompt(allow: true);
      await r.toggle();
      expect(r.isOn, isFalse);
      expect(g.slots, isEmpty);
      await r.toggle();
      expect(r.isOn, isTrue);
      expect(g.slots, isNotEmpty);
    },
  );

  test('ganti jam: jadwal dihitung ulang dan tersimpan', () async {
    final (r, _, g) = await make();
    await r.setTime(21, 0);
    expect(g.slots.first.at, DateTime(2026, 10, 9, 21));
    final (r2, _, _) = await make(
      saved: {'reminderHour': 21, 'reminderMinute': 0},
    );
    expect(r2.hour, 21);
  });

  test('hari selesai: pengingat hari ini dibatalkan', () async {
    final (r, p, g) = await make();
    await r.start();
    expect(g.slots.first.at.day, 9);
    for (var i = 0; i < 3; i++) {
      p.markShown(i);
    }
    await Future<void>.delayed(Duration.zero);
    expect(g.slots.first.at.day, 10);
  });

  test(
    'kembali dari pengaturan ponsel dengan izin aktif: peringatan hilang',
    () async {
      final (r, _, g) = await make(granted: false);
      await r.answerPermissionPrompt(allow: false);
      expect(r.isDenied, isTrue);
      g.granted = true;
      await r.refreshPermission();
      expect(r.isDenied, isFalse);
    },
  );
}
