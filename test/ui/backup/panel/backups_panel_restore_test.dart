import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';

/// Shows the panel and answers `trocar` to the question of [mondayCopy], which
/// is only in the bucket.
Future<ShownBackups> _swap(WidgetTester tester) async {
  final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
  await clickPart(tester, copyPart(4, 'restore'));
  await clickPart(tester, copyPart(4, 'confirm'));
  return shown;
}

/// Tells the panel that the copy is on its way.
Future<void> _fetch(WidgetTester tester, ShownBackups shown) async {
  shown.state.value = drawnBackups('backupsFetching');
  await tester.pumpAndSettle();
}

/// Tells the panel that the copy did not take the place of the data.
Future<void> _fail(WidgetTester tester, ShownBackups shown) async {
  shown.state.value = drawnBackups('backupsNotRestored');
  await tester.pumpAndSettle();
}

/// Whether the focus is on the box itself, and on nothing in it.
bool _isOnBox(WidgetTester tester) {
  return hasFocus(tester, find.byType(PanelBox)) &&
      !hasFocus(tester, backupsBox);
}

/// Where the focus goes with `trocar`.
void main() {
  testWidgets('it waits on the box while the copy comes', (tester) async {
    final shown = await _swap(tester);
    expect(_isOnBox(tester), isTrue);

    await _fetch(tester, shown);

    expect(_isOnBox(tester), isTrue);
  });

  testWidgets('it goes to `restaurar` of the copy that was not restored, each '
      'time', (tester) async {
    final shown = await _swap(tester);
    await _fetch(tester, shown);
    await _fail(tester, shown);
    expect(hasFocus(tester, copyPart(4, 'restore')), isTrue);

    await clickPart(tester, copyPart(4, 'restore'));
    await clickPart(tester, copyPart(4, 'confirm'));
    expect(_isOnBox(tester), isTrue);
    // The same thing wrong, in the same frame: the state only seems not to
    // have changed.
    shown.state.value = shown.state.value.copyWith(copyProblem: () => null);
    await _fail(tester, shown);

    expect(hasFocus(tester, copyPart(4, 'restore')), isTrue);
  });

  testWidgets('it stays where the person took it meanwhile', (tester) async {
    final shown = await _swap(tester);
    await _fetch(tester, shown);
    await clickPart(tester, backupsPart('change'));
    expect(hasFocus(tester, backupsPart('keyIdField')), isTrue);

    await _fail(tester, shown);

    expect(hasFocus(tester, backupsPart('keyIdField')), isTrue);
  });

  testWidgets('it stays on the box when the copy that was not restored left '
      'the list', (tester) async {
    final shown = await _swap(tester);

    shown.state.value = drawnBackups('backupsNotRestored')
        .copyWith(bucket: listed(drawnOnDisk));
    await tester.pumpAndSettle();

    expect(copyPart(4, 'restore'), findsNothing);
    expect(_isOnBox(tester), isTrue);
  });
}
