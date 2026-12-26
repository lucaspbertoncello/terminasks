import 'dart:async';

import 'package:terminasks/domain/version/published_version.dart';

/// The question about the last version, which is answered when the test says so
/// and counts how many times it was asked.
final class FakeVersionQuestion {
  /// Creates a question with no answer yet.
  FakeVersionQuestion();

  /// Creates a question that was already answered with [version].
  FakeVersionQuestion.answered(PublishedVersion? version) {
    answer(version);
  }

  final Completer<PublishedVersion?> _answer = Completer();

  /// How many times it was asked.
  int asks = 0;

  /// Takes the place of who asks GitHub.
  Future<PublishedVersion?> ask() {
    asks++;
    return _answer.future;
  }

  /// Answers [version] to whoever asked, and to whoever still will.
  void answer(PublishedVersion? version) => _answer.complete(version);
}
