import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Deletes the task, after asking once.
class DeleteZone extends StatefulWidget {
  /// Creates the zone.
  const DeleteZone({required this.onDelete, super.key});

  /// Deletes the task: the answer to the question was yes.
  final VoidCallback onDelete;

  @override
  State<DeleteZone> createState() => _DeleteZoneState();
}

class _DeleteZoneState extends State<DeleteZone> {
  final FocusNode _deleteFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();
  bool _isAsking = false;

  @override
  void dispose() {
    _deleteFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  /// Shows the question or takes it away, and gives the focus to the button
  /// that takes the place of the one that was pressed.
  void _ask(bool isAsking) {
    setState(() => _isAsking = isAsking);
    final next = isAsking ? _confirmFocus : _deleteFocus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        next.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: _isAsking
          ? _Question(
              confirmFocus: _confirmFocus,
              onDelete: widget.onDelete,
              onKeep: () => _ask(false),
            )
          : TerminalButton(
              key: const ValueKey('delete'),
              label: 'excluir',
              kind: TerminalButtonKind.quiet,
              focusNode: _deleteFocus,
              onPressed: () => _ask(true),
            ),
    );
  }
}

/// The question, with the answer that deletes and the one that keeps.
class _Question extends StatelessWidget {
  const _Question({
    required this.confirmFocus,
    required this.onDelete,
    required this.onKeep,
  });

  final FocusNode confirmFocus;
  final VoidCallback onDelete;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final gap = SizedBox(width: metrics.snap(metrics.smallCharacter));
    return Row(
      key: const ValueKey('deleteQuestion'),
      mainAxisSize: MainAxisSize.min,
      children: [
        WholeWidth(
          child: Text(
            'Excluir de vez?',
            softWrap: false,
            style: typography.small.copyWith(color: colors.fg2),
          ),
        ),
        gap,
        TerminalButton(
          key: const ValueKey('deleteConfirm'),
          label: 'excluir',
          kind: TerminalButtonKind.danger,
          isSmall: true,
          focusNode: confirmFocus,
          onPressed: onDelete,
        ),
        gap,
        TerminalButton(
          key: const ValueKey('deleteKeep'),
          label: 'manter',
          isSmall: true,
          onPressed: onKeep,
        ),
      ],
    );
  }
}
