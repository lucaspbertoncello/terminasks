import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/app/backup/backup_watch.dart';
import 'package:terminasks/app/logs/provider_failures.dart';
import 'package:terminasks/app/motion/asks_for_less_motion_provider.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/app/terminasks_app.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/secrets/secret_store.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/data/version/app_build_provider.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/notes/links/link_opener.dart';
import 'package:terminasks/ui/notes/links/link_opener_provider.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/window/app_window.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

/// Shows the app when its data opened, or why it did not, with a way to try
/// again.
///
/// It owns the database of the result: closes it when it leaves the screen.
class StartupGate extends StatefulWidget {
  /// Creates the gate over the result of the [first] load.
  const StartupGate({
    required this.first,
    required this.load,
    required this.now,
    required this.asksForLessMotion,
    required this.window,
    required this.report,
    required this.playSound,
    required this.openLink,
    required this.vault,
    required this.appBuild,
    super.key,
  });

  /// What came out of the load made before the first frame.
  final StartupResult first;

  /// Loads the data again. It never throws.
  final Future<StartupResult> Function() load;

  /// The clock of the app: each call gives the current moment, in local time.
  final DateTime Function() now;

  /// Whether the system asks for less motion: each call asks it again.
  final bool Function() asksForLessMotion;

  /// The window the app is in.
  final AppWindow window;

  /// Where the errors that nobody expected are told. It never throws.
  final ReportError report;

  /// Plays the sounds of the app in this computer.
  final SoundPlayer playSound;

  /// Opens the links of the notes out of the app.
  final LinkOpener openLink;

  /// The vault of passwords of the system.
  final SecretStore vault;

  /// Which app this is.
  final AppBuild appBuild;

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  late StartupResult _result = widget.first;
  int _loads = 1;
  bool _isLoading = false;

  @override
  void dispose() {
    unawaited(_release(_result));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return ProviderScope(
      // Each load gets providers of its own, over its own database.
      key: ValueKey(_loads),
      // A failure is shown, not tried again behind the back of the person.
      retry: (_, _) => null,
      observers: [ProviderFailures(widget.report)],
      overrides: [
        appWindowProvider.overrideWithValue(widget.window),
        readNowProvider.overrideWithValue(widget.now),
        reportErrorProvider.overrideWithValue(widget.report),
        asksForLessMotionProvider.overrideWithValue(widget.asksForLessMotion),
        soundPlayerProvider.overrideWithValue(widget.playSound),
        linkOpenerProvider.overrideWithValue(widget.openLink),
        secretStoreProvider.overrideWithValue(widget.vault),
        appBuildProvider.overrideWithValue(widget.appBuild),
        initialToneProvider.overrideWithValue(switch (result) {
          StartupReady(:final tone) => tone,
          StartupFailed() => Tone.dark,
        }),
        initialFontProvider.overrideWithValue(switch (result) {
          StartupReady(:final font) => font,
          StartupFailed() => AppFont.geist,
        }),
        if (result.backups case final backups?)
          backupFolderProvider.overrideWithValue(backups),
        if (result is StartupReady) ...[
          appDatabaseProvider.overrideWithValue(result.database),
          initialTodayProvider.overrideWithValue(result.today),
          initialFilterProvider.overrideWithValue(result.filter),
          initialViewProvider.overrideWithValue(result.view),
          initialAgendaSizeProvider.overrideWithValue(result.agendaSize),
          initialSoundOnProvider.overrideWithValue(result.isSoundOn),
        ],
      ],
      child: TerminasksApp(
        home: switch (result) {
          StartupReady() => BackupWatch(
            child: AppShell(
              unknownTone: result.unknownTone,
              unknownFont: result.unknownFont,
              movedCount: result.movedCount,
              rolloverFailure: result.rolloverFailure,
            ),
          ),
          // The scope keeps the keyboard here after a click outside a button.
          StartupFailed(:final location, :final reason) => FocusScope(
            child: WindowFrame(
              body: StartupFailureScreen(
                location: location,
                reason: reason,
                onRetry: _retry,
                onClose: widget.window.close,
              ),
            ),
          ),
        },
      ),
    );
  }

  Future<void> _retry() async {
    // A file in use takes two seconds to fail: a second click would open a
    // second database.
    if (_isLoading) {
      return;
    }
    _isLoading = true;
    final result = await widget.load();
    _isLoading = false;
    if (!mounted) {
      await _release(result);
      return;
    }
    setState(() {
      _result = result;
      _loads++;
    });
  }

  Future<void> _release(StartupResult result) async {
    if (result is StartupReady) {
      await result.database.close();
    }
  }
}
