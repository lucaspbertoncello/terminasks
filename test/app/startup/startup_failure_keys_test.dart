import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/ui/backup/panel/backups_panel_view.dart';

import '../../support/backup/restore_texts.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/input/click_on.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/press_tab.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_backups_panel.dart';
import '../../support/pump/pump_failure_copies.dart';
import '../../support/pump/pump_gate.dart';
import '../../support/pump/pump_scroll_keys.dart';
import '../../support/scroll/scroll_in.dart';

const List<LogicalKeyboardKey> _arrows = [
  LogicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowUp,
];

/// The keys of the app where the data did not open, which is another tree of
/// widgets than the one of the board.
void main() {
  testWidgets('no arrow takes the focus from a button of the screen', (
    tester,
  ) async {
    await pumpGate(tester, first: failedStartup);
    await tester.pump();
    await pressTab(tester);
    expect(hasFocus(tester, failureRestore), isTrue);

    for (final arrow in _arrows) {
      await pressAndRest(tester, arrow);
      expect(hasFocus(tester, failureRestore), isTrue, reason: '$arrow');
    }
  }, variant: onWindows);

  testWidgets('the panel scrolls by the keys, which never leave it', (
    tester,
  ) async {
    final folder = FakeBackupFolder(
      copies: [
        for (var day = 0; day < 14; day++)
          BackupCopy.madeAt(measuredMoment.subtract(Duration(days: day))),
      ],
    );
    await pumpGate(
      tester,
      first: StartupFailed(backups: folder, reason: brokenDataText),
    );
    tester.view.physicalSize = smallestWindow;
    await openFailureCopies(tester);
    // Out of the field of the bucket, which has arrows of its own.
    await clickOn(tester, backupsPart('title'));
    await tester.pumpAndSettle();
    final scroll = scrollIn(tester, backupsBox);
    expect(scroll.pixels, 0);

    await pressAndRest(tester, LogicalKeyboardKey.arrowDown);
    expect(scroll.pixels, 40);
    await pressAndRest(tester, LogicalKeyboardKey.end);
    expect(scroll.pixels, scroll.maxScrollExtent);

    for (final arrow in _arrows) {
      await pressAndRest(tester, arrow);
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        focused?.findAncestorWidgetOfExactType<BackupsPanelView>(),
        isNotNull,
        reason: '$arrow',
      );
    }
  }, variant: onWindows);
}
