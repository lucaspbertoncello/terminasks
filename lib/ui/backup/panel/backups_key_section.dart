import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/backup/panel/backups_status.dart';
import 'package:terminasks/ui/backup/panel/backups_status_values.dart';
import 'package:terminasks/ui/backup/panel/bucket_key_form.dart';
import 'package:terminasks/ui/backup/panel/panel_bucket.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The top of the panel: where the copies are, and the fields of the key when
/// there is none, or it is being changed.
class BackupsKeySection extends StatefulWidget {
  /// Creates the top of the panel of what [state] knows.
  const BackupsKeySection({
    required this.state,
    required this.today,
    required this.onSave,
    required this.onGiveUp,
    required this.onForget,
    super.key,
  });

  // Under the two lines of the state.
  static const double _stateGap = 14;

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

  @override
  State<BackupsKeySection> createState() => _BackupsKeySectionState();
}

class _BackupsKeySectionState extends State<BackupsKeySection> {
  late StatusLines _lines = statusLines(widget.state, today: widget.today);

  // Whether the fields are of a key that is being changed: `trocar a chave`
  // opened them, or `esquecer` was asked in them.
  bool _isChanging = false;

  // How many keys left with the panel open. Each one gets new fields: the old
  // ones would bring back with Ctrl+Z what was typed in them.
  int _forgotten = 0;

  @override
  void didUpdateWidget(BackupsKeySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _lines = statusLines(widget.state, today: widget.today);
    if (bucketOfKey(widget.state.bucket) == null) {
      _isChanging = false;
      if (bucketOfKey(oldWidget.state.bucket) != null) {
        _forgotten++;
      }
    }
  }

  void _giveUp() {
    widget.onGiveUp();
    setState(() => _isChanging = false);
  }

  void _forget() {
    // What is wrong and what is on its way leave before the vault answers: the
    // fields stay, with what is typed in them.
    setState(() => _isChanging = true);
    unawaited(widget.onForget());
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final BackupsState(:bucket, :isChecking, :keyProblem) = widget.state;
    final name = bucketOfKey(bucket);
    final hasFields =
        bucket is BucketWithoutKey ||
        _isChanging ||
        isChecking ||
        keyProblem != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BackupsStatus(
          lines: _lines,
          onChange: name == null || hasFields
              ? null
              : () => setState(() => _isChanging = true),
        ),
        SizedBox(height: metrics.snap(BackupsKeySection._stateGap)),
        if (hasFields)
          BucketKeyForm(
            key: ValueKey(_forgotten),
            bucket: name,
            isChecking: isChecking,
            problem: keyProblem,
            onSave: widget.onSave,
            onSaved: () => setState(() => _isChanging = false),
            onCancel: _giveUp,
            onForget: _forget,
          ),
      ],
    );
  }
}
