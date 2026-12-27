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

  /// All users, A → Z by full name, live (for the admin's People screen).
  Stream<List<UserModel>> watchAllUsers() {
    return _users
        .orderBy('fullName')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Only the lecturers, A → Z (for the lecturer drop-down of a course).
  ///
  /// We filter by role in Firestore and sort here in Dart: where() plus
  /// orderBy() on two different fields would need a composite index.
  Stream<List<UserModel>> watchLecturers() {
    return _users
        .where('role', isEqualTo: UserRole.lecturer.name)
        .snapshots()
        .map((snapshot) {
          final lecturers = snapshot.docs
              .map((doc) => UserModel.fromFirestore(doc.id, doc.data()))
              .toList();
          lecturers.sort((a, b) => a.fullName.compareTo(b.fullName));
          return lecturers;
        });
  }

  /// Creates the profile of an account that already exists in
  /// Authentication. [user.id] must be that account's UID, so we use set()
  /// with our own document ID instead of add().
  Future<void> addUser(UserModel user) async {
    await _users.doc(user.id).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Saves the changed fields of an existing profile.
  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.id).update(user.toMap());
  }

  /// Deletes the profile only. The login account stays in Authentication:
  /// the person can still sign in, but the AuthGate shows "no profile".
  Future<void> deleteUser(String uid) async {
    await _users.doc(uid).delete();
  }
}
