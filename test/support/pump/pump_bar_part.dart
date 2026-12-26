import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/notes_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../fakes/fake_settings_repository.dart';
import '../oracle/measured_moment.dart';
import 'pump_themed.dart';

void _nothing() {}

/// The button of the notes of a bar where nothing is asked of it: the panel is
/// closed, and there are notes.
const NotesButton stillNotesButton = NotesButton(
  isOpen: false,
  hasNotes: true,
  onPressed: _nothing,
);

/// Shows [child], a part of the status bar, with the providers it needs and,
/// as in the app, a theme that follows the tone.
///
/// The clock stands at [measuredMoment] unless [readNow] says otherwise.
/// Returns the providers behind the screen.
Future<ProviderContainer> pumpBarPart(
  WidgetTester tester,
  Widget child, {
  Tone tone = Tone.dark,
  double pixelRatio = 1,
  bool isMotionReduced = false,
  DateTime Function()? readNow,
  SettingsRepository? settings,
}) async {
  await pumpThemed(
    tester,
    ProviderScope(
      overrides: [
        initialToneProvider.overrideWithValue(tone),
        readNowProvider.overrideWithValue(readNow ?? () => measuredMoment),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
      ],
      child: Consumer(
        builder: (_, ref, _) => TerminalTheme(
          data: TerminalThemeData(
            tone: ref.watch(toneProvider),
            font: AppFont.geist,
            pixelRatio: pixelRatio,
            isMotionReduced: isMotionReduced,
          ),
          child: child,
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
  return tester.container();
}
