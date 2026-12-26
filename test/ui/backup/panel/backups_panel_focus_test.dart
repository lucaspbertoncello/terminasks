import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';

const Map<BucketKeyField, String> _names = {
  BucketKeyField.bucket: 'bucketField',
  BucketKeyField.id: 'keyIdField',
  BucketKeyField.secret: 'secretField',
};

BackupsState get _noKey => drawnBackups('backupsNoKey');

BackupsState _wrong(BackupsState state, BucketKeyField field) {
  return state.copyWith(keyProblem: () => (text: 'x', field: field));
}

/// Whether the focus is in the field [name].
bool _isIn(WidgetTester tester, String name) {
  return hasFocus(tester, backupsPart(name));
}

void main() {
  testWidgets('without a key, the focus is on the bucket', (tester) async {
    await pumpBackupsPanel(tester, _noKey);

    expect(_isIn(tester, 'bucketField'), isTrue);
  });

  testWidgets('with a key, the focus is in the box, and a Tab goes to '
      '`trocar a chave`', (tester) async {
    await pumpBackupsPanel(tester, drawnBackups('backups'));
    expect(hasFocus(tester, find.byType(PanelBox)), isTrue);

    await pressTab(tester);

    expect(_isIn(tester, 'change'), isTrue);
  });

  testWidgets('and goes there when the vault answers with the panel already '
      'open', (tester) async {
    final shown = await pumpBackupsPanel(tester, BackupsState());

    shown.state.value = BackupsState(bucket: const BucketWithoutKey());
    await tester.pumpAndSettle();

    expect(_isIn(tester, 'bucketField'), isTrue);
  });

  testWidgets('`trocar a chave` puts the focus on the first empty field', (
    tester,
  ) async {
    await pumpBackupsPanel(tester, drawnBackups('backups'));

    await clickPart(tester, backupsPart('change'));

    expect(_isIn(tester, 'keyIdField'), isTrue);
  });

  for (final MapEntry(key: field, value: name) in _names.entries) {
    testWidgets('a panel born with something wrong in the ${field.name} has '
        'the focus there', (tester) async {
      await pumpBackupsPanel(tester, _wrong(_noKey, field));

      expect(_isIn(tester, name), isTrue);
    });

    testWidgets('something wrong in the ${field.name} takes the focus there '
        'from another field', (tester) async {
      final shown = await pumpBackupsPanel(tester, _noKey);
      final other = _names.values.firstWhere((other) => other != name);
      await focusField(tester, backupsPart(other));

      shown.state.value = _wrong(shown.state.value, field);
      await tester.pumpAndSettle();

      expect(_isIn(tester, name), isTrue);
    });
  }

  testWidgets('the same thing wrong again takes the focus back to its field', (
    tester,
  ) async {
    await pumpBackupsPanel(
      tester,
      _wrong(_noKey, BucketKeyField.secret),
      isSaved: false,
    );
    await focusField(tester, backupsPart('bucketField'));

    await pressEnterInField(tester);

    expect(_isIn(tester, 'secretField'), isTrue);
  });

  testWidgets('Enter keeps the focus in its field', (tester) async {
    await pumpBackupsPanel(tester, _noKey, isSaved: false);
    await focusField(tester, backupsPart('keyIdField'));

    await pressEnterInField(tester);

    expect(_isIn(tester, 'keyIdField'), isTrue);
  });

  testWidgets('the repeats of a held Enter stop at the field', (tester) async {
    await pumpBackupsPanel(tester, _noKey);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    final isTaken = await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

    expect(isTaken, isTrue);
  });

  testWidgets('forgetting the key takes the focus to the bucket', (
    tester,
  ) async {
    final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));

    shown.state.value = shown.state.value.copyWith(
      bucket: const BucketWithoutKey(),
    );
    await tester.pumpAndSettle();

    expect(_isIn(tester, 'bucketField'), isTrue);
  });

  testWidgets('the screen reader hears the name of each field once, and only '
      'dots in the secret', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBackupsPanel(tester, _noKey);

    await writeInField(tester, 'secretField', 'abcDEF123');
    await tester.pumpAndSettle();

    expect(find.semantics.byLabel('Bucket'), findsOne);
    expect(find.semantics.byLabel('bucket'), findsNothing);
    expect(find.semantics.byLabel('Chave secreta'), findsOne);
    expect(find.semantics.byValue('•••••••••'), findsOne);
    expect(find.semantics.byValue(RegExp('abcDEF')), findsNothing);
    expect(find.semantics.byLabel(RegExp('abcDEF')), findsNothing);
    semantics.dispose();
  });

  testWidgets(
    'what is typed in the secret is in no description of the screen',
    (tester) async {
      await pumpBackupsPanel(tester, _noKey);

      await writeInField(tester, 'secretField', exampleKey.secret);
      await tester.pumpAndSettle();

      final screen = tester.binding.rootElement!;
      expect(
        screen.toStringDeep(),
        isNot(contains(exampleKey.secret)),
        reason: 'the widgets and their state',
      );
      expect(
        screen.renderObject!.toStringDeep(),
        isNot(contains(exampleKey.secret)),
        reason: 'what is painted',
      );
    },
  );
}
