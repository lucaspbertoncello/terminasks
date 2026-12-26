import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/type_key.dart';
import '../../../support/pump/waiting_backups.dart';

// Why the vault did not do what was asked: it is in no field.
const KeyProblem _ofVault = (text: 'x', field: null);

const KeyProblem _ofSecret = (text: 'y', field: BucketKeyField.secret);

/// Where the focus goes once the vault, or S3, says that something is wrong,
/// and that no answer takes it from the question of a copy.
void main() {
  for (final (way, press) in [
    (
      'a click',
      (WidgetTester tester) => clickPart(tester, backupsPart('save')),
    ),
    ('Enter in a field', pressEnterInField),
  ]) {
    testWidgets('a key that the vault did not keep leaves the focus on '
        '`guardar`, after $way', (tester) async {
      final panel = await WaitingBackups.pump(
        tester,
        drawnBackups('backupsNoKey'),
      );
      await typeKey(tester);

      await press(tester);
      await panel.answerAfterCheck(problem: _ofVault);

      expect(panel.isIn('save'), isTrue);
    });
  }

  testWidgets('after the vault, something wrong in a field still takes the '
      'focus there', (tester) async {
    final panel = await WaitingBackups.pump(
      tester,
      drawnBackups('backupsNoKey'),
    );
    await typeKey(tester);
    await clickPart(tester, backupsPart('save'));
    await panel.answerAfterCheck(problem: _ofVault);

    await clickPart(tester, backupsPart('save'));
    // What is wrong with the texts is told without asking S3.
    await panel.answer(problem: (text: 'y', field: BucketKeyField.id));

    expect(panel.isIn('keyIdField'), isTrue);
  });

  testWidgets('a key that the vault did not let go leaves the focus on '
      '`esquecer`', (tester) async {
    final panel = await WaitingBackups.pump(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));

    await clickPart(tester, backupsPart('forget'));
    await panel.answer(problem: _ofVault);

    expect(panel.isIn('forget'), isTrue);
  });

  for (final (what, asked, answer) in [
    (
      'a key that was changed',
      'save',
      (WaitingBackups panel) => panel.answerAfterCheck(),
    ),
    (
      'something wrong in a field',
      'save',
      (WaitingBackups panel) => panel.answerAfterCheck(problem: _ofSecret),
    ),
    (
      'a key that the vault did not keep',
      'save',
      (WaitingBackups panel) => panel.answerAfterCheck(problem: _ofVault),
    ),
    (
      'a key that the vault did not let go',
      'forget',
      (WaitingBackups panel) => panel.answer(problem: _ofVault),
    ),
  ]) {
    testWidgets('$what does not take the focus from the question of a copy', (
      tester,
    ) async {
      final panel = await WaitingBackups.pump(tester, drawnBackups('backups'));
      await clickPart(tester, backupsPart('change'));
      await typeKey(tester);
      await clickPart(tester, backupsPart(asked));
      await clickPart(tester, copyPart(2, 'restore'));

      await answer(panel);

      expect(hasFocus(tester, copyPart(2, 'keep')), isTrue);
    });
  }

  testWidgets('neither do the fields, when the vault answers that it has no '
      'key', (tester) async {
    final panel = await WaitingBackups.pump(
      tester,
      drawnBackups('backupsLooking'),
    );
    await clickPart(tester, copyPart(2, 'restore'));

    await panel.change(
      (state) => state.copyWith(bucket: const BucketWithoutKey()),
    );

    expect(backupsPart('bucketField'), findsOne);
    expect(hasFocus(tester, copyPart(2, 'keep')), isTrue);
  });
}
