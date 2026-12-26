/// The file of the data has a format that a newer version of the app made, and
/// that this one does not know.
final class NewerDatabaseException implements Exception {
  /// Creates the exception.
  const NewerDatabaseException();
}
