/// One text in the vault of passwords of the system.
///
/// Every call may throw a `SecretStoreFailure`.
abstract interface class SecretStore {
  /// The text that is there, or null when there is none.
  Future<String?> read();

  /// Puts [secret] there, in the place of what there was.
  ///
  /// It has only letters, numbers, `-`, `_` and `=`: what a program of any
  /// system takes without quotes.
  Future<void> write(String secret);

  /// Takes the text out. Nothing there is not a failure.
  Future<void> delete();
}
