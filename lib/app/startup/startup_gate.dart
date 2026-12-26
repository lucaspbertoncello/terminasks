import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/app/backup/backup_watch.dart';
import 'package:terminasks/app/logs/provider_failures.dart';
import 'package:terminasks/app/motion/asks_for_less_motion_provider.dart';
import 'package:terminasks/app/startup/startup_failure_view.dart';
import 'package:terminasks/app/startup/startup_news.dart';
import 'package:terminasks/app/startup/startup_overrides.dart';
import 'package:terminasks/app/startup/startup_restore.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/app/terminasks_app.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/secrets/secret_store.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/data/version/app_build_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/ui/backup/restore_backup_provider.dart';
import 'package:terminasks/ui/notes/links/link_opener.dart';
import 'package:terminasks/ui/notes/links/link_opener_provider.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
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

  /// The last copy that was asked to take the place of the data.
  StartupRestore? _restored;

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
        restoreBackupProvider.overrideWithValue(_restore),
        ...startupOverrides(result),
      ],
      child: TerminasksApp(
        home: switch (result) {
          StartupReady() => BackupWatch(
            child: AppShell(
              unknownTone: result.look.unknownTone,
              unknownFont: result.look.unknownFont,
              movedCount: result.movedCount,
              rolloverFailure: result.rolloverFailure,
              news: startupNews(result, restored: _restored),
            ),
          ),
          StartupSwapping() => const WindowFrame(body: SizedBox.expand()),
          StartupFailed() => StartupFailureView(
            failure: result,
            isLoading: _isLoading,
            onRetry: _retry,
            onClose: widget.window.close,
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
    setState(() => _isLoading = true);
    await _loadAgain();
  }

  Future<void> _restore(
    BackupCopy copy, {
    required Tone tone,
    required AppFont font,
  }) async {
    final before = _result;
    final backups = before.backups;
    if (_isLoading || backups == null) {
      return;
    }
    _isLoading = true;
    final restore = _restored = StartupRestore(copy);
    _show(StartupSwapping(tone: tone, font: font));
    // Every provider leaves with this frame. Until then the database is theirs.
    await WidgetsBinding.instance.endOfFrame;
    await restore.swap(
      backups,
      close: () => _release(before),
      moment: widget.now(),
      report: widget.report,
    );
    await _loadAgain();
  }

  Future<void> _loadAgain() async {
    final loaded = await widget.load();
    _isLoading = false;
    if (!mounted) {
      await _release(loaded);
      return;
    }
    _show(_restored?.shownOf(loaded) ?? loaded);
  }

  void _show(StartupResult result) {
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
