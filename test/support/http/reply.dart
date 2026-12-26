import 'dart:io';

/// What the server of a test does with a request.
final class Reply {
  /// Creates a reply that does [act], after the whole body arrived when it
  /// [readsBody].
  const Reply(this.act, {this.readsBody = true});

  /// What it does.
  final Future<void> Function(HttpRequest request) act;

  /// Whether it waits for the whole body before.
  final bool readsBody;
}
