import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/database/oracle_store_rows.dart';
import '../../../support/oracle/oracle_saves.dart';
import '../../../support/routines/water_category.dart';

/// Asks [actions] for what [save] asked of today's app.
Future<WriteFailure?> _ask(RoutineActions actions, OracleSave save) {
  final OracleSave(:open, :draft, :weekdays) = save;
  return switch ((save.action, open?.id, weekdays)) {
    (OracleSaveAction.create, _, final days?) => actions.create(draft, days),
    (OracleSaveAction.repeat, final id?, final days?) => actions.repeat(
      id,
      draft,
      days,
    ),
    (OracleSaveAction.all, final id?, _) => actions.saveAll(
      id,
      draft,
      weekdays,
    ),
    (OracleSaveAction.onlyThisDay, final id?, _) => actions.saveOnlyThisDay(
      id,
      draft,
    ),
    (OracleSaveAction.stop, final id?, _) => actions.stop(id),
    _ => throw ArgumentError.value(save.name, 'save', 'is not of a routine'),
  };
}

void main() {
  for (final action in [
    OracleSaveAction.create,
    OracleSaveAction.repeat,
    OracleSaveAction.all,
    OracleSaveAction.onlyThisDay,
    OracleSaveAction.stop,
  ]) {
    group('${action.name} saves and tells what today app does:', () {
      for (final save in oracleSaves(action)) {
        test(save.name, () async {
          final scene = await ActionsScene.of(
            const [],
            categories: [waterCategory],
            overrides: [newIdProvider.overrideWithValue(() => oracleNewId)],
          );
          await saveOracleStore(scene.database, save.before);
          await boardLoaded(scene.container);

          expect(await _ask(scene.routineActions, save), isNull);

          expect(await readParts(scene.database), save.after.parts);
          expect(
            await oracleTasksOf(scene.database),
            unorderedEquals(save.after.tasks),
          );
          final isToast = save.place == OracleNoticePlace.toast;
          expect(scene.toasts, [if (isToast) save.notice]);
          expect(scene.message?.text, isToast ? null : save.notice);
          expect(
            scene.message?.kind,
            isToast ? null : StatusMessageKind.success,
          );
          expect(scene.announced, [save.notice]);
          expect(scene.container.read(dayPulseProvider), isNull);
        });
      }
    });
  }
}
