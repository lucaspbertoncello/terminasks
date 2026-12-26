import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/backup/panel/backups_status.dart';
import 'package:terminasks/ui/backup/panel/backups_status_values.dart';
import 'package:terminasks/ui/backup/panel/bucket_key_form.dart';
import 'package:terminasks/ui/backup/panel/panel_bucket.dart';
import 'package:terminasks/ui/shared/focus/focus_in_sight.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The top of the panel: where the copies are, and the fields of the key when
/// there is none, or it is being changed.
class BackupsKeySection extends StatefulWidget {
  /// Creates the top of the panel of what [state] knows.
  const BackupsKeySection({
    required this.state,
    required this.today,
    required this.isFocusTaken,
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

  /// Whether the person took the focus to a line of the list, where it stays.
  final bool Function() isFocusTaken;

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
  final FocusNode _changeFocus = FocusNode();

  late StatusLines _lines = statusLines(widget.state, today: widget.today);

  // Whether the fields are of a key that is being changed: `trocar a chave`
  // opened them, or `esquecer` was asked in them.
  bool _isChanging = false;

  // How many keys left with the panel open. Each one gets new fields: the old
  // ones would bring back with Ctrl+Z what was typed in them.
  int _forgotten = 0;

  // Whether the fields were there the last time.
  bool _hadFields = false;

  bool get _hasFields {
    final BackupsState(:bucket, :isChecking, :keyProblem) = widget.state;
    return bucket is BucketWithoutKey ||
        _isChanging ||
        isChecking ||
        keyProblem != null;
  }

  @override
  void initState() {
    super.initState();
    _hadFields = _hasFields;
  }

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
    _followFields();
  }

  @override
  void dispose() {
    _changeFocus.dispose();
    super.dispose();
  }

  /// Gives the focus to `trocar a chave` when it takes the place of the fields.
  void _followFields() {
    final isGone = _hadFields && !_hasFields;
    _hadFields = _hasFields;
    if (isGone &&
        bucketOfKey(widget.state.bucket) != null &&
        !widget.isFocusTaken()) {
      giveFocusInSight(_changeFocus);
    }
  }

  void _change({required bool isChanging}) {
    setState(() => _isChanging = isChanging);
    _followFields();
  }

  void _giveUp() {
    widget.onGiveUp();
    _change(isChanging: false);
  }

  Future<bool> _forget() {
    // What is wrong and what is on its way leave before the vault answers: the
    // fields stay, with what is typed in them.
    _change(isChanging: true);
    return widget.onForget();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final BackupsState(:bucket, :isChecking, :keyProblem) = widget.state;
    final name = bucketOfKey(bucket);
    final hasFields = _hasFields;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BackupsStatus(
          lines: _lines,
          changeFocus: _changeFocus,
          onChange: name == null || hasFields
              ? null
              : () => _change(isChanging: true),
        ),
        SizedBox(height: metrics.snap(BackupsKeySection._stateGap)),
        if (hasFields)
          BucketKeyForm(
            key: ValueKey(_forgotten),
            bucket: name,
            isChecking: isChecking,
            problem: keyProblem,
            isFocusTaken: widget.isFocusTaken,
            onSave: widget.onSave,
            onSaved: () => _change(isChanging: false),
            onCancel: _giveUp,
            onForget: _forget,
          ),
      ],
    );
  }
}
