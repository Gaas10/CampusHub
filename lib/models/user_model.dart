import 'package:cloud_firestore/cloud_firestore.dart';

// Collection: users/{uid}
// The document ID is the Firebase Authentication UID, so the login account
// and the profile share one ID.
// Fields: universityId (string), fullName (string), email (string),
//         role ("student" | "lecturer" | "admin"), createdAt (timestamp, server).
//
// There is no password field: Firebase Authentication stores the password.
// Lecturers have no collection of their own: a lecturer is a user whose
// role is "lecturer". Students also have a students/{uid} document.

enum UserRole {
  student,
  lecturer,
  admin;

  /// The word shown on screen, for example in the role chip.
  String get label => switch (this) {
    UserRole.student => 'Student',
    UserRole.lecturer => 'Lecturer',
    UserRole.admin => 'Admin',
  };

  /// Reads the role saved in Firestore. `values.byName()` would throw on a
  /// typo, so an unknown or missing value becomes [student], the role with
  /// the fewest rights.
  static UserRole fromName(String? name) {
    return UserRole.values.asNameMap()[name] ?? UserRole.student;
  }
}

class UserModel {
  const UserModel({
    required this.id,
    required this.universityId,
    required this.fullName,
    required this.email,
    required this.role,
    this.createdAt,
  });

  /// The Firebase Authentication UID.
  final String id;
  final String universityId;
  final String fullName;
  final String email;
  final UserRole role;
  final DateTime? createdAt;

  /// "Hodan" from "Hodan Ali", for greetings.
  String get firstName => fullName.trim().split(' ').first;

  factory UserModel.fromFirestore(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      universityId: data['universityId'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: UserRole.fromName(data['role'] as String?),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'universityId': universityId,
      'fullName': fullName,
      'email': email,
      'role': role.name,
    };
  }
}
