import 'dart:io';

// Out of the folder of the tests, which `flutter test` runs whole by default.
const String _folder = 'build/joined_tests';

// The programs run a few at a time: with more of them they end closer to each
// other, and with fewer files each one holds less memory.
const int _mostFiles = 60;

// What an annotation asks for, such as the system to run on, is asked by a
// whole program.
final RegExp _annotation = RegExp(r'^@\w', multiLine: true);

/// Joins the files of the tests in few programs: `flutter test` compiles one
/// program for each file that it is given, one after the other, and most of its
/// time goes there.
///
/// Usage: `dart tool/ci/join_tests.dart <file>`, from the root of the project
/// Writes the programs and, in the file, what `flutter test` needs to run them:
/// JOINED_TESTS, for the steps of the checks that come after this one.
void main(List<String> arguments) {
  final [left] = arguments;
  final programs = joinTests(Directory.current);
  final options = [
    '--concurrency=${Platform.numberOfProcessors}',
    ...programs,
  ].join(' ');
  File(left)
      .writeAsStringSync('JOINED_TESTS=$options\n', mode: FileMode.append);
  stdout.writeln(options);
}

/// Writes the programs of [project], and gives the files to run to go through
/// every test: the programs, and the ones that have to go alone.
List<String> joinTests(Directory project) {
  final files = _testFilesIn(project);
  final alone = files.where((file) => _hasAnnotation(project, file)).toSet();
  final together = files.where((file) => !alone.contains(file)).toList();
  Directory('${project.path}/$_folder').createSync(recursive: true);
  final count = (together.length / _mostFiles).ceil();
  return [
    for (var number = 0; number < count; number++)
      _writeProgram(project, number, [
        // Files of the same folder take about the same time: one for each.
        for (var at = number; at < together.length; at += count) together[at],
      ]),
    ...alone,
  ];
}

/// The files of tests of [project], from its root, in the same order in every
/// system.
List<String> _testFilesIn(Directory project) {
  return [
    for (final entity in Directory(
      '${project.path}/test',
    ).listSync(recursive: true))
      if (entity is File && entity.path.endsWith('_test.dart'))
        entity.path.substring(project.path.length + 1).replaceAll(r'\', '/'),
  ]..sort();
}

bool _hasAnnotation(Directory project, String file) {
  return File('${project.path}/$file').readAsStringSync().contains(_annotation);
}

String _writeProgram(Directory project, int number, List<String> files) {
  final program = '$_folder/program_${number}_test.dart';
  File('${project.path}/$program').writeAsStringSync(_programOf(files));
  return program;
}

/// The text of the program of [files], where each one is a group with its name:
/// a test that fails tells its file.
String _programOf(List<String> files) {
  final numbered = files.indexed;
  return [
    "import 'package:flutter_test/flutter_test.dart';",
    '',
    // Flutter only looks for it in the folders of the program.
    "import '../../test/flutter_test_config.dart' as config;",
    for (final (number, file) in numbered) "import '../../$file' as t$number;",
    '',
    'Future<void> main() => config.testExecutable(() {',
    for (final (number, file) in numbered)
      "  group('[${file.substring('test/'.length)}]', t$number.main);",
    '});',
    '',
  ].join('\n');
}
