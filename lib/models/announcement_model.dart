import 'package:cloud_firestore/cloud_firestore.dart';

// Collection: announcements/{autoId}
// Fields: title, message, office (string, e.g. "Registrar"),
//         isImportant (bool), createdBy (UID), createdAt (timestamp, server).
// createdAt is also the date the announcement shows: News sorts by it.

class AnnouncementModel {
  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.office,
    required this.isImportant,
    required this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;

  /// The office that published it, for example "Registrar".
  final String office;

  /// Important announcements are shown first and highlighted.
  final bool isImportant;
  final String createdBy;
  final DateTime? createdAt;

  factory AnnouncementModel.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return AnnouncementModel(
      id: id,
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      office: data['office'] as String? ?? '',
      isImportant: data['isImportant'] as bool? ?? false,
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'message': message,
      'office': office,
      'isImportant': isImportant,
      'createdBy': createdBy,
    };
  }
}
