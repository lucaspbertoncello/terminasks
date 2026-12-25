import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/cursor/framed_card.dart';
import '../support/database/refused_writes.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/pixels/style_of.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_deletion.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';

const String _deleted = 'tarefa excluída';
const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

/// What a card takes to go away, and the first frame after it.
const Duration _cardOut = Duration(milliseconds: 201);

typedef _Press = Future<void> Function(WidgetTester tester);

String? _selected(WidgetTester tester) {
  return tester.container().read(selectedTaskProvider);
}

void main() {
  for (final (name, press) in <(String, _Press)>[
    ('s', (tester) => pressCharacter(tester, 's')),
    ('y', (tester) => pressCharacter(tester, 'y')),
    ('Enter', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.enter)),
  ]) {
    testWidgets('$name deletes the task, says so for 2,6 s, and the cursor '
        'goes to the one below', (tester) async {
      await askToDelete(tester, 'task1');

      await press(tester);
      await waitForDatabase(tester);

      final colors = clayPalette(Tone.dark);
      expect(styleOf(tester, _deleted)?.color, colors.green);
      expect(cardPart('task1'), findsOneWidget);
      await tester.pump(_cardOut);
      await waitForDatabase(tester);
      expect(cardPart('task1'), findsNothing);
      expect(cardPart('task0'), findsOneWidget);
      expect(_selected(tester), 'task2');
      expect(hasFocus(tester, cardPart('task2')), isTrue);
      // 2599 ms after the answer.
      await tester.pump(const Duration(milliseconds: 2398));
      expect(find.text(_deleted), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text(_deleted), findsNothing);
      expect(await isFramed(tester, 'task2'), isTrue);
    }, variant: onWindows);
  }

  testWidgets('a form opened right after the answer keeps the focus, and the '
      'card goes once it closes', (tester) async {
    await askToDelete(tester, 'task1');

    await pressCharacter(tester, 's');
    await pressCharacter(tester, 'n');
    await settleLayer(tester);

    expect(cardPart('task1'), findsOneWidget);
    expect(hasFocus(tester, formPart('titleField')), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);
    await settleLayer(tester);

    expect(cardPart('task1'), findsNothing);
    expect(_selected(tester), 'task2');
    expect(hasFocus(tester, newTaskButton), isTrue);
    expect(await isFramed(tester, 'task2'), isTrue);
  }, variant: onWindows);

  testWidgets('a deletion that the database refuses leaves the task and the '
      'cursor, and says why for 7 s', (tester) async {
    await askToDelete(tester, 'task1');
    final database = tester.container().read(appDatabaseProvider);
    await tester.runAsync(() => refuseWrites(database, 'tasks'));

    await pressCharacter(tester, 's');
    await waitForDatabase(tester);

    expect(tester.container().read(openLayerProvider), isNull);
    expect(cardPart('task1'), findsOneWidget);
    expect(_selected(tester), 'task1');
    expect(hasFocus(tester, cardPart('task1')), isTrue);
    expect(styleOf(tester, _refused)?.color, clayPalette(Tone.dark).red);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(find.text(_refused), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_refused), findsNothing);
  }, variant: onWindows);
}
