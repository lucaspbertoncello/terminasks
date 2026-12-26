/// What was made of each line of a text that changes: a line that is as it was
/// is not made again.
final class KeptLines<T extends Object> {
  Map<String, T> _kept = {};

  /// What [make] gives for each line of [text], in order. It is only asked for
  /// the lines that the text of the last time did not have.
  List<T> of(String text, T Function(String line) make) {
    final kept = <String, T>{};
    final made = [
      for (final line in text.split('\n'))
        kept[line] ??= _kept[line] ?? make(line),
    ];
    _kept = kept;
    return made;
  }

  /// Forgets all of them.
  void clear() => _kept = {};
}
