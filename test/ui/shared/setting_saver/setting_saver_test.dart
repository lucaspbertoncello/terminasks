import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/fakes/fake_settings_repository.dart';

/// Lends the test the ref that a notifier would have.
final Provider<Ref> _refProvider = Provider((ref) => ref);

ProviderContainer _containerWith(FakeSettingsRepository settings) {
  return ProviderContainer.test(
    overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
  );
}

SettingSaver _modeSaver() {
  return SettingSaver(SettingKey.mode, failureText: 'mode not saved');
}

void main() {
  test('saves the value under its key, after the writes asked before, and says '
      'nothing', () async {
    final settings = FakeSettingsRepository();
    final container = _containerWith(settings);
    final ahead = Completer<void>();
    unawaited(container.read(writeQueueProvider).run(() => ahead.future));

    final save = _modeSaver().save(container.read(_refProvider), 'light');

    await pumpEventQueue();
    expect(settings.written, isEmpty);
    ahead.complete();
    await save;
    expect(settings.written, [(SettingKey.mode, 'light')]);
    expect(container.read(statusMessageProvider), isNull);
  });

  test('says its text, as a failure, when it cannot save', () async {
    final container = _containerWith(
      FakeSettingsRepository(failure: Exception('disk full')),
    );

    await _modeSaver().save(container.read(_refProvider), 'light');

    final message = container.read(statusMessageProvider);
    expect(message?.text, 'mode not saved');
    expect(message?.kind, StatusMessageKind.failure);
  });

  for (final (failingWrite, text) in [(1, null), (2, 'mode not saved')]) {
    test('of two saves in a row, with save $failingWrite failing, says '
        '$text', () async {
      final container = _containerWith(
        FakeSettingsRepository(
          failure: Exception('disk full'),
          failingWrite: failingWrite,
        ),
      );
      final ref = container.read(_refProvider);
      final saver = _modeSaver();

      await Future.wait([saver.save(ref, 'light'), saver.save(ref, 'dark')]);

      expect(container.read(statusMessageProvider)?.text, text);
    });
  }

  test('a newer save of another preference does not hide the '
      'failure', () async {
    final container = _containerWith(
      FakeSettingsRepository(failure: Exception('disk full'), failingWrite: 1),
    );
    final ref = container.read(_refProvider);
    final filterSaver = SettingSaver(
      SettingKey.boardFilter,
      failureText: 'filter not saved',
    );

    await Future.wait([
      _modeSaver().save(ref, 'light'),
      filterSaver.save(ref, '{}'),
    ]);

    expect(container.read(statusMessageProvider)?.text, 'mode not saved');
  });

  test('lets a programming mistake show', () async {
    final container = _containerWith(
      FakeSettingsRepository(failure: StateError('closed')),
    );

    await expectLater(
      _modeSaver().save(container.read(_refProvider), 'light'),
      throwsStateError,
    );
  });
}
