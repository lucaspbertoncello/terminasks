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

  late List<ListedBackup> _copies = _listedIn(widget.state);

  // The only question that may be open, by the file name of its copy.
  String? _question;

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
    _copies = _listedIn(widget.state);
    final left = [for (final line in _copies) line.copy.fileName];
    _question = _focus.followLines(
      before: before,
      left: left,
      asked: _question,
    );
    _focus.followRestore(
      failed: widget.state.copyProblem?.copy.fileName,
      lines: left,
    );
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  List<ListedBackup> _listedIn(BackupsState state) {
    return listedBackups(
      onDisk: state.onDisk,
      inBucket: copiesInBucket(state.bucket),
    );
  }

  void _ask(String id) {
    setState(() => _question = id);
    widget.onAsk();
    giveFocusInSight(_focus.of(id).keep);
  }

  void _keep(String id) {
    widget.onKeep();
    setState(() => _question = null);
    giveFocusInSight(_focus.of(id).restore);
  }

  void _restore(BackupCopy copy) {
    setState(() => _question = null);
    _focus.waitForRestore();
    widget.onRestore(copy);
  }

  /// Takes the Esc of an open question, which cancels it and closes nothing.
  KeyEventResult _hearKey(KeyEvent event) {
    final asked = _question;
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
      // Holds the focus that a click on a blank of the box lets go of: above
      // this listener, the Esc of a question would close the whole panel.
      child: FocusTraversalGroup(
        policy: _traversal,
        child: FocusScope(
          includeSemantics: false,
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
                  asked: _question,
                  onAsk: _ask,
                  onKeep: _keep,
                  onRestore: _restore,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
