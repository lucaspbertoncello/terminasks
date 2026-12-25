import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/filters/filter_box.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// How the button of a facet looks: its name, what is chosen and the arrow.
class FilterButtonFace extends StatelessWidget {
  /// Creates the face of the button of the facet [name].
  const FilterButtonFace({
    required this.name,
    required this.value,
    required this.hasChoice,
    required this.isOpen,
    required this.isHovered,
    super.key,
  });

  static const double _left = 12;
  static const double _right = 10;
  static const double _gap = 8;
  static const double _valueWidth = 260;

  /// The name of the facet.
  final String name;

  /// What is chosen in it, in words.
  final String value;

  /// Whether something is chosen.
  final bool hasChoice;

  /// Whether the list is open, which turns the arrow.
  final bool isOpen;

  /// Whether the mouse is on the button.
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final isLit = isOpen || isHovered;
    final gap = SizedBox(width: metrics.snap(_gap));
    return FilterBox(
      // A choice shows over the light of the mouse.
      border: hasChoice
          ? tints.activeFilterBorder
          : (isLit ? colors.line2 : colors.line),
      ground: hasChoice
          ? tints.activeFilterGround
          : (isLit ? colors.bg1 : null),
      padding: EdgeInsets.fromLTRB(
        metrics.snap(_left),
        FilterBox.insetOf(metrics),
        metrics.snap(_right),
        0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Name(name, key: const ValueKey('name')),
          gap,
          ConstrainedBox(
            key: const ValueKey('value'),
            constraints: BoxConstraints(maxWidth: metrics.snap(_valueWidth)),
            child: _Value(value, isChoice: hasChoice),
          ),
          gap,
          AnimatedRotation(
            key: const ValueKey('arrow'),
            turns: isOpen ? 0.5 : 0,
            duration: motion.expandArrow,
            curve: motion.glide,
            child: TerminalGlyph(TerminalGlyphShape.expand, color: colors.fg3),
          ),
        ],
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return WholeWidth(
      child: Text(
        '$name:',
        softWrap: false,
        style: typography.small.copyWith(color: colors.fg3),
      ),
    );
  }
}

/// What is chosen, cut when it is too long.
class _Value extends StatelessWidget {
  const _Value(this.value, {required this.isChoice});

  final String value;
  final bool isChoice;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return WholeWidth(
      child: Text(
        value,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: typography.small.copyWith(
          color: isChoice ? colors.fg : colors.fg2,
          fontWeight: isChoice ? FontWeight.w600 : null,
        ),
      ),
    );
  }
}
