import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../input/has_focus.dart';
import 'pump_backups_panel.dart';

/// The panel of the copies whose `guardar` and `esquecer` wait for the test to
/// answer, as the vault and S3 do.
final class WaitingBackups {
  WaitingBackups._(this._tester);

  /// Shows the panel of [state].
  static Future<WaitingBackups> pump(
    WidgetTester tester,
    BackupsState state,
  ) async {
    final waiting = WaitingBackups._(tester);
    final shown = await pumpBackupsPanel(
      tester,
      state,
      save: ({required bucket, required id, required secret}) =>
          waiting._answer.future,
      forget: () => waiting._answer.future,
    );
    waiting._state = shown.state;
    return waiting;
  }

  final WidgetTester _tester;
  late final ValueNotifier<BackupsState> _state;
  Completer<bool> _answer = Completer();

  /// Tells the panel that the key is on its way, and then how it ended.
  Future<void> answerAfterCheck({
    BucketStatus? bucket,
    KeyProblem? problem,
  }) async {
    await change((state) => state.copyWith(isChecking: true));
    await answer(bucket: bucket, problem: problem);
  }

  /// Tells the panel how what was asked ended.
  Future<void> answer({BucketStatus? bucket, KeyProblem? problem}) async {
    _state.value = _state.value.copyWith(
      bucket: bucket,
      isChecking: false,
      keyProblem: () => problem,
    );
    _answer.complete(problem == null);
    _answer = Completer();
    await _tester.pumpAndSettle();
  }

  /// Shows the panel of another state.
  Future<void> change(BackupsState Function(BackupsState state) next) async {
    _state.value = next(_state.value);
    await _tester.pumpAndSettle();
  }

  /// Whether the focus is in the part [name] of the panel.
  bool isIn(String name) => hasFocus(_tester, backupsPart(name));
}
