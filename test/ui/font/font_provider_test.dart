import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/font/font_provider.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/recorded_sounds.dart';

typedef _Scene = ({
  ProviderContainer container,
  FakeSettingsRepository settings,
  RecordedSounds sounds,
});

/// The providers of an app that opened in [font], whose saves are the ones of
/// [settings].
_Scene _scene({
  AppFont font = AppFont.geist,
  FakeSettingsRepository? settings,
}) {
  final repository = settings ?? FakeSettingsRepository();
  final sounds = RecordedSounds();
  final container = ProviderContainer.test(
    overrides: [
      initialFontProvider.overrideWithValue(font),
      settingsRepositoryProvider.overrideWithValue(repository),
      soundPlayerProvider.overrideWithValue(sounds.play),
    ],
  );
  return (container: container, settings: repository, sounds: sounds);
}

void main() {
  test('starts in the saved font', () {
    final (:container, settings: _, sounds: _) = _scene(font: AppFont.plex);

    expect(container.read(fontProvider), AppFont.plex);
  });

  test('a chosen font is the one of the app, and is heard and saved by its '
      'code', () async {
    final (:container, :settings, :sounds) = _scene();

    await container.read(fontProvider.notifier).use(AppFont.jetbrains);

    expect(container.read(fontProvider), AppFont.jetbrains);
    expect(sounds.asked, [AppSound.tick]);
    expect(settings.written, [(SettingKey.font, 'jetbrains')]);
  });

  testWidgets('says the name of the font in small letters for 1,6 s, as a '
      'success', (tester) async {
    final (:container, settings: _, sounds: _) = _scene();

    for (final (font, text) in [
      (AppFont.jetbrains, 'fonte: jetbrains mono'),
      (AppFont.plex, 'fonte: ibm plex mono'),
    ]) {
      await container.read(fontProvider.notifier).use(font);

      final message = container.read(statusMessageProvider);
      expect(message?.text, text);
      expect(message?.kind, StatusMessageKind.success);
      await tester.pump(const Duration(milliseconds: 1599));
      expect(container.read(statusMessageProvider), isNotNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(container.read(statusMessageProvider), isNull);
    }
  });

  test('the font already in use is said, heard and saved too', () async {
    final (:container, :settings, :sounds) = _scene(font: AppFont.fira);

    await container.read(fontProvider.notifier).use(AppFont.fira);

    expect(container.read(fontProvider), AppFont.fira);
    expect(container.read(statusMessageProvider)?.text, 'fonte: fira code');
    expect(sounds.asked, [AppSound.tick]);
    expect(settings.written, [(SettingKey.font, 'fira')]);
  });

  test('it changes, is heard and is said before the writing ends', () async {
    final gate = Completer<void>();
    final (:container, :settings, :sounds) = _scene(
      settings: FakeSettingsRepository(gate: gate),
    );

    final use = container.read(fontProvider.notifier).use(AppFont.space);

    expect(container.read(fontProvider), AppFont.space);
    expect(sounds.asked, [AppSound.tick]);
    expect(container.read(statusMessageProvider)?.text, 'fonte: space mono');
    expect(settings.written, isEmpty);
    gate.complete();
    await use;
    expect(settings.written, [(SettingKey.font, 'space')]);
  });

  test('a font that cannot be saved stays, and the status bar says '
      'so', () async {
    final (:container, settings: _, sounds: _) = _scene(
      settings: FakeSettingsRepository(failure: Exception('disk full')),
    );

    await container.read(fontProvider.notifier).use(AppFont.martian);

    expect(container.read(fontProvider), AppFont.martian);
    final message = container.read(statusMessageProvider);
    expect(message?.text, 'não consegui salvar a fonte');
    expect(message?.kind, StatusMessageKind.failure);
  });
}
