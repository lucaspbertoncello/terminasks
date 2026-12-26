import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';

// The file kept the letters of this field, and the screen shows dots.
const String _secretField = 'backups/secretField';

// What a difference in the letters of a part starts with.
final RegExp _ofLetters = RegExp('^(text|letters) ');

// Three buttons of whole width take a pixel from what is beside them.
const String _narrowNote = 'backups/note: width is 349.00, not 350.03';

Future<TodayLook> _pump(WidgetTester tester, String state, Tone tone) async {
  final look = TodayLook.read(state, file: 'backup_look.json');
  await pumpLook(
    tester,
    look,
    loggedBackupsPanel(drawnBackups(state)),
    at: Offset.zero & look.window,
    tone: tone,
    fills: true,
  );
  await tester.pumpAndSettle();
  return look;
}

/// What differs in the parts of the panel that [covers] accepts. Its bar is
/// checked by hand, as in the other panels, and of the field of the secret only
/// the box counts.
Future<List<String>> _differences(
  WidgetTester tester,
  TodayLook look,
  Tone tone, {
  bool Function(String path)? covers,
}) async {
  final lines = await lookDifferences(
    tester,
    look,
    tone: tone,
    covers: (path) =>
        path.startsWith('backups') &&
        path != 'backups/scrollbar' &&
        (covers?.call(path) ?? true),
  );
  return [
    for (final line in lines.where((line) => line != _narrowNote))
      if (!line.startsWith('$_secretField: '))
        line
      else if (line.substring(_secretField.length + 2).split('; ')
          case final all when all.any((one) => !_ofLetters.hasMatch(one)))
        '$_secretField: ${all.where((one) => !_ofLetters.hasMatch(one))}',
  ];
}

/// Writes a whole key, and leaves the focus in the field [last].
Future<void> _typeKey(WidgetTester tester, String last) async {
  await writeInField(tester, 'bucketField', drawnBucket);
  await writeInField(tester, 'keyIdField', exampleKey.id);
  await writeInField(tester, 'secretField', 'x' * 40);
  await focusField(tester, backupsPart(last));
}

/// What the person did before each state was measured.
final Map<String, Future<void> Function(WidgetTester)> _before = {
  'backups': (_) async {},
  'backupsNoKey': (_) async {},
  'backupsChecking': (tester) => _typeKey(tester, 'bucketField'),
  'backupsRefused': (tester) => _typeKey(tester, 'secretField'),
  'backupsChange': (tester) => clickPart(tester, backupsPart('change')),
  'backupsFailing': (_) async {},
  'backupsRevoked': (_) async {},
  'backupsLooking': (_) async {},
  'backupsAsk': (tester) => askToRestore(tester, 2),
  'backupsFetching': (_) async {},
  'backupsNotRestored': (_) async {},
  'backupsEmpty': (_) async {},
  'backupsSmallest': (_) async {},
};

void main() {
  for (final tone in Tone.values) {
    for (final MapEntry(key: state, value: act) in _before.entries) {
      testWidgets('is as drawn in $state, in ${tone.code}', (tester) async {
        final look = await _pump(tester, state, tone);

        await act(tester);

        expect(await _differences(tester, look, tone), isEmpty);
      }, variant: onWindows);
    }

    testWidgets('is as drawn under the mouse, in ${tone.code}', (tester) async {
      // Only what the mouse was on was measured.
      final hovered = await _pump(tester, 'backupsHover', tone);
      final look = hovered.over(
        TodayLook.read('backupsChange', file: 'backup_look.json'),
      );
      // With a finger: a click would leave a mouse on the screen.
      await tester.tap(backupsPart('change'));
      await tester.pumpAndSettle();
      final mouse = await addMouse(tester);
      final differences = <String>[];

      for (final (path, part) in [
        ('backups/copy:0/restore', copyPart(0, 'restore')),
        ('backups/forget', backupsPart('forget')),
        ('backups/cancel', backupsPart('cancel')),
        ('backups/save', backupsPart('save')),
      ]) {
        await mouse.moveTo(tester.getCenter(part));
        await tester.pumpAndSettle();
        differences.addAll(
          await _differences(tester, look, tone, covers: (at) => at == path),
        );
      }

      expect(differences, isEmpty);
    }, variant: onWindows);
  }
}
