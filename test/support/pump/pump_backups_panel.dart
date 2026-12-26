import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/panel/backups_panel.dart';
import 'package:terminasks/ui/shared/pressable/double_click_time.dart';

import '../backup/drawn_backups.dart';
import '../input/add_mouse.dart';
import '../input/field_gestures.dart';
import '../look/written_pieces.dart';
import 'pump_layers.dart';
import 'pump_panel.dart';

/// Who answers `guardar`.
typedef SaveKey = Future<bool> Function({
  required String bucket,
  required String id,
  required String secret,
});

/// The panel of [state], which writes in [log] what it asks for. A key is saved
/// when [isSaved], unless [save] is there to answer; [forget] answers
/// `esquecer`, which otherwise is accepted.
Widget loggedBackupsPanel(
  BackupsState state, {
  List<String>? log,
  SaveKey? save,
  bool isSaved = true,
  Future<bool> Function()? forget,
}) {
  return BackupsPanel(
    state: state,
    today: backupsToday,
    onSave: ({required bucket, required id, required secret}) {
      log?.add('save $bucket $id $secret');
      return save?.call(bucket: bucket, id: id, secret: secret) ??
          Future.value(isSaved);
    },
    onGiveUp: () => log?.add('give up'),
    onForget: () {
      log?.add('forget');
      return forget?.call() ?? Future.value(true);
    },
    onAsk: () => log?.add('ask'),
    onKeep: () => log?.add('keep'),
    onRestore: (copy) => log?.add('restore $copy'),
  );
}

/// A panel on the screen: what it asked for, and its state, which the test may
/// change.
typedef ShownBackups = ({List<String> log, ValueNotifier<BackupsState> state});

/// The lowest and narrowest window.
const Size smallestWindow = Size(980, 640);

/// Shows the panel of [state] alone, as [loggedBackupsPanel] makes it.
Future<ShownBackups> pumpBackupsPanel(
  WidgetTester tester,
  BackupsState state, {
  SaveKey? save,
  bool isSaved = true,
  Future<bool> Function()? forget,
  Size physicalSize = const Size(1920, 1080),
}) async {
  final log = <String>[];
  final shown = ValueNotifier(state);
  addTearDown(shown.dispose);
  await pumpPanel(
    tester,
    ValueListenableBuilder(
      valueListenable: shown,
      builder: (_, state, _) => loggedBackupsPanel(
        state,
        log: log,
        save: save,
        isSaved: isSaved,
        forget: forget,
      ),
    ),
    physicalSize: physicalSize,
  );
  await tester.pumpAndSettle();
  return (log: log, state: shown);
}

/// The box of the panel.
final Finder backupsBox = find.byKey(const ValueKey('backups'));

/// The part of the panel with the key [name].
Finder backupsPart(String name) {
  return find.descendant(
    of: backupsBox,
    matching: find.byKey(ValueKey(name)),
    matchRoot: true,
  );
}

/// The part [name] of the line [index] of the list.
Finder copyPart(int index, String name) {
  return find.descendant(
    of: backupsPart('copy:$index'),
    matching: backupsPart(name),
  );
}

/// All that is written in [part].
String writtenIn(WidgetTester tester, Finder part) {
  return writtenPieces(tester, part).map((piece) => piece.$1).join();
}

/// Writes [text] in the field [name], which takes the focus.
Future<void> writeInField(WidgetTester tester, String name, String text) async {
  await focusField(tester, backupsPart(name));
  await writeText(tester, text);
}

/// Restores the copy of the line [index]: `restaurar`, and `trocar` once the
/// question answers.
Future<void> swapCopy(WidgetTester tester, int index) async {
  await clickPart(tester, copyPart(index, 'restore'));
  await answerCopy(tester, index, 'confirm');
}

/// Clicks [answer], `confirm` or `keep`, of the question that is open in the
/// line [index], once it is not in its first instant any more.
Future<void> answerCopy(WidgetTester tester, int index, String answer) async {
  await tester.pump(doubleClickTime);
  await clickPart(tester, copyPart(index, answer));
}

/// Clicks `restaurar` of the line [index] with a mouse, which then leaves the
/// box.
Future<void> askToRestore(WidgetTester tester, int index) async {
  final mouse = await addMouse(tester);
  final button = tester.getCenter(copyPart(index, 'restore'));
  await mouse.moveTo(button);
  await mouse.down(button);
  await mouse.up();
  await mouse.moveTo(const Offset(10, 10));
  await tester.pumpAndSettle();
}
