import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/filters/filter_box.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/scroll/shown_whole.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The button that takes every filter away, faded while there is none.
class ClearFiltersButton extends StatelessWidget {
  /// Creates the button.
  const ClearFiltersButton({
    required this.isActive,
    required this.onClear,
    super.key,
  });

  /// Whether something is filtered, so there is what to take away.
  final bool isActive;

  /// What a click, Enter or Space does while [isActive].
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ShownWhole(
      child: TerminalTooltip(
        key: const ValueKey('clearFilters'),
        text: 'tirar todos os filtros (shift + f)',
        child: Pressable(
          onPressed: isActive ? onClear : null,
          semanticLabel: 'resetar',
          cornerRadius: TerminalCorners.panel,
          builder: (_, states) => _Face(
            isActive: isActive,
            isHovered: states.contains(WidgetState.hovered),
          ),
        ),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.isActive, required this.isHovered});

  static const double _padding = 12;
  static const double _gap = 8;
  static const double _disabledOpacity = 0.42;

  final bool isActive;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final side = metrics.snap(_padding);
    final top = FilterBox.insetOf(metrics);
    return AnimatedOpacity(
      opacity: isActive ? 1 : _disabledOpacity,
      duration: motion.clearFilters,
      curve: motion.soft,
      child: FilterBox(
        border: isHovered ? colors.line2 : colors.line,
        ground: isHovered ? colors.bg3 : null,
        padding: EdgeInsets.fromLTRB(side, top, side, 0),
        child: AnimatedDefaultTextStyle(
          duration: motion.hover,
          curve: motion.soft,
          style: typography.small.copyWith(
            color: isHovered ? colors.fg : colors.fg2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WholeWidth(child: Text('resetar', softWrap: false)),
              SizedBox(width: metrics.snap(_gap)),
              const KeyCap('F', key: ValueKey('key')),
            ],
          ),
        ),
      ),
    );
  }
}
