import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/shared/setting_saver/setting_saver.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// The font of the app now.
final NotifierProvider<FontNotifier, AppFont> fontProvider = NotifierProvider(
  FontNotifier.new,
);

/// Changes the font and remembers it.
class FontNotifier extends Notifier<AppFont> {
  final SettingSaver _saver = SettingSaver(
    SettingKey.font,
    failureText: 'não consegui salvar a fonte',
  );

  @override
  AppFont build() => ref.watch(initialFontProvider);

  /// Writes everything in [font], says so and saves the choice, also when it is
  /// the one already in use.
  ///
  /// It changes at once. When the choice cannot be saved, it stays until the
  /// app closes and the status bar says so.
  Future<void> use(AppFont font) async {
    state = font;
    ref.read(playSoundProvider)(AppSound.tick);
    ref
        .read(statusMessageProvider.notifier)
        .show(
          'fonte: ${font.label.toLowerCase()}',
          kind: StatusMessageKind.success,
          duration: choiceNotice,
        );
    await _saver.save(ref, font.code);
  }
}
