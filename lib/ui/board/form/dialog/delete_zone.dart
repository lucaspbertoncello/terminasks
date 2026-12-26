import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Deletes the task, after asking once. The question of a fixed task asks
/// whether only its day goes or the routine stops; the one of a whole routine,
/// which has no day, only whether it stops.
class DeleteZone extends StatefulWidget {
  /// Creates the zone.
  const DeleteZone({
    required this.onDelete,
    required this.onAsking,
    this.onStop,
    super.key,
  });

  /// Deletes the task, the one of a routine only from its day: the answer to
  /// the question was yes. Null when there is no day, only a routine to stop.
  final VoidCallback? onDelete;

  /// Stops the routine of the task; null when it has none.
  final VoidCallback? onStop;

  /// Hears that the question opened or closed.
  final ValueChanged<bool> onAsking;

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
    widget.onAsking(isAsking);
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
              onStop: widget.onStop,
              onKeep: () => _ask(false),
            )
          : TerminalButton(
              key: const ValueKey('delete'),
              label: widget.onDelete == null ? 'parar de repetir' : 'excluir',
              kind: TerminalButtonKind.quiet,
              focusNode: _deleteFocus,
              onPressed: () => _ask(true),
            ),
    );
  }
}

/// The question, with the answers that delete and the one that keeps.
class _Question extends StatelessWidget {
  const _Question({
    required this.confirmFocus,
    required this.onDelete,
    required this.onStop,
    required this.onKeep,
  });

  final FocusNode confirmFocus;
  final VoidCallback? onDelete;
  final VoidCallback? onStop;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final gap = SizedBox(width: metrics.snap(metrics.smallCharacter));
    final delete = onDelete;
    final stop = onStop;
    final isRoutine = stop != null;
    return Row(
      key: const ValueKey('deleteQuestion'),
      mainAxisSize: MainAxisSize.min,
      children: [
        WholeWidth(
          child: Text(
            delete == null
                ? 'Parar de repetir?'
                : isRoutine
                ? 'Excluir:'
                : 'Excluir de vez?',
            softWrap: false,
            style: typography.small.copyWith(color: colors.fg2),
          ),
        ),
        gap,
        if (delete != null) ...[
          TerminalButton(
            key: ValueKey(isRoutine ? 'deleteDay' : 'deleteConfirm'),
            label: isRoutine ? 'só este dia' : 'excluir',
            kind: TerminalButtonKind.danger,
            isSmall: true,
            focusNode: confirmFocus,
            onPressed: delete,
          ),
          gap,
        ],
        if (stop != null) ...[
          TerminalButton(
            key: const ValueKey('deleteStop'),
            label: delete == null ? 'parar' : 'parar de repetir',
            kind: TerminalButtonKind.danger,
            isSmall: true,
            focusNode: delete == null ? confirmFocus : null,
            onPressed: stop,
          ),
          gap,
        ],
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
