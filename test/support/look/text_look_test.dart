import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../pump/pump_note_page.dart';
import '../pump/pump_note_reading.dart';
import 'notes_scene.dart';
import 'text_look.dart';
import 'today_look.dart';

/// What differs from today when the note `moving` says [body] and is drawn in
/// [drawn], and it is looked at in [tone].
Future<List<String>> _differences(
  WidgetTester tester,
  String body, {
  Tone drawn = Tone.dark,
  Tone tone = Tone.dark,
  double left = 0,
}) async {
  final look = await pumpNotePageLook(
    tester,
    'note',
    tone: drawn,
    page: notePageOf(
      text: Transform.translate(
        offset: Offset(left, 0),
        child: readingOf(body),
      ),
    ),
  );
  return textDifferences(tester, look, tone: tone);
}

void main() {
  final body = notesScene().bodies['moving']!;

  testWidgets('the same text has nothing that differs', (tester) async {
    expect(await _differences(tester, body), isEmpty);
  });

  for (final (name, changed, said) in [
    ('a missing line', body.substring(0, body.lastIndexOf('\n')), 'lines'),
    ('another letter', body.replaceFirst('porteiro', 'vizinhos'), 'line 4 is'),
    ('a box turned', body.replaceFirst('[ ]', '[x]'), 'line 4 is'),
    ('a link less', body.replaceFirst('[elevador]', 'elevador '), 'line'),
  ]) {
    testWidgets('$name is told', (tester) async {
      final told = await _differences(tester, changed);

      expect(told.join('\n'), contains(said));
    });
  }

  testWidgets('the colors of the other tone are told', (tester) async {
    final told = await _differences(tester, body, tone: Tone.light);

    expect(told.first, startsWith('the letter 0 of line 0 is'));
  });

  testWidgets('a text 2 px away is told, in its lines and in its areas', (
    tester,
  ) async {
    final told = (await _differences(tester, body, left: 2)).join('\n');

    expect(told, contains('line 0 is at'));
    expect(told, contains('the link elevador is at'));
  });

  testWidgets('a state without a text cannot be compared', (tester) async {
    final look = TodayLook.read('board');

    expect(
      () => textDifferences(tester, look, tone: Tone.dark),
      throwsArgumentError,
    );
  });
}
