import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/motion/asks_for_less_motion_provider.dart';
import 'package:terminasks/app/terminasks_app.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/heatmap/initial_heat_choice_provider.dart';
import 'package:terminasks/ui/notes/links/link_opener_provider.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

import '../backup/fake_backups.dart';
import '../database/screen_connection.dart';
import '../fakes/fake_app_window.dart';
import '../fakes/fake_link_opener.dart';
import '../fakes/fake_settings_repository.dart';
import '../oracle/measured_moment.dart';
import '../pixels/capture_pixels.dart';
import '../sound/play_nothing.dart';
import 'pump_themed.dart';

/// Shows the whole app as it is once the data opened, ready to be captured, in
/// the returned window. The board is still loading.
///
/// The clock stands at [measuredMoment] unless [readNow] says otherwise, and
/// the [database] is a new one when it is not given. A [home] takes the place
/// of the shell. The system does not ask for less motion, whatever the computer
/// says, unless [asksForLessMotion] does. The sounds go to [playSound], which is
/// silent by default, unless [isSoundOn] is false. No link leaves the app: they
/// go to [fakeLinkOpenerProvider]. Who asks for a [font] other than Geist Mono
/// loads it first, with `loadAppFonts`. The copies of the data are the ones of
/// [backups], by default with none due and no key.
Future<FakeAppWindow> pumpShell(
  WidgetTester tester, {
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  Widget home = const AppShell(),
  DateTime Function()? readNow,
  AppDatabase? database,
  BoardFilter filter = BoardFilter.empty,
  HeatChoice heatChoice = const HeatChoice(),
  bool Function()? asksForLessMotion,
  SoundPlayer playSound = playNothing,
  bool isSoundOn = true,
  FakeBackups? backups,
  List<Override> overrides = const [],
}) async {
  final now = readNow ?? () => measuredMoment;
  final data = database ?? AppDatabase(screenConnection(), now: now);
  addTearDown(data.close);
  final window = FakeAppWindow();
  useScreen(tester, physicalSize: physicalSize, pixelRatio: pixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      // As in the app: a read that fails is a failure, not a load with no end.
      retry: (_, _) => null,
      overrides: [
        appWindowProvider.overrideWithValue(window),
        appDatabaseProvider.overrideWithValue(data),
        initialToneProvider.overrideWithValue(tone),
        initialFontProvider.overrideWithValue(font),
        initialTodayProvider.overrideWithValue(Day.of(now())),
        initialFilterProvider.overrideWithValue(filter),
        initialHeatChoiceProvider.overrideWithValue(heatChoice),
        readNowProvider.overrideWithValue(now),
        asksForLessMotionProvider.overrideWithValue(
          asksForLessMotion ?? () => false,
        ),
        soundPlayerProvider.overrideWithValue(playSound),
        linkOpenerProvider.overrideWith(
          (ref) => ref.watch(fakeLinkOpenerProvider).open,
        ),
        initialSoundOnProvider.overrideWithValue(isSoundOn),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        ...(backups ?? FakeBackups()).overrides,
        ...overrides,
      ],
      child: RepaintBoundary(
        key: capturedKey,
        child: TerminasksApp(home: home),
      ),
    ),
  );
  return window;
}
