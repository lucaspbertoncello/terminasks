import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/database/board_container.dart';
import '../../support/fakes/fake_settings_repository.dart';
import '../../support/pump/pump_until_done.dart';

const Duration _instant = Duration(milliseconds: 1);
const String _notSaved = 'não consegui salvar a visão';

Future<ProviderContainer> _containerWith(
  WidgetTester tester,
  FakeSettingsRepository settings,
) {
  return pumpUntilDone(
    tester,
    () => boardContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
    ),
  );
}

/// Expects [text] to be said now, as a [kind], and for [time] in all.
Future<void> _expectSaid(
  WidgetTester tester,
  ProviderContainer container,
  String text, {
  required StatusMessageKind kind,
  required Duration time,
}) async {
  expect(container.read(statusMessageProvider)?.text, text);
  expect(container.read(statusMessageProvider)?.kind, kind);
  await tester.pump(time - _instant);
  expect(container.read(statusMessageProvider)?.text, text);
  await tester.pump(_instant);
  expect(container.read(statusMessageProvider), isNull);
}

void main() {
  testWidgets('says the new view for 1,4 s, as a success', (tester) async {
    final container = await _containerWith(tester, FakeSettingsRepository());

    for (final (view, text) in [
      (AppView.agenda, 'ver: agenda'),
      (AppView.heatmap, 'ver: heatmap'),
      (AppView.board, 'ver: status'),
    ]) {
      container.read(viewActionsProvider).show(view);

      await _expectSaid(
        tester,
        container,
        text,
        kind: StatusMessageKind.success,
        time: const Duration(milliseconds: 1400),
      );
    }
  });

  testWidgets('a view that cannot be saved stays, and that is said for 2,6 s, '
      'as a failure', (tester) async {
    final container = await _containerWith(
      tester,
      FakeSettingsRepository(failure: Exception('disk full')),
    );

    container.read(viewActionsProvider).show(AppView.agenda);
    await tester.pump(Duration.zero);

    expect(container.read(viewProvider), AppView.agenda);
    await _expectSaid(
      tester,
      container,
      _notSaved,
      kind: StatusMessageKind.failure,
      time: const Duration(milliseconds: 2600),
    );
  });

  for (final (failingWrite, text) in [(1, 'ver: status'), (2, _notSaved)]) {
    testWidgets('of two changes in a row, with save $failingWrite failing, the '
        'last word is "$text"', (tester) async {
      final container = await _containerWith(
        tester,
        FakeSettingsRepository(
          failure: Exception('disk full'),
          failingWrite: failingWrite,
        ),
      );

      container.read(viewActionsProvider)
        ..show(AppView.agenda)
        ..show(AppView.board);
      await tester.pump(Duration.zero);

      expect(container.read(statusMessageProvider)?.text, text);
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
