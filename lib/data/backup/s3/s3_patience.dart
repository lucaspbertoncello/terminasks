/// How long to wait for S3. Past it, the request is aborted.
final class S3Patience {
  /// Creates the patience of the app. The tests give a shorter one.
  const S3Patience({
    this.connection = const Duration(seconds: 10),
    this.list = const Duration(seconds: 20),
    this.silence = const Duration(seconds: 30),
    this.sending = const Duration(minutes: 5),
  });

  /// To connect.
  final Duration connection;

  /// For a whole list, with all of its pages.
  final Duration list;

  /// With nothing coming in a download, the wait for its headers included.
  final Duration silence;

  /// For a whole send, from the request to the answer.
  final Duration sending;
}
