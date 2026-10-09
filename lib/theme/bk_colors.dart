// Mengikuti design/tokens.json (color.tokens). Ubah nilai di sumbernya dulu.

import 'package:flutter/painting.dart';

/// Semua warna design system Bangkit (hanya mode terang; mode gelap ditunda).
abstract final class BkColors {
  /// `screen` — latar semua layar dan permukaan tombol outline.
  static const Color screen = Color(0xFFF6F1E8);

  /// `ink` — teks utama, garis tepi, kartu hari berturut-turut, tombol tahan.
  static const Color ink = Color(0xFF171515);

  /// `ink-soft` — label kecil, subjudul, teks pendamping.
  static const Color inkSoft = Color(0xFF4A4542);

  /// `accent` — satu-satunya warna aksen (tombol utama, angka hari berturut-turut).
  static const Color accent = Color(0xFFC49A6C);

  /// `accent-deep` — aksen untuk teks besar di atas krem.
  static const Color accentDeep = Color(0xFFA97F53);

  /// `paper` — kartu hadist dan banner catatan.
  static const Color paper = Color(0xFFEFE9DE);

  /// `pressed` — latar tombol outline saat ditekan.
  static const Color pressed = Color(0xFFE4DDD0);

  /// `ruled` — garis buku pada kartu hadist.
  static const Color ruled = Color(0xFFDCD4C8);

  /// `divider` — pemisah daftar, cincin tahan kosong, bayangan keras.
  static const Color divider = Color(0xFFD6CEC2);

  /// `muted` — teks redup di atas ink, garis margin.
  static const Color muted = Color(0xFFA79E94);

  /// `dashed` — garis putus-putus kotak belum terisi.
  static const Color dashed = Color(0xFF7A736C);

  /// `margin` — tepi lubang binder pada kartu hadist.
  static const Color margin = Color(0xFF8E867E);

  /// `error` — peringatan izin notifikasi ditolak.
  static const Color error = Color(0xFFB3261E);

  /// `surface` — putih; hanya tombol Masuk dengan Google.
  static const Color surface = Color(0xFFFFFFFF);

  /// `line-soft` — garis tepi tipis kartu akun.
  static const Color lineSoft = Color(0xFFCFC7BA);

  /// `scrim` — latar gelap di belakang sheet (40%).
  static const Color scrim = Color(0x66171515);

  /// `scrim` untuk layar penyemangat (55%).
  static const Color scrimStrong = Color(0x8C171515);
}
