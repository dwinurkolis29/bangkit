import 'package:cloud_firestore/cloud_firestore.dart';

import 'cloud_profile.dart';
import 'cloud_store.dart';

/// Satu dokumen per pengguna: `users/{uid}`. Aturan keamanan: `firebase/firestore.rules`.
/// Cache offline Firestore menyala otomatis di Android dan iOS.
class FirestoreCloudStore implements CloudStore {
  FirestoreCloudStore([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<CloudProfile?> read(String uid) async {
    try {
      final snap = await _doc(uid).get();
      final data = snap.data();
      return data == null ? null : CloudProfile.fromMap(data);
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        throw NetworkUnavailable(e.code);
      }
      rethrow;
    }
  }

  @override
  Future<void> write(String uid, CloudProfile profile) => _doc(uid).set({
    ...profile.toMap(),
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  @override
  Future<void> delete(String uid) => _doc(uid).delete();

  @override
  Future<void> waitForPendingWrites() => _db.waitForPendingWrites();
}
