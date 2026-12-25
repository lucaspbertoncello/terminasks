import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drawn_part.dart';
import 'pump_and_compare.dart';
import 'today_look.dart';

const Color _wrong = Color(0xFF00FF00);

final TodayLook _look = TodayLook.read('board');

void main() {
  group('one line tells', () {
    _tells(
      'a part 2 px aside',
      _keyed('newTaskButton', DrawnPart(_look, 'newTaskButton/key')),
      path: 'newTaskButton/key',
      shift: const Offset(2, 0),
      parts: [contains('left is 1874.00, not 1872.20')],
    );
    _tells(
      'a part 2 px lower',
      _title(),
      shift: const Offset(0, 2),
      parts: [equals('card:run/title: top is 280.00, not 278.00')],
    );
    _tells(
      'letters 1 px lower in a part that did not move',
      _title(lettersDown: 1),
      parts: [equals('card:run/title: letters stand on row 296, not 295')],
    );
    _tells(
      'letters 1 px higher in a part that did not move',
      _title(lettersDown: -1),
      parts: [equals('card:run/title: letters stand on row 294, not 295')],
    );
    _tells(
      'a part 2 px wider',
      _title(extraSize: const Offset(2, 0)),
      parts: [equals('card:run/title: width is 371.00, not 369.00')],
    );
    _tells(
      'a part a little more than 1 px wider',
      _title(extraSize: const Offset(1.3, 0)),
      parts: [equals('card:run/title: width is 370.30, not 369.00')],
    );
    _tells(
      'a part 2 px higher',
      _title(extraSize: const Offset(0, 2)),
      parts: [equals('card:run/title: height is 26.00, not 24.00')],
    );
    _tells(
      'another text',
      _title(text: 'Correr na praia'),
      parts: [
        equals('card:run/title: text is "Corrernapraia", not "Corrernoparque"'),
      ],
    );
    _tells(
      'a text that is missing',
      _title(text: ''),
      parts: [equals('card:run/title: text is "", not "Corrernoparque"')],
    );
    _tells(
      'another size of letter',
      _title(fontSize: 15),
      parts: [equals('card:run/title: size is 15.0, not 16.0')],
    );
    _tells(
      'another weight',
      _title(weight: FontWeight.w400),
      parts: [equals('card:run/title: weight is 400, not 600')],
    );
    _tells(
      'another color of letter',
      _title(ink: _wrong),
      parts: [equals('card:run/title: ink is #00FF00, not #9E9B91')],
    );
    _tells(
      'the line that is missing across a text',
      _title(isStruck: false),
      parts: [equals('card:run/title: struck is false, not true')],
    );
    _tells(
      'the line that is too much across a text',
      _keyed(
        'card:essay',
        DrawnPart(_look, 'card:essay/title', isStruck: true),
      ),
      path: 'card:essay/title',
      parts: [equals('card:essay/title: struck is true, not false')],
    );
    _tells(
      'another color behind',
      DrawnPart(
        _look,
        'newTaskButton',
        ground: _wrong,
        border: const Color(0xFFD97757),
        inside: [DrawnPart(_look, 'newTaskButton/key')],
      ),
      path: 'newTaskButton',
      parts: [
        equals('newTaskButton: ground at (1734, 20) is #00FF00, not #D97757'),
      ],
    );
    _tells(
      'a key that is missing, even with the text there',
      DrawnPart(_look, 'card:run/title'),
      parts: [equals('card:run/title: is not on the screen')],
    );
    _tells(
      'a key that is there twice',
      Column(
        children: [
          Center(child: _title()),
          Center(child: _title()),
        ],
      ),
      parts: [equals('card:run/title: is on the screen 2 times')],
    );
    _tells(
      'everything that differs in the same part',
      _title(weight: FontWeight.w400, ink: _wrong),
      parts: [contains('weight is'), contains('; ink is')],
    );
  });
}

/// Tests that [drawing], moved by [shift], differs from [path] in one line, with
/// all of [parts] in it.
void _tells(
  String what,
  Widget drawing, {
  required List<Matcher> parts,
  String path = 'card:run/title',
  Offset shift = Offset.zero,
}) {
  testWidgets(what, (tester) async {
    final differences = await pumpAndCompare(
      tester,
      _look,
      drawing,
      at: path,
      covers: {path},
      shift: shift,
    );

    expect(differences, [allOf(startsWith('$path: '), allOf(parts))]);
  });
}

/// The title of the finished card, with what is given in place of its own.
Widget _title({
  String? text,
  double? fontSize,
  FontWeight? weight,
  Color? ink,
  bool? isStruck,
  Offset extraSize = Offset.zero,
  double lettersDown = 0,
}) {
  return _keyed(
    'card:run',
    DrawnPart(
      _look,
      'card:run/title',
      text: text,
      fontSize: fontSize,
      weight: weight,
      ink: ink,
      isStruck: isStruck,
      extraSize: extraSize,
      lettersDown: lettersDown,
    ),
  );
}

Widget _keyed(String key, Widget child) {
  return KeyedSubtree(key: ValueKey(key), child: child);
}
