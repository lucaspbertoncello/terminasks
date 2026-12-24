/// What a message of the status bar tells, which decides its color.
enum StatusMessageKind {
  /// Something to know.
  info,

  /// Something that was done.
  success,

  /// Something that went wrong.
  failure,
}

/// A message of the status bar.
///
/// Two messages with the same words are still two, so that the second one is
/// told again.
final class StatusMessage {
  /// Creates a message that says [text].
  const StatusMessage(this.text, {required this.kind});

  /// What the message says.
  final String text;

  /// What the message tells.
  final StatusMessageKind kind;
}
