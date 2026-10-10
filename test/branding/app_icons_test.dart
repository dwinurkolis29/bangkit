import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Penjaga ikon aplikasi (dibuat oleh tool/icons/generate_icons.py): ukuran benar,
/// iOS tanpa alpha, dan kerangka Android lengkap.
({int w, int h, int colorType}) _png(String path) {
  final b = File(path).readAsBytesSync();
  final d = ByteData.sublistView(Uint8List.fromList(b.sublist(0, 33)));
  expect(b.sublist(1, 4), 'PNG'.codeUnits, reason: '$path bukan PNG');
  return (w: d.getUint32(16), h: d.getUint32(20), colorType: b[25]);
}

void main() {
  const res = 'android/app/src/main/res';

  test(
    'Android: ikon biasa, lapisan adaptif, monokrom, dan ikon notifikasi tiap kerapatan',
    () {
      const legacy = {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
      };
      const layer = {
        'mdpi': 108,
        'hdpi': 162,
        'xhdpi': 216,
        'xxhdpi': 324,
        'xxxhdpi': 432,
      };
      const stat = {
        'mdpi': 24,
        'hdpi': 36,
        'xhdpi': 48,
        'xxhdpi': 72,
        'xxxhdpi': 96,
      };
      for (final e in legacy.entries) {
        final p = _png('$res/mipmap-${e.key}/ic_launcher.png');
        expect((p.w, p.h), (e.value, e.value), reason: 'launcher ${e.key}');
      }
      for (final e in layer.entries) {
        for (final name in [
          'ic_launcher_foreground',
          'ic_launcher_monochrome',
        ]) {
          final p = _png('$res/drawable-${e.key}/$name.png');
          expect((p.w, p.h), (e.value, e.value), reason: '$name ${e.key}');
          expect(p.colorType, 6, reason: '$name harus punya alpha (RGBA)');
        }
      }
      for (final e in stat.entries) {
        final p = _png('$res/drawable-${e.key}/ic_stat_bangkit.png');
        expect((p.w, p.h), (e.value, e.value), reason: 'stat ${e.key}');
      }
    },
  );

  test('Android: ikon adaptif memuat latar, lapisan depan, dan monokrom', () {
    final xml =
        File('$res/mipmap-anydpi-v26/ic_launcher.xml').readAsStringSync();
    for (final tag in ['<background', '<foreground', '<monochrome']) {
      expect(xml, contains(tag));
    }
    expect(
      File('$res/values/colors.xml').readAsStringSync(),
      contains('#F6F1E8'),
    );
  });

  test(
    'iOS: semua ukuran sesuai Contents.json dan tanpa alpha (syarat App Store)',
    () {
      const dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      final images =
          (jsonDecode(File('$dir/Contents.json').readAsStringSync())
                  as Map<String, dynamic>)['images']
              as List;
      expect(images, isNotEmpty);
      for (final im in images.cast<Map<String, dynamic>>()) {
        final w = double.parse((im['size'] as String).split('x').first);
        final scale = int.parse((im['scale'] as String).replaceAll('x', ''));
        final px = (w * scale).round();
        final p = _png('$dir/${im['filename']}');
        expect((p.w, p.h), (px, px), reason: '${im['filename']}');
        expect(
          p.colorType,
          2,
          reason: '${im['filename']} tidak boleh punya alpha',
        );
      }
      expect(_png('$dir/Icon-App-1024x1024@1x.png').w, 1024);
    },
  );

  test('Merek: master 1024 dan ikon Play Store 512', () {
    expect(_png('design/brand/icon_1024.png').w, 1024);
    expect(_png('design/brand/play_store_512.png').w, 512);
  });
}
