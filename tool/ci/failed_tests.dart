import 'dart:convert';
import 'dart:io';
import 'dart:math';

// GitHub shows the first ten errors of a step, and cuts a long one.
const int _mostParts = 9;
const int _partLength = 3300;

// One test may tell a whole screen.
const int _reasonLength = 1500;

// How the framework tells what a widget test threw.
final RegExp _thrown = RegExp(
  'was thrown running a test: (.*?) When the exception was thrown',
);

final RegExp _color = RegExp(
  r'Color\(alpha: [\d.]+, red: ([\d.]+), green: ([\d.]+), blue: ([\d.]+), '
  r'colorSpace: ColorSpace\.sRGB\)',
);

/// Writes every test that failed, with its reason, into annotations: reading
/// the log needs a login, an annotation does not.
///
/// Usage: `dart tool/ci/failed_tests.dart "<title>" <file of the JSON reporter>`
void main(List<String> arguments) {
  final [title, path] = arguments;
  final failed = failedTests(File(path).readAsLinesSync());
  final text = '${failed.length} failed\n${failed.join('\n')}';
  final parts = min((text.length / _partLength).ceil(), _mostParts);
  for (var part = 0; part < parts; part++) {
    final start = part * _partLength;
    final end = min(start + _partLength, text.length);
    // An annotation is a single line. The percent sign goes first: it starts
    // the codes of the others.
    final line = text
        .substring(start, end)
        .replaceAll('%', '%25')
        .replaceAll('\r', '%0D')
        .replaceAll('\n', '%0A');
    stdout.writeln('::error title=$title, ${part + 1} of $parts::$line');
  }
}

/// The file, the name and the reason of each test that failed in [lines], as
/// the JSON reporter of the tests writes them.
List<String> failedTests(Iterable<String> lines) {
  final files = <int, String>{};
  final names = <int, String>{};
  final told = <int, String>{};
  final failed = <String>[];
  for (final event in lines.map(_eventOf)) {
    switch (event) {
      case {'suite': {'id': final int id, 'path': final String path}}:
        files[id] = _fileIn(path);
      case {
        'type': 'testStart',
        'test': {
          'id': final int id,
          'name': final String name,
          'suiteID': final int file,
        },
      }:
        names[id] = '${files[file]}$name';
      case {'testID': final int id, 'message': final String text}:
      case {'testID': final int id, 'error': final String text}:
        told[id] = '${told[id] ?? ''}$text\n';
      case {'testID': final int id, 'result': 'failure' || 'error'}:
        failed.add('${names[id]}\n   ${_reasonIn(told[id] ?? '')}');
    }
  }
  return failed;
}

/// The file of tests in [path], as it goes before their names. A program that
/// joins many files has none: `join_tests.dart` puts them in the names.
String _fileIn(String path) {
  final [_, ...inTests] = path.replaceAll(r'\', '/').split('/test/');
  return inTests.isEmpty ? '' : '[${inTests.last}] ';
}

/// The event in [line], or null when it has something else: Flutter writes
/// lines of its own among them.
Object? _eventOf(String line) {
  try {
    return jsonDecode(line);
  } on FormatException {
    return null;
  }
}

/// What went wrong, in one line, from what the test told.
String _reasonIn(String told) {
  final text = told
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(_color, (match) => _colorCode(match.groups([1, 2, 3])));
  final thrown = _thrown.allMatches(text).map((match) => match.group(1));
  final reason = thrown.isEmpty ? text.trim() : thrown.join(' | ');
  return reason.substring(0, min(reason.length, _reasonLength));
}

String _colorCode(List<String?> channels) {
  final codes = [
    for (final channel in channels.nonNulls)
      (double.parse(channel) * 255).round().toRadixString(16).padLeft(2, '0'),
  ];
  return '#${codes.join().toUpperCase()}';
}
