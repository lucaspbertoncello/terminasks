import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

import '../../../support/notes/shown_arrows.dart';

const String _link = '[a](https://a.example.com/x)';

NoteTextController _controllerOf(String body) {
  final controller = NoteTextController(body);
  addTearDown(controller.dispose);
  return controller;
}

String _shown(NoteTextController controller) {
  return shownArrows(controller.text, controller.marks);
}

TerminalThemeData _themeOf(Tone tone) => TerminalThemeData(
  tone: tone,
  font: AppFont.geist,
  pixelRatio: 1,
  isMotionReduced: false,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a note opens with its addresses put away and the caret at its start, '
      'and its body is the one it was given', () {
    final controller = _controllerOf('ver $_link hoje');

    expect(_shown(controller), 'ver [a]↗ hoje');
    expect(controller.selection, const TextSelection.collapsed(offset: 0));
    expect(controller.body, 'ver $_link hoje');
  });

  test('a loose address is in the body as it will be saved', () {
    final controller = _controllerOf('ver https://a.example.com/x hoje');

    expect(
      controller.body,
      'ver [a.example.com](https://a.example.com/x) hoje',
    );
  });

  test('leaving puts away also the address in which the caret still is', () {
    final controller = _controllerOf('')
      ..value = const TextEditingValue(
        text: '- https://a.example.com/x',
        selection: TextSelection.collapsed(offset: 25),
      )
      ..foldAll();

    expect(_shown(controller), '- [a.example.com]↗');
    expect(controller.selection, const TextSelection.collapsed(offset: 18));
  });

  test('leaving a text with every address put away tells nobody', () {
    final controller = _controllerOf('ver $_link hoje');
    var told = 0;
    controller
      ..addListener(() => told++)
      ..foldAll();

    expect(told, 0);
  });

  test('the box of a line turns, and a line without one stays', () {
    final controller = _controllerOf('$_link\n[ ] um\n[x] dois');

    expect(controller.toggleLine(1), isTrue);
    expect(controller.toggleLine(2), isTrue);
    expect(controller.toggleLine(0), isFalse);
    expect(controller.toggleLine(9), isFalse);
    expect(controller.body, '$_link\n[x] um\n[ ] dois');
  });

  test('the caret goes to the end of a line, or of the text', () {
    final controller = _controllerOf('$_link\n\numa linha');

    for (final (line, caret) in [(0, 4), (1, 5), (2, 15), (null, 15)]) {
      controller.placeCaret(line: line);
      expect(
        controller.selection,
        TextSelection.collapsed(offset: caret),
        reason: '$line',
      );
    }
  });

  test('what is drawn has a letter for each one of the text', () {
    final controller = _controllerOf(
      '\$ topo\n\n  - um $_link\t\n[x] \uE000 $_link 😀\n# fim\n',
    );

    final drawn = controller.drawnIn(_themeOf(Tone.dark)).toPlainText();

    expect(drawn, _shown(controller));
    expect(drawn.length, controller.text.length);
  });

  test('a change draws only its line again, and another tone all of them', () {
    final controller = _controllerOf('- um $_link\n- dois\n- três');
    List<InlineSpan> drawnIn(Tone tone) => [
      for (final span in controller.drawnIn(_themeOf(tone)).children!)
        if (span.toPlainText() != '\n') span,
    ];
    final before = drawnIn(Tone.dark);

    controller.text = controller.text.replaceFirst('dois', 'doi');
    final after = drawnIn(Tone.dark);

    expect(after[0], same(before[0]));
    expect(after[1].toPlainText(), '- doi');
    expect(after[2], same(before[2]));
    expect(drawnIn(Tone.light)[0], isNot(before[0]));
  });

  test('a text knows where its selection was when it was last left', () {
    final controller = _controllerOf('um dois')
      ..selection = const TextSelection(baseOffset: 3, extentOffset: 7)
      ..value = const TextEditingValue(
        text: 'um ',
        selection: TextSelection.collapsed(offset: 3),
      );
    expect(controller.lastSelection, isNull);

    controller
      ..text = 'um dois'
      ..selection = const TextSelection.collapsed(offset: 0);

    expect(
      controller.lastSelection,
      const TextSelection(baseOffset: 3, extentOffset: 7),
    );
  });
}
