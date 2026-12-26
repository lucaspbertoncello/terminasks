import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/listed_backup.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/panel/backup_list.dart';
import 'package:terminasks/ui/backup/panel/backups_focus.dart';
import 'package:terminasks/ui/backup/panel/backups_key_section.dart';
import 'package:terminasks/ui/backup/panel/panel_bucket.dart';
import 'package:terminasks/ui/backup/panel/swap_question.dart';
import 'package:terminasks/ui/board/layer/panel_focus.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';

/// The panel of the copies of the data: where they are, the key of the bucket
/// and the list to restore from. It reads no provider: who uses it does what it
/// asks for.
class BackupsPanel extends StatefulWidget {
  /// Creates the panel of what [state] knows.
  const BackupsPanel({
    required this.state,
    required this.today,
    required this.onSave,
    required this.onGiveUp,
    required this.onForget,
    required this.onAsk,
    required this.onKeep,
    required this.onRestore,
    super.key,
  });

  /// What is known about the copies.
  final BackupsState state;

  /// The day of today.
  final Day today;

  /// Saves the key that was typed; true when it was saved.
  final Future<bool> Function({
    required String bucket,
    required String id,
    required String secret,
  })
  onSave;

  /// Hears `cancelar`.
  final VoidCallback onGiveUp;

  /// Forgets the key; true when it left the vault.
  final Future<bool> Function() onForget;

  /// Hears that a question opened.
  final VoidCallback onAsk;

  /// Hears `manter`, and the Esc that answers the same.
  final VoidCallback onKeep;

  /// Hears `trocar`: puts [copy] in the place of the data.
  final void Function(BackupCopy copy) onRestore;

  @override
  State<BackupsPanel> createState() => _BackupsPanelState();
}

class _BackupsPanelState extends State<BackupsPanel> {
  static const double _width = 700;

  final BackupsFocus _focus = BackupsFocus();
  final SwapQuestion _question = SwapQuestion();

  // Tab shows what it reaches with the ring around it.
  final FocusTraversalPolicy _traversal = ReadingOrderTraversalPolicy(
    requestFocusCallback: (
      node, {
      alignmentPolicy,
      alignment,
      duration,
      curve,
    }) => giveFocusInSight(node),
  );

  late List<ListedBackup> _copies = linesOf(widget.state);

  @override
  void initState() {
    super.initState();
    // A field takes it from here, when there is one.
    _focus.box.requestFocus();
  }

  @override
  void didUpdateWidget(BackupsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = [for (final line in _copies) line.copy.fileName];
    _copies = linesOf(widget.state);
    final left = [for (final line in _copies) line.copy.fileName];
    final asked = _question.copy;
    if (_focus.followLines(before: before, left: left, asked: asked) == null) {
      _question.close();
    }
    _focus.followRestore(failed: widget.state.copyProblem?.copy.fileName);
  }

  @override
  void dispose() {
    _question.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _ask(String id) {
    setState(() => _question.open(id));
    widget.onAsk();
    giveFocusInSight(_focus.of(id).keep);
  }

  void _keep(String id) {
    widget.onKeep();
    setState(_question.close);
    // `restaurar` takes no focus while a key is checked, and on its own it would
    // go to who had it before, which may be `esquecer`.
    giveFocusInSight(
      widget.state.isChecking ? _focus.box : _focus.of(id).restore,
    );
  }

  void _hearKeep(String id) {
    if (_question.takesAnswers) {
      _keep(id);
    }
  }

  void _hearSwap(BackupCopy copy) {
    // The question may have been open when a key began to be checked.
    if (!_question.takesAnswers || widget.state.isChecking) {
      return;
    }
    setState(_question.close);
    _focus.waitForRestore();
    widget.onRestore(copy);
  }

  /// Takes the Esc of an open question, which cancels it and closes nothing.
  KeyEventResult _hearKey(KeyEvent event) {
    final asked = _question.copy;
    if (asked == null || event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _keep(asked);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return HearKeys(
      onKey: _hearKey,
      child: FocusTraversalGroup(
        policy: _traversal,
        child: PanelBox(
          boxKey: const ValueKey('backups'),
          title: 'cópias de segurança',
          width: _width,
          focusNode: _focus.box,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackupsKeySection(
                state: widget.state,
                today: widget.today,
                isFocusTaken: () => _focus.isInLines,
                onSave: widget.onSave,
                onGiveUp: widget.onGiveUp,
                onForget: widget.onForget,
              ),
              BackupList(
                copies: _copies,
                state: widget.state,
                today: widget.today,
                focus: _focus,
                asked: _question.copy,
                onAsk: _ask,
                onKeep: _hearKeep,
                onRestore: _hearSwap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
