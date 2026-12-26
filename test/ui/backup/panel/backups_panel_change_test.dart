import 'package:flutter_test/flutter_test.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/type_key.dart';
import '../../../support/pump/waiting_backups.dart';

/// The focus goes to `trocar a chave` when it takes the place of the fields.
void main() {
  testWidgets('a key that was changed leaves the focus on `trocar a chave`', (
    tester,
  ) async {
    final panel = await WaitingBackups.pump(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));
    await typeKey(tester);

    await clickPart(tester, backupsPart('save'));
    await panel.answerAfterCheck();

    expect(panel.isIn('change'), isTrue);
  });

  testWidgets('and so does the first one', (tester) async {
    final panel = await WaitingBackups.pump(
      tester,
      drawnBackups('backupsNoKey'),
    );
    await typeKey(tester);

    await pressEnterInField(tester);
    await panel.answerAfterCheck(bucket: listed(const []));

    expect(backupsPart('secretField'), findsNothing);
    expect(panel.isIn('change'), isTrue);
  });

  testWidgets('and the one that was on its way when the panel opened again', (
    tester,
  ) async {
    final panel = await WaitingBackups.pump(
      tester,
      drawnBackups('backups').copyWith(isChecking: true),
    );

    await panel.answer();

    expect(panel.isIn('change'), isTrue);
  });

  for (final isWrong in [false, true]) {
    final name = isWrong ? 'something' : 'nothing';
    testWidgets('`cancelar` with $name wrong leaves the focus on `trocar a '
        'chave`', (tester) async {
      final panel = await WaitingBackups.pump(
        tester,
        drawnBackups(
          'backups',
        ).copyWith(keyProblem: () => isWrong ? (text: 'x', field: null) : null),
      );
      if (!isWrong) {
        await clickPart(tester, backupsPart('change'));
      }

      await clickPart(tester, backupsPart('cancel'));
      await panel.change((state) => state.copyWith(keyProblem: () => null));

      expect(backupsPart('secretField'), findsNothing);
      expect(panel.isIn('change'), isTrue);
    });
  }
}
