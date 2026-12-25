import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_frame.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The ground of a plate and the drawing in its middle.
class AgendaPlateFace extends StatelessWidget {
  /// Draws the plate that tells [outcome].
  const AgendaPlateFace({
    required this.outcome,
    required this.isHovered,
    required this.isRinged,
    super.key,
  });

  /// What it tells.
  final AgendaOutcome outcome;

  /// Whether the mouse is over it.
  final bool isHovered;

  /// Whether it has the ring of the selected one or of the keyboard.
  final bool isRinged;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:metrics, :tints) = TerminalTheme.of(context);
    const side = TerminalGlyph.plateSide;
    return AgendaItemFrame(
      ground: tints.agenda.plateGround(outcome, isHovered: isHovered),
      isRinged: isRinged,
      child: LayoutBuilder(
        builder: (_, constraints) => Stack(
          children: [
            Positioned(
              left: metrics.snap((constraints.maxWidth - side) / 2),
              top: metrics.snap((constraints.maxHeight - side) / 2),
              child: TerminalGlyph(
                _shape,
                key: const ValueKey('icon'),
                color: tints.agenda.plateInk(outcome),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TerminalGlyphShape get _shape {
    return switch (outcome) {
      AgendaOutcome.done => TerminalGlyphShape.doneMark,
      AgendaOutcome.late => TerminalGlyphShape.lateClock,
      AgendaOutcome.skipped => TerminalGlyphShape.skippedDash,
    };
  }
}
