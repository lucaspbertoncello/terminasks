import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

import '../../../support/backup/example_key.dart';
import '../../../support/backup/vault_with.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_backups_view.dart';
import '../../../support/pump/pump_categories_panel.dart';

/// Goes with Tab from the last field to `guardar`, through `esquecer`, and
/// presses Enter there.
Future<void> _saveByKeyboard(WidgetTester tester) async {
  for (final name in ['forget', 'cancel', 'save']) {
    await pressTab(tester);
    expect(hasFocus(tester, backupsPart(name)), isTrue, reason: name);
  }
  await _pressEnter(tester);
}

Future<void> _pressEnter(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

/// `guardar` from the keyboard, which answers to nothing while the key is
/// checked.
void main() {
  testWidgets('another Enter while the key is checked does nothing, and the '
      'old one stays in the vault', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    final held = scene.backups.answers.heldList = Completer();
    await _saveByKeyboard(tester);
    expect(scene.state.isChecking, isTrue);
    expect(hasFocus(tester, backupsPart('forget')), isFalse);

    await _pressEnter(tester);
    expect(scene.state.isChecking, isTrue);
    expect(await keyIn(scene.backups.vault), exampleKey);

    held.complete();
    await tester.pumpAndSettle();
    expect(hasFocus(tester, backupsPart('change')), isTrue);
  });

  testWidgets('a Tab while it is checked goes on from there', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    scene.backups.answers.heldList = Completer();
    // No `restaurar` answers meanwhile, and the question that is open does.
    await clickPart(tester, copyPart(0, 'restore'));
    await focusField(tester, backupsPart('secretField'));
    await _saveByKeyboard(tester);

    await pressTab(tester);

    expect(hasFocus(tester, copyPart(0, 'confirm')), isTrue);
  });

  testWidgets('a key that the vault did not keep brings the focus back to '
      '`guardar`, which answers again', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    scene.backups.vault.failure = const SecretStoreFailure(
      SecretStoreProblem.refused,
    );
    await _saveByKeyboard(tester);
    expect(hasFocus(tester, backupsPart('save')), isTrue);

    scene.backups.vault.failure = null;
    await _pressEnter(tester);

    expect(scene.state.keyProblem, isNull);
    expect(hasFocus(tester, backupsPart('change')), isTrue);
  });
}
