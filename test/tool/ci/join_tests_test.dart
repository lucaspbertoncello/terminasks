import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/ci/join_tests.dart';
import '../../support/backup/data_folder.dart';

/// A project with [files] in its folder `test`, each one with its text.
Directory _projectWith(Map<String, String> files) {
  final project = newDataFolder();
  for (final MapEntry(key: name, value: text) in files.entries) {
    File('${project.path}/test/$name')
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
  }
  return project;
}

List<String> _linesOf(Directory project, String program) {
  return File('${project.path}/$program').readAsLinesSync();
}

void main() {
  test('a program runs each file as a group with its name, after what comes '
      'before every test', () {
    final project = _projectWith({
      'ui/card_test.dart': 'void main() {}',
      'app_test.dart': 'void main() {}',
      'support/pump_card.dart': 'void pumpCard() {}',
    });

    final programs = joinTests(project);

    expect(programs, ['build/joined_tests/program_0_test.dart']);
    expect(_linesOf(project, programs.single), [
      "import 'package:flutter_test/flutter_test.dart';",
      '',
      "import '../../test/flutter_test_config.dart' as config;",
      "import '../../test/app_test.dart' as t0;",
      "import '../../test/ui/card_test.dart' as t1;",
      '',
      'Future<void> main() => config.testExecutable(() {',
      "  group('[app_test.dart]', t0.main);",
      "  group('[ui/card_test.dart]', t1.main);",
      '});',
    ]);
  });

  test('a file with an annotation goes alone: it would be lost in a group', () {
    final project = _projectWith({
      'a_test.dart': 'void main() {}',
      'sound_test.dart': "@TestOn('windows')\nlibrary;\n\nvoid main() {}",
    });

    final programs = joinTests(project);

    expect(programs, [
      'build/joined_tests/program_0_test.dart',
      'test/sound_test.dart',
    ]);
    expect(
      _linesOf(project, programs.first).join(),
      isNot(contains('sound_test.dart')),
    );
  });

  test('many files go in programs of about the same size, each one once', () {
    final names = [for (var number = 100; number < 230; number++) 't$number'];
    final project = _projectWith({
      for (final name in names) '${name}_test.dart': 'void main() {}',
    });

    final groups = [
      for (final program in joinTests(project))
        [
          for (final line in _linesOf(project, program))
            if (line.contains('group(')) line.split('[').last.substring(0, 4),
        ],
    ];

    expect(groups.map((names) => names.length), [44, 43, 43]);
    expect(groups.expand((names) => names), unorderedEquals(names));
  });
}
