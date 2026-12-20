import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

/// Reads and writes the users collection (one document per login account).
///
/// The document ID is the Firebase Authentication UID, so the profile of the
/// signed-in user is simply users/{currentUser.uid}.
class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// The profile of [uid], or null when the account has no users document
  /// yet (the AuthGate then shows "Your account has no profile yet").
  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return UserModel.fromFirestore(doc.id, data);
  }

  /// The same profile, live: it emits again whenever the document changes.
  Stream<UserModel?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : UserModel.fromFirestore(doc.id, data);
    });
  }
}
