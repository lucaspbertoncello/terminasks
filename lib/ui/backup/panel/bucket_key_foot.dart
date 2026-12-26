import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/backup/panel/bucket_key_focus.dart';
import 'package:terminasks/ui/backup/panel/reason_sentence.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Below the fields of the key: what is known of it, and `esquecer`, `cancelar`
/// and `guardar`.
class BucketKeyFoot extends StatelessWidget {
  /// Creates what is below the fields.
  const BucketKeyFoot({
    required this.isChanging,
    required this.isChecking,
    required this.problem,
    required this.focus,
    required this.onForget,
    required this.onCancel,
    required this.onSave,
    super.key,
  });

  /// Whether there is a key, which may then be forgotten or kept.
  final bool isChanging;

  /// Whether a key is on its way, when only `esquecer` answers.
  final bool isChecking;

  /// Why the vault is not as it was asked, without a period; null when nothing
  /// is wrong.
  final String? problem;

  /// Where the focus of `esquecer` and of `guardar` goes.
  final BucketKeyFocus focus;

  /// Hears `esquecer`.
  final VoidCallback onForget;

  /// Hears `cancelar`.
  final VoidCallback onCancel;

  /// Hears `guardar`.
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final (note, ink) = switch (problem) {
      _ when isChecking => ('conferindo no S3…', colors.fg3),
      final problem? => (reasonSentence(problem), colors.red),
      null => ('fica só no cofre de senhas do sistema.', colors.fg3),
    };
    return Row(
      spacing: metrics.snap(metrics.bodyCharacter),
      children: [
        // A long reason goes on in other lines, to be read whole.
        Expanded(
          child: Semantics(
            container: true,
            child: Text(
              note,
              key: const ValueKey('note'),
              style: typography.small.copyWith(color: ink),
            ),
          ),
        ),
        if (isChanging) ...[
          TerminalButton(
            key: const ValueKey('forget'),
            label: 'esquecer',
            kind: TerminalButtonKind.quiet,
            focusNode: focus.forget,
            onPressed: onForget,
          ),
          TerminalButton(
            key: const ValueKey('cancel'),
            label: 'cancelar',
            onPressed: isChecking ? null : onCancel,
          ),
        ],
        Focus(
          focusNode: focus.waiting,
          skipTraversal: true,
          includeSemantics: false,
          child: TerminalButton(
            key: const ValueKey('save'),
            label: 'guardar',
            kind: TerminalButtonKind.primary,
            focusNode: focus.save,
            onPressed: isChecking ? null : onSave,
          ),
        ),
      ],
    );
  }
}
