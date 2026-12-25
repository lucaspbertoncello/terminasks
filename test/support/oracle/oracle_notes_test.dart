import 'package:flutter_test/flutter_test.dart';

import 'oracle_file.dart';
import 'oracle_notes.dart';

/// [text] as `note_editing.json` shortens the long ones.
String _shortened(String text) {
  if (text.length <= 100) {
    return text;
  }
  final end = text.substring(text.length - 12);
  return '${text.substring(0, 5)}…${text.length}…$end';
}

void main() {
  final file = readOracleFile('note_editing.json') as Map<String, Object?>;
  final entries = oracleEntries(file['cases']);
  final cases = oracleEditingCases();

  test('the cases have the texts of the file, written in full', () {
    expect(cases, hasLength(25));
    for (final (index, entry) in entries.indexed) {
      final (:name, :body, :select, :steps) = cases[index];
      expect(name, entry['name']);
      expect(_shortened(body), entry['body'], reason: name);
      expect([select.start, select.end], entry['select'], reason: name);
      expect(steps, hasLength((entry['after'] as List<Object?>).length));
    }
  });

  test(
    'the steps are those of the file, but for the link that does not fit',
    () {
      for (final (index, entry) in entries.indexed) {
        final (:name, body: _, select: _, :steps) = cases[index];
        if (name == 'colar um link sem espaço sobrando') {
          continue;
        }
        for (final (at, json) in oracleEntries(entry['after']).indexed) {
          final step = steps[at];
          expect(step.step, json['step'], reason: name);
          expect(step.value, json['value'], reason: name);
          expect(_shortened(step.shown), json['shown'], reason: name);
          expect(
            [step.selection.start, step.selection.end],
            json['selection'],
            reason: name,
          );
          expect(_shortened(step.body), json['body'], reason: name);
          expect(step.copied, json['copied'], reason: name);
          expect(step.message, json['message'], reason: name);
        }
      }
    },
  );

  test('the link that does not fit leaves the note as it is', () {
    final (name: _, :body, :select, :steps) = cases.last;

    expect(body, '${'x' * 19990} a');
    expect(steps.single.value, 'https://a.example.com/x');
    expect(steps.single.body, body);
    expect(steps.single.shown, body);
    expect(steps.single.selection, select);
  });
}
