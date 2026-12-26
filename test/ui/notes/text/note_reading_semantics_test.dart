import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_note_reading.dart';

void main() {
  testWidgets('each line is a text, each link a link with its word, and each '
      'box says what it does and how it is', (tester) async {
    final calls = ReadingCalls();
    await pumpNoteReading(
      tester,
      'ver [a planta](https://example.com)\n[ ] medir\n[x] ligar',
      calls: calls,
    );

    for (final text in ['ver a planta', '[ ] medir', '[x] ligar']) {
      final line = find.semantics.byLabel(text);
      expect(line, findsOne);
      expect(line, isNot(isSemantics(isButton: true)));
    }
    expect(
      find.semantics.byLabel('a planta'),
      isSemantics(isLink: true, isButton: false, hasTapAction: true),
    );
    expect(
      find.semantics.byLabel('Marcar'),
      isSemantics(hasToggledState: true, isToggled: false, hasTapAction: true),
    );
    expect(
      find.semantics.byLabel('Desmarcar'),
      isSemantics(hasToggledState: true, isToggled: true, hasTapAction: true),
    );

    tester.semantics.tap(find.semantics.byLabel('a planta'));
    tester.semantics.tap(find.semantics.byLabel('Desmarcar'));
    expect(calls.opened, [0]);
    expect(calls.toggled, [2]);
  });

  testWidgets('an empty line is not read', (tester) async {
    await pumpNoteReading(tester, 'a\n\nb');

    expect(
      find.semantics.byPredicate(
        (node) => node.label.isEmpty && node.childrenCount == 0,
      ),
      findsNothing,
    );
  });

  testWidgets('the hint of an empty note is a button that writes', (
    tester,
  ) async {
    final calls = ReadingCalls();
    await pumpNoteReading(tester, '', calls: calls);
    final hint = find.semantics.byLabel(
      'vazia. clique aqui ou aperte enter para escrever.',
    );

    expect(hint, isSemantics(isButton: true, hasTapAction: true));
    tester.semantics.tap(hint);
    expect(calls.edited, [null]);
  });
}
