import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/terminasks_app.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

import '../fakes/fake_app_window.dart';
import '../fakes/fake_settings_repository.dart';
import '../oracle/measured_moment.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// Shows the whole app as it is once the data opened, ready to be captured.
///
/// The clock stands at [measuredMoment]. A [home] takes the place of the shell.
Future<void> pumpShell(
  WidgetTester tester, {
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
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
        initialTodayProvider.overrideWithValue(Day.of(measuredMoment)),
        initialFilterProvider.overrideWithValue(BoardFilter.empty),
        readNowProvider.overrideWithValue(() => measuredMoment),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
      child: RepaintBoundary(
        key: capturedKey,
        child: TerminasksApp(home: home),
      ),
    ),
  );
}
