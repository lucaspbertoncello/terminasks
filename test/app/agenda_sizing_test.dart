import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/shell/window_cursor_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/drag/block_in_hand.dart';
import '../support/drag/size_in_hand.dart';
import '../support/drag/size_of_agenda.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/sound/recorded_sounds.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _thursday = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);

void main() {
  testWidgets('the hours grow 1 px for each 3 of the mouse, from 32 to 96, and '
      'are saved once', (tester) async {
    await pumpAgendaDay(tester);
    final hand = await SizeInHand.press(tester, onTheHours(tester));

    for (final (down, height) in [
      (30.0, 54),
      (600.0, 96),
      (-600.0, 32),
      (-9.0, 41),
    ]) {
      await hand.bringBy(Offset(0, down));
      expect(agendaSizeOf(tester).hourHeight, height);
    }
    expect(savedSettings(tester), isEmpty);

    await hand.drop();
    await tester.pump();
    expect(savedSettings(tester), [(SettingKey.agendaRowHeight, '41')]);
  }, variant: onWindows);

  for (final (:name, :placeOf, :way, :cursor, key: _) in agendaGrips) {
    testWidgets('while $name is dragged the size changes once in each frame, '
        'and no task is read', (tester) async {
      final container = await pumpAgendaDay(
        tester,
        tasks: [timedTask('noon', start: 12, end: 14)],
        overrides: [watchedTasksRepository()],
      );
      final tasks = container.read(tasksRepositoryProvider);
      final asked = (tasks as WatchedTasksRepository).asked..clear();
      var changes = 0;
      container.listen(agendaSizeProvider, (_, _) => changes++);
      final hand = await SizeInHand.press(tester, placeOf(tester));

      for (var step = 1; step <= 5; step++) {
        await hand.slip(way * (step - 0.5));
        await hand.bringBy(way * step.toDouble());
        expect(changes, step);
      }

      await hand.drop();
      expect(changes, 5);
      expect(asked, isEmpty);
    }, variant: onWindows);

    testWidgets('while $name is dragged the whole window has its cursor, the '
        'mode is NORMAL, and the keys and the views wait', (tester) async {
      final container = await pumpAgendaDay(tester);
      final hand = await SizeInHand.press(tester, placeOf(tester));
      expect(container.read(windowCursorProvider), isNull);
      await hand.bringBy(way);

      expect(container.read(windowCursorProvider), cursor);
      expect(find.text('NORMAL'), findsOneWidget);
      final size = agendaSizeOf(tester);
      for (final character in ['+', '-', '0', 'n', ']', 'v', '?']) {
        final wasTaken = await pressCharacter(tester, character);
        expect(wasTaken, isTrue, reason: character);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(isSizing(tester), isTrue);
      expect(agendaSizeOf(tester), size);
      expect(container.read(openLayerProvider), isNull);
      expect(container.read(openDayProvider), _thursday);
      expect(container.read(viewProvider), AppView.agenda);

      await hand.drop();
      expect(container.read(windowCursorProvider), isNull);
      await pressCharacter(tester, '0');
      expect(agendaSizeOf(tester).hourHeight, 44);
      await tester.pump(const Duration(seconds: 2));
    }, variant: onWindows);

    testWidgets('letting $name go over a day of the header does not open it, '
        'and is heard only as let go', (tester) async {
      final sounds = RecordedSounds();
      final container = await pumpAgendaDay(tester, playSound: sounds.play);
      final hand = await SizeInHand.press(tester, placeOf(tester));

      await hand.bringBy(way);
      expect(isSizing(tester), isTrue);
      await hand.bringMouseTo(tester.getCenter(agendaDay(_friday)));
      await hand.drop();

      expect(isSizing(tester), isFalse);
      expect(container.read(openDayProvider), _thursday);
      expect(sounds.asked, [AppSound.drop]);
    }, variant: onWindows);

    testWidgets('$name does not follow the mouse when the form opened after '
        'the press', (tester) async {
      final container = await pumpAgendaDay(tester);
      final size = agendaSizeOf(tester);
      final hand = await SizeInHand.press(tester, placeOf(tester));
      await pressCharacter(tester, 'n');
      await settleLayer(tester);
      expect(formBox, findsOneWidget);

      await hand.bringBy(way);

      expect(isSizing(tester), isFalse);
      expect(agendaSizeOf(tester), size);
      expect(container.read(windowCursorProvider), isNull);
      await hand.drop();

      container.read(openLayerProvider.notifier).close();
      await settleLayer(tester);
      final again = await SizeInHand.press(tester, placeOf(tester));
      await again.bringBy(way);
      expect(isSizing(tester), isTrue);
      await again.drop();
    }, variant: onWindows);

    testWidgets('$name does not follow the mouse when a pen took a block after '
        'the press', (tester) async {
      await pumpAgendaDay(
        tester,
        tasks: [timedTask('noon', start: 12, end: 14)],
      );
      final size = agendaSizeOf(tester);
      final mouse = await tester.startGesture(
        placeOf(tester),
        kind: PointerDeviceKind.mouse,
      );
      const penKind = PointerDeviceKind.stylus;
      final pen = await BlockInHand.take(tester, 'noon', kind: penKind);
      final target = agendaTargetOf(tester);
      expect(target, isNotNull);

      await mouse.moveBy(way);
      await tester.pump();

      expect(isSizing(tester), isFalse);
      expect(agendaSizeOf(tester), size);
      expect(agendaTargetOf(tester), target);
      await mouse.up();
      await pen.drop();
    }, variant: onWindows);
  }
}
