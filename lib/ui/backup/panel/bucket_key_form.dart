import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/panel/bucket_key_field_line.dart';
import 'package:terminasks/ui/backup/panel/bucket_key_focus.dart';
import 'package:terminasks/ui/backup/panel/bucket_key_foot.dart';
import 'package:terminasks/ui/backup/panel/bucket_key_texts.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The three fields of the key of the bucket, and what is done with them. What
/// is typed lives only here: it goes with the fields.
class BucketKeyForm extends StatefulWidget {
  /// Creates the fields.
  const BucketKeyForm({
    required this.bucket,
    required this.isChecking,
    required this.problem,
    required this.isFocusTaken,
    required this.onSave,
    required this.onSaved,
    required this.onCancel,
    required this.onForget,
    super.key,
  });

  /// The name of the bucket of the key that is being changed; null when there
  /// is no key.
  final String? bucket;

  /// Whether a key that was typed is on its way to be saved.
  final bool isChecking;

  /// Why the vault is not as it was asked; null when nothing is wrong.
  final KeyProblem? problem;

  /// Whether the person took the focus to a line of the list, where it stays.
  final bool Function() isFocusTaken;

  /// Saves the key of these texts; true when it was saved.
  final Future<bool> Function({
    required String bucket,
    required String id,
    required String secret,
  })
  onSave;

  /// Hears that what was typed was saved.
  final VoidCallback onSaved;

  /// Hears `cancelar`.
  final VoidCallback onCancel;

  /// Forgets the key; true when it left the vault.
  final Future<bool> Function() onForget;

  @override
  State<BucketKeyForm> createState() => _BucketKeyFormState();
}

class _BucketKeyFormState extends State<BucketKeyForm> {
  // Above the first field and below the buttons; between two lines; and what
  // the buttons have above them on top of that.
  static const double _around = 14;
  static const double _gap = 8;
  static const double _footTop = 4;

  final BucketKeyTexts _typed = BucketKeyTexts();
  late final BucketKeyFocus _focus = BucketKeyFocus(
    isTaken: () => widget.isFocusTaken(),
  );

  @override
  void initState() {
    super.initState();
    _typed.writeBucket(widget.bucket);
    _focus.goTo(
      widget.problem?.field ?? _typed.firstEmpty ?? BucketKeyField.bucket,
    );
  }

  @override
  void didUpdateWidget(BucketKeyForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bucket == null) {
      _typed.writeBucket(widget.bucket);
    }
    if (widget.problem != oldWidget.problem) {
      _goToProblem();
    }
  }

  @override
  void dispose() {
    _typed.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _goToProblem() {
    if (widget.problem case final problem?) {
      unawaited(_focus.goToProblem(problem));
    }
  }

  /// Enter has just let the focus of [field] go.
  void _enter(BucketKeyField field) {
    _focus.of(field).requestFocus();
    unawaited(_save());
  }

  Future<void> _save() async {
    if (widget.isChecking) {
      return;
    }
    _focus.askToSave();
    final isSaved = await widget.onSave(
      bucket: _typed.textOf(BucketKeyField.bucket).text,
      id: _typed.textOf(BucketKeyField.id).text,
      secret: _typed.textOf(BucketKeyField.secret).text,
    );
    if (!mounted) {
      return;
    }
    if (isSaved) {
      _typed.clear();
      widget.onSaved();
    } else {
      // The same thing may be wrong as before, which changes nothing above.
      _goToProblem();
    }
  }

  Future<void> _forget() async {
    _focus.askToForget();
    final isForgotten = await widget.onForget();
    if (mounted && !isForgotten) {
      _goToProblem();
    }
  }

  /// Keeps the repeats of a held Enter from the fields, which would ask again.
  KeyEventResult _stopRepeats(KeyEvent event) {
    return event is KeyRepeatEvent && isEnter(event)
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: metrics.snap(_around)),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.line, width: metrics.hairline),
        ),
      ),
      child: HearKeys(
        onKey: _stopRepeats,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.snap(_gap),
          children: [
            for (final field in BucketKeyField.values)
              BucketKeyFieldLine(
                field: field,
                controller: _typed.textOf(field),
                focusNode: _focus.of(field),
                onSubmitted: () => _enter(field),
              ),
            Padding(
              padding: EdgeInsets.only(top: metrics.snap(_footTop)),
              child: BucketKeyFoot(
                isChanging: widget.bucket != null,
                isChecking: widget.isChecking,
                problem: widget.problem?.text,
                focus: _focus,
                onForget: _forget,
                onCancel: widget.onCancel,
                onSave: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
