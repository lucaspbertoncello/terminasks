import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'today_look.dart';

void main() {
  test('a note brings its lines, its letters, its areas and its scroll', () {
    final look = TodayLook.read('note', file: 'notes_look.json');

    expect(look.lines.first, (
      line: 0,
      text: r'$ mudança',
      at: const Offset(1459, 157.5),
      width: 81.0,
    ));
    expect(look.areas.where((area) => area.kind == 'link'), hasLength(4));
    expect(
      look.areas.firstWhere((area) => area.text == 'elevador').rect,
      const Rect.fromLTWH(1644, 279, 80, 21),
    );
    expect(look.inks.where((ink) => ink.isStruck), isNotEmpty);
    expect(look.inks.first.ink, const Color(0xFFD97757));
    expect(look.scroll, 0);
    expect(TodayLook.read('noteLong', file: 'notes_look.json').scroll, 300);
  });

  test('where no text was measured, all of it is empty', () {
    final look = TodayLook.read('board');

    expect(look.lines, isEmpty);
    expect(look.inks, isEmpty);
    expect(look.areas, isEmpty);
    expect(look.scroll, 0);
  });
}
