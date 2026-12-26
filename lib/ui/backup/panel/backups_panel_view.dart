import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/panel/backups_panel.dart';
import 'package:terminasks/ui/board/layer/layer_frame.dart';
import 'package:terminasks/ui/clock/now_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The panel of the copies over what is on the screen, with the ones of this
/// computer and of the bucket.
///
/// It reads nothing that needs the database: it also opens when the data do
/// not.
class BackupsPanelView extends ConsumerStatefulWidget {
  /// Creates the panel.
  const BackupsPanelView({required this.onClose, super.key});

  /// Asks to close it.
  final VoidCallback onClose;

  @override
  ConsumerState<BackupsPanelView> createState() => _BackupsPanelViewState();
}

/// What is asked here is heard when it ends, and only here: a panel that closed
/// meanwhile says nothing, and neither does the next one.
class _BackupsPanelViewState extends ConsumerState<BackupsPanelView> {
  // How many times the key was saved or forgotten, and which one was the last
  // `esquecer`: what was asked before another thing does not say that it went
  // wrong.
  int _asked = 0;
  int _lastForget = 0;

  BackupsNotifier get _backups => ref.read(backupsProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Looking changes the state at once, which nobody may do while it builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_backups.look());
      }
    });
  }

  void _play(AppSound sound) => ref.read(playSoundProvider)(sound);

  /// Closes the panel. What was wrong with the key goes with it, unless the
  /// person did not see it yet: a key on its way goes on.
  void _close() {
    _backups.dropKeyProblem();
    widget.onClose();
  }

  Future<bool> _save({
    required String bucket,
    required String id,
    required String secret,
  }) async {
    if (ref.read(backupsProvider).isChecking) {
      return false;
    }
    final asked = ++_asked;
    final isSaved = await _backups.saveKey(
      bucket: bucket,
      id: id,
      secret: secret,
    );
    if (mounted) {
      if (isSaved) {
        _play(AppSound.save);
      } else {
        _tellKeyProblem(asked);
      }
    }
    return isSaved;
  }

  Future<bool> _forget() async {
    final asked = _lastForget = ++_asked;
    final isForgotten = await _backups.forgetKey();
    if (mounted) {
      if (!isForgotten) {
        _tellKeyProblem(asked);
      } else if (asked == _lastForget) {
        _play(AppSound.delete);
      }
    }
    return isForgotten;
  }

  void _tellKeyProblem(int asked) {
    if (asked == _asked) {
      _tellProblem(ref.read(backupsProvider).keyProblem?.text);
    }
  }

  /// Tells that something went wrong, if it did. Why is written in the panel,
  /// which the screen reader does not say by itself.
  void _tellProblem(String? why) {
    if (why != null) {
      _play(AppSound.error);
      ref.read(announceProvider)(why);
    }
  }

  void _giveUp() {
    _backups.dropKeyProblem();
    _play(AppSound.close);
  }

  /// Puts [copy] in the place of the data, unless this panel closes before.
  Future<void> _restore(BackupCopy copy) async {
    await _backups.restore(copy, isWanted: () => mounted);
    if (mounted) {
      _tellProblem(ref.read(backupsProvider).copyProblem?.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayerFrame(
      arrival: TerminalTheme.of(context).motion.helpIn,
      way: LayerFrame.panelWay,
      onClose: _close,
      onKey: (_) => KeyEventResult.ignored,
      child: BackupsPanel(
        state: ref.watch(backupsProvider),
        today: ref.watch(nowProvider.select(Day.of)),
        onSave: _save,
        onGiveUp: _giveUp,
        onForget: _forget,
        onAsk: () => _play(AppSound.open),
        onKeep: () => _play(AppSound.close),
        onRestore: (copy) => unawaited(_restore(copy)),
      ),
    );
  }
}
