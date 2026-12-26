import 'dart:io';

/// What the group of [pattern] finds in each place of [file], in order.
List<String> namesIn(String file, String pattern) {
  final text = File(file).readAsStringSync();
  return [
    for (final found in RegExp(pattern, multiLine: true).allMatches(text))
      found[1]!,
  ];
}
