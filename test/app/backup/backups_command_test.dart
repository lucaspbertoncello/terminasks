import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/backup/day_copies.dart';
import '../../support/backup/fake_backups.dart';
import '../../support/input/focus_task.dart';
import '../../support/input/has_focus.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_backups_layer.dart';
import '../../support/pump/pump_backups_panel.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_categories_panel.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/type_key.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/tasks/tasks_in_a_row.dart';

void main() {
  testWidgets('"copia" opens the panel, with the copies of the folder and the '
      'focus on the box', (tester) async {
    final sounds = RecordedSounds();
    await pumpDay(
      tester,
      backups: await FakeBackups.withKey(),
      playSound: sounds.play,
    );
    await writeCommand(tester, 'copia');
    sounds.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(backupsPart('copy:0'), findsOne);
    expect(hasFocus(tester, find.byType(PanelBox)), isTrue);
    expect(sounds.asked, [AppSound.open]);
  }, variant: onWindows);

  testWidgets('Esc cancels the question alone, and the next one closes the '
      'panel and gives the focus to the chosen card', (tester) async {
    final tasks = tasksInARow(TaskStatus.todo, 2);
    final sounds = RecordedSounds();
    await pumpDay(tester, tasks: tasks, playSound: sounds.play);
    await focusTask(tester, tasks.last.id);
    await runCommand(tester, 'copia');
    await clickPart(tester, copyPart(0, 'restore'));
    sounds.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);
    expect(copyPart(0, 'keep'), findsNothing);
    expect(hasFocus(tester, copyPart(0, 'restore')), isTrue);
    expect(sounds.asked, [AppSound.close]);

    sounds.clear();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);
    expect(backupsBox, findsNothing);
    expect(hasFocus(tester, cardPart(tasks.last.id)), isTrue);
    expect(sounds.asked, [AppSound.close]);
  }, variant: onWindows);

  for (final (name, close) in [
    (
      'Esc',
      (WidgetTester tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    ),
    (
      'a click on the ground',
      (WidgetTester tester) =>
          tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse),
    ),
  ]) {
    testWidgets('$name closes it with a key typed, which goes with it', (
      tester,
    ) async {
      final container = await pumpBackupsLayer(tester);
      await typeKey(tester);

      await close(tester);
      await settleLayer(tester);
      expect(container.read(openLayerProvider), isNull);
      expect(backupsBox, findsNothing);

      layersOf(tester).open(const BackupsLayer());
      await settleLayer(tester);
      expect(fieldsOfKey(tester), ['', '', '']);
    }, variant: onWindows);
  }

  testWidgets('the keys of the board do nothing under it', (tester) async {
    final container = await pumpBackupsLayer(
      tester,
      backups: await FakeBackups.withKey(inBucket: [copyOfToday]),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.keyN, character: 'n');
    await settleLayer(tester);

    expect(container.read(openLayerProvider), const BackupsLayer());
  }, variant: onWindows);
}
