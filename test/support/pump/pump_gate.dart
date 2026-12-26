import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_gate.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/secrets/secret_store.dart';
import 'package:terminasks/data/version/read_latest_version_provider.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/notes/links/link_opener.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../database/screen_connection.dart';
import '../fakes/fake_app_window.dart';
import '../fakes/fake_backup_folder.dart';
import '../fakes/fake_link_opener.dart';
import '../fakes/fake_secret_store.dart';
import '../fakes/recorded_errors.dart';
import '../oracle/measured_moment.dart';
import '../sound/play_nothing.dart';
import 'pump_themed.dart';

/// What comes out of data that another program holds, in
/// `here/terminasks.sqlite`.
StartupFailed get failedStartup => StartupFailed(
  backups: FakeBackupFolder(),
  reason: 'outro programa está usando o arquivo',
);

/// Shows the gate over the result of the [first] load, in the returned window.
///
/// The clock stands at [measuredMoment], unless [now] gives another one. The
/// system does not ask for less motion, whatever the computer says, unless
/// [asksForLessMotion] does. What the app reports goes to [errors], when they
/// are given. The sounds go to [playSound], which is silent by default, and the
/// links to [openLink], which opens nothing by default. The [vault] is empty
/// when it is not given: with no key, nothing asks for the network. The question
/// about the last version goes to [readLatestVersion], which by default answers
/// that there is none.
Future<FakeAppWindow> pumpGate(
  WidgetTester tester, {
  required StartupResult first,
  Future<StartupResult> Function()? load,
  DateTime Function()? now,
  bool Function()? asksForLessMotion,
  RecordedErrors? errors,
  SoundPlayer playSound = playNothing,
  LinkOpener? openLink,
  SecretStore? vault,
  AppBuild appBuild = const AppBuild.test(),
  ReadLatestVersion? readLatestVersion,
}) async {
  useScreen(tester);
  final window = FakeAppWindow();
  await tester.pumpWidget(
    StartupGate(
      first: first,
      load: load ?? () => throw StateError('Nobody asked to load again.'),
      now: now ?? () => measuredMoment,
      asksForLessMotion: asksForLessMotion ?? () => false,
      window: window,
      report: (errors ?? RecordedErrors()).report,
      playSound: playSound,
      openLink: openLink ?? FakeLinkOpener().open,
      vault: vault ?? FakeSecretStore(),
      appBuild: appBuild,
      readLatestVersion: readLatestVersion ?? () async => null,
    ),
  );
  return window;
}

/// What comes out of data that opened, by default in a [WatchedDatabase], on
/// the day of [measuredMoment] and with the copy of that day already made.
StartupReady readyStartup({
  AppDatabase? database,
  BackupFolder? backups,
  Tone tone = Tone.dark,
  String? unknownTone,
  AppFont font = AppFont.geist,
  String? unknownFont,
  Day? today,
  BoardFilter filter = BoardFilter.empty,
  AppView view = AppView.board,
  AgendaSize agendaSize = AgendaSize.standard,
  HeatChoice heatChoice = const HeatChoice(),
  bool isSoundOn = true,
  int movedCount = 0,
  WriteFailure? rolloverFailure,
  bool hasLostData = false,
  bool hasEndedSwap = false,
}) {
  return StartupReady(
    database: database ?? WatchedDatabase(),
    backups: backups ?? FakeBackupFolder(),
    tone: tone,
    unknownTone: unknownTone,
    font: font,
    unknownFont: unknownFont,
    today: today ?? Day.of(measuredMoment),
    filter: filter,
    view: view,
    agendaSize: agendaSize,
    heatChoice: heatChoice,
    isSoundOn: isSoundOn,
    movedCount: movedCount,
    rolloverFailure: rolloverFailure,
    hasLostData: hasLostData,
    hasEndedSwap: hasEndedSwap,
  );
}

/// A database in memory that counts how many times it was closed.
final class WatchedDatabase extends AppDatabase {
  /// Creates an empty database.
  WatchedDatabase() : super(screenConnection());

  /// How many times it was closed.
  int closes = 0;

  @override
  Future<void> close() {
    closes++;
    return super.close();
  }
}
