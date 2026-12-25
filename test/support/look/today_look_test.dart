import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'look_part.dart';
import 'today_look.dart';

void main() {
  test('a state brings its window and its parts', () {
    final look = TodayLook.read('boardSmallest');

    expect(look.window, const Size(980, 640));
    expect(TodayLook.read('board').parts, hasLength(greaterThan(130)));
    expect(look.parts['card:run/title']?.isStruck, isTrue);
  });

  test('a state is read from the file it is in', () {
    final look = TodayLook.read('pastDay', file: 'routine_look.json');

    expect(look.parts['card:gym@2026-12-23/due']?.text, 'pulada');
  });

  test('a state that was not measured is told', () {
    expect(() => TodayLook.read('nowhere'), throwsArgumentError);
    expect(() => TodayLook.read('pastDay'), throwsArgumentError);
  });

  test('a part keeps everything that was measured of it', () {
    final button = _part('board', 'newTaskButton');

    expect(button.rect, const Rect.fromLTWH(1732.41, 5, 171.59, 30));
    expect(button.text, '+ nova tarefa n');
    expect(button.own, '+ nova tarefa');
    expect(button.size, 15);
    expect(button.weight, 600);
    expect(button.inkIn(Tone.dark), const Color(0xFF1F1E1D));
    expect(button.inkIn(Tone.light), const Color(0xFFFFFFFF));
    expect(button.probes, hasLength(5));
    expect(button.probes.first, (
      side: 'ground',
      at: const Offset(1734, 20),
      dark: const Color(0xFFD97757),
      light: const Color(0xFFC15F3C),
    ));
  });

  test('a part without a text, an opacity or a line across it says so', () {
    final card = _part('board', 'card:essay');

    expect(card.text, isNull);
    expect(card.own, isNull);
    expect(card.size, isNull);
    expect(card.weight, isNull);
    expect(card.inkIn(Tone.dark), isNull);
    expect(card.isStruck, isFalse);
    expect(card.opacity, 1);
    expect(_part('board', 'card:essay/title').probes, isEmpty);
    expect(_part('board', 'clearFilters').opacity, 0.42);
  });

  test('a point may have been measured in one tone only', () {
    final probes = _part('boardNotebook', 'card:playlist').probes;

    expect(probes.first.dark, const Color(0xFF2B2A27));
    expect(probes.first.light, isNull);
    expect(probes.last.dark, isNull);
    expect(probes.last.light, const Color(0xFFFFFFFF));
  });

  test('a color may let the ground be seen', () {
    final length = _part('pickEnd', 'picker/time:15:30/length');

    expect(length.inkIn(Tone.dark), const Color(0xB31F1E1C));
  });
}

LookPart _part(String state, String path) {
  return TodayLook.read(state).parts[path] ??
      (throw StateError('$path is not in $state'));
}
