import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/app/links/open_with_system.dart';
import 'package:terminasks/app/logs/report_errors.dart';
import 'package:terminasks/app/menu/mac_menu.dart';
import 'package:terminasks/app/motion/asks_for_less_motion.dart';
import 'package:terminasks/app/secrets/system_secret_store.dart';
import 'package:terminasks/app/sound/start_sound_player.dart';
import 'package:terminasks/app/startup/load_startup.dart';
import 'package:terminasks/app/startup/startup_gate.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/app/window/window_manager_app_window.dart';
import 'package:terminasks/data/database/app_database_file.dart';
import 'package:terminasks/data/logs/error_log.dart';
import 'package:terminasks/data/secrets/secret_store.dart';
import 'package:terminasks/data/version/read_latest_version.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/domain/version/published_version.dart';
import 'package:terminasks/ui/window/app_window.dart';

/// The clock of the computer. Only the sounds of Windows read it on their own
/// too, to tell how late each one is.
const DateTime Function() _now = DateTime.now;

/// Which app this is, by the version that Flutter gave to the build.
final AppBuild _build = AppBuild.named(appBuildName);

/// The file of the errors, in the folder of the data.
final ErrorLog _log = ErrorLog(
  folder: () => _databaseFile().parent,
  version: _build.version?.toString() ?? 'teste',
  now: _now,
);

/// Where the key of the bucket of the copies is.
final SecretStore _vault = systemSecretStore(
  operatingSystem: Platform.operatingSystem,
  name: _build.dataName,
);

/// Opens the window and the data, and only then draws: the first frame is
/// already in the saved tone.
///
/// An error that nobody handles, such as a window that refuses to close, goes to
/// the log and is left to Flutter, which writes it to the console and keeps the
/// app open.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  listenToMacMenu();
  // Before the window: one that does not open leaves a trace too.
  reportErrorsTo(_log);
  final window = await _openWindow();
  final first = await _load();
  final playSound = startSoundPlayer(
    operatingSystem: Platform.operatingSystem,
    executable: Platform.resolvedExecutable,
  );
  // The gate makes a ProviderScope for each load. One out here would silence
  // the warning and break the app: the providers would not see the database.
  // ignore: riverpod_lint/missing_provider_scope
  runApp(
    StartupGate(
      first: first,
      load: _load,
      now: _now,
      asksForLessMotion: asksForLessMotion,
      window: window,
      report: _log.write,
      playSound: playSound,
      openLink: openWithSystem,
      vault: _vault,
      appBuild: _build,
      readLatestVersion: () =>
          readLatestVersion(Uri.parse(latestVersionAddress)),
    ),
  );
}

/// Opens the window, or ends the app: there is nowhere else to show a failure,
/// and a process with no window would keep the next one from opening.
Future<AppWindow> _openWindow() async {
  try {
    return await WindowManagerAppWindow.open();
  } on Object catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'terminasks',
        context: ErrorDescription('while opening the window'),
      ),
    );
    exit(1);
  }
}

Future<StartupResult> _load() {
  return loadStartup(
    databaseFile: _databaseFile,
    now: _now,
    report: _log.write,
  );
}

/// Throws when the system does not say where its folder is.
File _databaseFile() {
  return appDatabaseFile(
    operatingSystem: Platform.operatingSystem,
    environment: Platform.environment,
    folderName: _build.dataName,
  );
}
