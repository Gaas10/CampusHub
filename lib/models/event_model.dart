import 'package:cloud_firestore/cloud_firestore.dart';

// Collection: events/{autoId}
// Fields: title, category ("workshop" | "seminar" | "sports" | "cultural" |
//         "exam" | "other"), description, startAt (timestamp),
//         endAt (timestamp), place, organizer,
//         audience ("everyone" | "faculty" | "class"),
//         facultyId (string or null), classId (string or null),
//         createdBy (UID), createdAt (timestamp, server).
//
// The diagram's event_date + start_time + end_time became two timestamps,
// startAt and endAt: a Timestamp already holds a date and a time.
// facultyId is set only when audience is "faculty", classId only when it
// is "class".

enum EventCategory {
  workshop,
  seminar,
  sports,
  cultural,
  exam,
  other;

  String get label => switch (this) {
    EventCategory.workshop => 'Workshop',
    EventCategory.seminar => 'Seminar',
    EventCategory.sports => 'Sports',
    EventCategory.cultural => 'Cultural',
    EventCategory.exam => 'Exam',
    EventCategory.other => 'Other',
  };

  /// An unknown or missing category becomes [other].
  static EventCategory fromName(String? name) {
    return EventCategory.values.asNameMap()[name] ?? EventCategory.other;
  }
}

enum EventAudience {
  everyone,
  faculty,
  // `class` is a Dart keyword, so the value is class_ in Dart.
  // In Firestore it is saved as "class" (see value below).
  class_;

  /// The text saved in Firestore. Use this, not `.name`.
  String get value => this == EventAudience.class_ ? 'class' : name;

  String get label => switch (this) {
    EventAudience.everyone => 'Everyone',
    EventAudience.faculty => 'Faculty',
    EventAudience.class_ => 'Class',
  };

  /// An unknown or missing audience becomes [everyone].
  static EventAudience fromValue(String? value) {
    for (final audience in EventAudience.values) {
      if (audience.value == value) return audience;
    }
    return EventAudience.everyone;
  }
}

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.startAt,
    required this.endAt,
    required this.place,
    required this.organizer,
    required this.audience,
    this.facultyId,
    this.classId,
    required this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final EventCategory category;
  final String description;
  final DateTime startAt;
  final DateTime endAt;
  final String place;
  final String organizer;
  final EventAudience audience;

  /// Only for audience faculty: the faculty that may see the event.
  final String? facultyId;

  /// Only for audience class: the class that may see the event.
  final String? classId;
  final String createdBy;
  final DateTime? createdAt;

  /// Is this event for a student of this class and faculty?
  bool isFor({required String classId, required String facultyId}) {
    return switch (audience) {
      EventAudience.everyone => true,
      EventAudience.faculty => this.facultyId == facultyId,
      EventAudience.class_ => this.classId == classId,
    };
  }

  factory EventModel.fromFirestore(String id, Map<String, dynamic> data) {
    final startAt = (data['startAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    return EventModel(
      id: id,
      title: data['title'] as String? ?? '',
      category: EventCategory.fromName(data['category'] as String?),
      description: data['description'] as String? ?? '',
      startAt: startAt,
      // An event saved without an end time ends when it starts.
      endAt: (data['endAt'] as Timestamp?)?.toDate() ?? startAt,
      place: data['place'] as String? ?? '',
      organizer: data['organizer'] as String? ?? '',
      audience: EventAudience.fromValue(data['audience'] as String?),
      facultyId: data['facultyId'] as String?,
      classId: data['classId'] as String?,
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category.name,
      'description': description,
      'startAt': Timestamp.fromDate(startAt),
      'endAt': Timestamp.fromDate(endAt),
      'place': place,
      'organizer': organizer,
      'audience': audience.value,
      'facultyId': facultyId,
      'classId': classId,
      'createdBy': createdBy,
    };
  }
}
