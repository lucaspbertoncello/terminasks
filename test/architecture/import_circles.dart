const String _self = 'package:terminasks/';

/// Lists the circles in [imports]: the groups of files that, from one import to
/// the next, come back to themselves. Who reads one of them has to read them
/// all.
///
/// Each file is named from the root of the project, and has what it imports as
/// it is written there. The files of a circle are in the order of their names,
/// and so are the circles.
List<List<String>> importCircles(Map<String, List<String>> imports) {
  final files = imports.keys.toList()..sort();
  final reached = {for (final file in files) file: _reachedBy(file, imports)};
  bool reaches(String from, String to) => reached[from]?.contains(to) ?? false;

  final circles = <List<String>>[];
  for (final file in files) {
    final isNew = !circles.any((circle) => circle.contains(file));
    if (isNew && reaches(file, file)) {
      circles.add([
        for (final other in files)
          if (reaches(file, other) && reaches(other, file)) other,
      ]);
    }
  }
  return circles;
}

/// The files that [file] needs, by its [imports] and by the ones of what it
/// imports. It is one of them only when it comes back to itself.
Set<String> _reachedBy(String file, Map<String, List<String>> imports) {
  final reached = <String>{};
  final left = [file];
  while (left.isNotEmpty) {
    for (final address in imports[left.removeLast()] ?? const <String>[]) {
      final next = 'lib/${address.replaceFirst(_self, '')}';
      if (address.startsWith(_self) && reached.add(next)) {
        left.add(next);
      }
    }
  }
  return reached;
}
