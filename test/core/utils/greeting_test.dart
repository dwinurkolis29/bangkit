import 'package:bangkit/core/utils/greeting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime at(int h) => DateTime(2026, 10, 9, h);

  test('bagian hari mengikuti jam', () {
    expect(
      {
        for (final h in [0, 3, 4, 10, 11, 14, 15, 17, 18, 23])
          h: Greeting.partOfDay(at(h)),
      },
      {
        0: 'Malam',
        3: 'Malam',
        4: 'Pagi',
        10: 'Pagi',
        11: 'Siang',
        14: 'Siang',
        15: 'Sore',
        17: 'Sore',
        18: 'Malam',
        23: 'Malam',
      },
    );
  });

  test('tamu: "Selamat {bagian hari}"', () {
    expect(Greeting.title(at(8), signedIn: false), 'Selamat pagi');
    expect(
      Greeting.title(at(20), signedIn: false, nickname: 'Fulan'),
      'Selamat malam',
    );
  });

  test('sudah masuk: "{Bagian hari}, {nama}"; nama kosong jadi "kamu"', () {
    expect(
      Greeting.title(at(8), signedIn: true, nickname: ' Fulan '),
      'Pagi, Fulan',
    );
    expect(Greeting.title(at(13), signedIn: true), 'Siang, kamu');
    expect(
      Greeting.title(at(13), signedIn: true, nickname: '  '),
      'Siang, kamu',
    );
  });
}
