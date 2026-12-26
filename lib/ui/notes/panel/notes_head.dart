import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/panel/notes_heading.dart';
import 'package:terminasks/ui/notes/panel/notes_status_text.dart';
import 'package:terminasks/ui/shared/button/arrow_button.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The head of the panel of the notes: the way back, the title, what is said of
/// the saving, the buttons of the screen and the one that closes.
class NotesHead extends StatelessWidget {
  /// Creates the head under the name [title].
  const NotesHead({
    required this.title,
    required this.onClose,
    this.onBack,
    this.status = NoteSaveStatus.none,
    this.actions = const [],
    super.key,
  });

  static const double _gap = 10;
  static const double _actionsGap = 6;

  static const String _backLabel = 'Voltar à lista';
  static const String _closeLabel = 'Fechar as notas';

  /// What is on screen, as in `notas`.
  final String title;

  /// What `×` does.
  final VoidCallback onClose;

  /// What `‹` does; without it there is no `‹`.
  final VoidCallback? onBack;

  /// How the saving of the open note goes.
  final NoteSaveStatus status;

  /// The buttons before `×`, each [SmallButton.headHeight] high.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gap = SizedBox(width: metrics.snap(_gap));
    final actionsGap = SizedBox(width: metrics.snap(_actionsGap));
    final onBack = this.onBack;
    return _Bar(
      hasBack: onBack != null,
      children: [
        if (onBack != null) ...[
          _GlyphButton(
            '‹',
            spot: NotesSpot.back,
            label: _backLabel,
            onPressed: onBack,
          ),
          gap,
        ],
        NotesMiddle(
          room: _Bar.roomIn(metrics),
          height: TerminalTypography.bodyLine,
          child: NotesHeading(title, key: const ValueKey('heading')),
        ),
        gap,
        // It takes what is left, and is cut before it pushes the rest.
        Expanded(
          child: Align(
            alignment: Alignment.topRight,
            child: NotesMiddle(
              room: _Bar.roomIn(metrics),
              height: TerminalTypography.bodyLine,
              child: NotesStatusText(status, key: const ValueKey('state')),
            ),
          ),
        ),
        gap,
        for (final (index, action) in actions.indexed) ...[
          if (index > 0) actionsGap,
          NotesMiddle(
            room: _Bar.roomIn(metrics),
            height: SmallButton.headHeight,
            child: action,
          ),
        ],
        if (actions.isNotEmpty) gap,
        _GlyphButton(
          '×',
          spot: NotesSpot.close,
          label: _closeLabel,
          onPressed: onClose,
        ),
      ],
    );
  }
}

/// The height of the head, with the line below it, and its sides.
class _Bar extends StatelessWidget {
  const _Bar({required this.hasBack, required this.children});

  static const double _height = 48;
  static const double _side = 16;
  static const double _sideWithBack = 10;
  static const double _end = 8;

  final bool hasBack;
  final List<Widget> children;

  /// What is left above the line.
  static double roomIn(TerminalMetrics metrics) {
    return metrics.snap(_height) - metrics.hairline;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final line = BorderSide(color: theme.colors.line, width: metrics.hairline);
    return SizedBox(
      height: metrics.snap(_height),
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border(bottom: line)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            metrics.snap(hasBack ? _sideWithBack : _side),
            0,
            metrics.snap(_end),
            metrics.hairline,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// A square button of the head, written with [glyph] and keyed as its [spot].
class _GlyphButton extends StatelessWidget {
  const _GlyphButton(
    this.glyph, {
    required this.spot,
    required this.label,
    required this.onPressed,
  });

  static const double _size = 28;

  final String glyph;
  final NotesSpot spot;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return NotesMiddle(
      room: _Bar.roomIn(metrics),
      height: _size,
      child: SizedBox.square(
        dimension: metrics.snap(_size),
        child: NotesFocusSpot(
          place: (spot: spot, id: null),
          builder: (_, focus) => ArrowButton(
            glyph,
            key: ValueKey(spot.name),
            semanticLabel: label,
            focusNode: focus,
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}
