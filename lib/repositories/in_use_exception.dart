/// Thrown when a document cannot be deleted because other documents still
/// point to it (for example a faculty that still has classes).
///
/// Firestore does not check "foreign keys" the way an SQL database does, so
/// the repository checks before deleting and throws this instead. The screen
/// shows [message] in a SnackBar, and nothing is deleted.
class InUseException implements Exception {
  const InUseException(this.message);

  final String message;

  @override
  String toString() => message;
}
