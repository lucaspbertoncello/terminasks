import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/terminasks_app.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

import 'capture_pixels.dart';
import 'fake_app_window.dart';
import 'fake_settings_repository.dart';
import 'pump_bar_part.dart';
import 'pump_themed.dart';

/// Shows the whole app as it is once the data opened, ready to be captured.
///
/// The clock stands at [now], or else at [measuredMoment]. A [home] takes the
/// place of the shell.
Future<void> pumpShell(
  WidgetTester tester, {
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  DateTime? now,
  Widget home = const AppShell(),
}) async {
  useScreen(tester, physicalSize: physicalSize, pixelRatio: pixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      // As in the app: a read that fails is a failure, not a load with no end.
      retry: (_, _) => null,
      overrides: [
        appWindowProvider.overrideWithValue(FakeAppWindow()),
        initialToneProvider.overrideWithValue(tone),
        readNowProvider.overrideWithValue(() => now ?? measuredMoment),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
      child: RepaintBoundary(
        key: capturedKey,
        child: TerminasksApp(home: home),
      ),
    ),
  );
}

/// Presses and releases `c`. Returns whether the app took the key.
Future<bool> pressToneKey(WidgetTester tester) {
  return tester.sendKeyEvent(LogicalKeyboardKey.keyC, character: 'c');
}
