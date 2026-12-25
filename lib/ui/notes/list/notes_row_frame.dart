import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Draws a row from whether it is lit, and whether the mouse is on it.
typedef NotesRowBuilder = Widget Function(
  BuildContext context, {
  required bool isLit,
  required bool isHovered,
});

/// The box of a row of the list, lit under the mouse, with the focus inside it
/// or on its way to it, or while it asks something.
class NotesRowFrame extends StatefulWidget {
  /// Creates the box around what [builder] returns.
  const NotesRowFrame({
    required this.id,
    required this.builder,
    this.isAsking = false,
    super.key,
  });

  /// The height of a line of the list.
  static const double height = 34;

  /// The folder or the note of the row; null for a folder that is still to be
  /// created.
  final String? id;

  /// What the row holds.
  final NotesRowBuilder builder;

  /// Whether a question is open in the row.
  final bool isAsking;

  @override
  State<NotesRowFrame> createState() => _NotesRowFrameState();
}

class _NotesRowFrameState extends State<NotesRowFrame> {
  static const double _radius = 5;

  bool _isHovered = false;
  bool _hasFocus = false;
  late final ValueListenable<NotesPlace?>? _awaited = NotesFocus.maybeOf(
    context,
  )?.awaited;

  @override
  void initState() {
    super.initState();
    _awaited?.addListener(_followAwaited);
  }

  @override
  void dispose() {
    _awaited?.removeListener(_followAwaited);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final isLit = _isHovered || _hasFocus || widget.isAsking || _isAwaited;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
        child: AnimatedContainer(
          duration: theme.motion.option,
          curve: theme.motion.soft,
          decoration: BoxDecoration(
            color: isLit ? theme.colors.bg3 : null,
            borderRadius: BorderRadius.circular(_radius),
          ),
          child: widget.builder(context, isLit: isLit, isHovered: _isHovered),
        ),
      ),
    );
  }

  /// Whether the focus is on its way to a button of the row, which is only there
  /// while the row is lit.
  bool get _isAwaited => widget.id != null && _awaited?.value?.id == widget.id;

  void _followAwaited() => setState(() {});
}
