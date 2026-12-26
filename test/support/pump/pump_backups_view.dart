import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/panel/backups_panel_view.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';

import '../backup/day_copies.dart';
import '../backup/fake_backups.dart';
import '../input/field_gestures.dart';
import '../oracle/measured_moment.dart';
import '../sound/recorded_sounds.dart';
import 'pump_backups_panel.dart';
import 'pump_layers.dart';
import 'pump_panel.dart';
import 'type_key.dart';

/// The panel of the copies with its providers and no database, as over the
/// screen of the data that did not open.
final class BackupsViewScene {
  BackupsViewScene._(this._tester, this.backups);

  /// Shows the panel over [backups], as it opens at [now].
  static Future<BackupsViewScene> pump(
    WidgetTester tester,
    FakeBackups backups, {
    DateTime Function()? now,
  }) async {
    final scene = BackupsViewScene._(tester, backups);
    addTearDown(scene._isOpen.dispose);
    await pumpPanel(
      tester,
      ProviderScope(
        overrides: [
          readNowProvider.overrideWithValue(now ?? () => measuredMoment),
          initialToneProvider.overrideWithValue(Tone.dark),
          initialFontProvider.overrideWithValue(AppFont.geist),
          soundPlayerProvider.overrideWithValue(scene.sounds.play),
          ...backups.overrides,
        ],
        child: ValueListenableBuilder(
          valueListenable: scene._isOpen,
          builder: (_, isOpen, _) => isOpen
              ? BackupsPanelView(onClose: () => scene._isOpen.value = false)
              : const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return scene;
  }

  /// Shows it with the key in the vault. The copy of the line 1 is only in the
  /// bucket.
  static Future<BackupsViewScene> pumpWithKey(WidgetTester tester) async {
    return pump(
      tester,
      await FakeBackups.withKey(inBucket: [copyOfToday, copyOfYesterday]),
    );
  }

  /// The same, with a key typed in the fields.
  static Future<BackupsViewScene> pumpTyped(WidgetTester tester) async {
    final scene = await pumpWithKey(tester);
    await clickPart(tester, backupsPart('change'));
    await typeKey(tester);
    return scene;
  }

  final WidgetTester _tester;
  final ValueNotifier<bool> _isOpen = ValueNotifier(true);

  /// What the copies need of what is outside of the app.
  final FakeBackups backups;

  /// What the panel asked to be heard.
  final RecordedSounds sounds = RecordedSounds();

  /// Whether the panel is on the screen.
  bool get isOpen => backupsBox.evaluate().isNotEmpty;

  /// What the app knows about the copies.
  BackupsState get state => _tester.container().read(backupsProvider);

  /// Closes the panel with a click on the ground.
  Future<void> close() async {
    await _tester.tapAt(besideTheBox);
    await _tester.pumpAndSettle();
  }

  /// Opens the panel again.
  Future<void> open() async {
    _isOpen.value = true;
    await _tester.pumpAndSettle();
  }

  /// Clicks [part], and forgets what was heard until then.
  Future<void> clickAfresh(Finder part) async {
    sounds.clear();
    await clickPart(_tester, part);
  }
}
