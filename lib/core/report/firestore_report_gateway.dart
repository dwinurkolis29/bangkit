import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'report_gateway.dart';

/// Laporan ke koleksi `reports` (hanya boleh dibuat, tidak bisa dibaca dari
/// aplikasi; lihat `firebase/firestore.rules`). Tamu pun bisa mengirim.
class FirestoreReportGateway implements ReportGateway {
  FirestoreReportGateway({required this.ready, FirebaseFirestore? db})
    : _db = db;

  final bool ready;
  final FirebaseFirestore? _db;

  @override
  bool get isAvailable => ready;

  @override
  void submit(ProblemReport r) {
    if (!ready) throw const ReportUnavailable();
    final db = _db ?? FirebaseFirestore.instance;
    final note = r.note.trim();
    unawaited(
      db
          .collection('reports')
          .add({
            'hadithId': r.hadithId,
            'source': r.hadithSource,
            'type': r.type.name,
            'note':
                note.length > AppConfig.maxReportNoteLength
                    ? note.substring(0, AppConfig.maxReportNoteLength)
                    : note,
            'appVersion': AppConfig.version,
            'createdAt': FieldValue.serverTimestamp(),
          })
          .then(
            (_) {},
            onError: (Object e) => debugPrint('Gagal mengirim laporan: $e'),
          ),
    );
  }
}

/// Pengganti saat Firebase tidak aktif.
class NoReportGateway implements ReportGateway {
  const NoReportGateway();

  @override
  bool get isAvailable => false;

  @override
  void submit(ProblemReport report) => throw const ReportUnavailable();
}
