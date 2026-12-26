import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The button that restores the size of the agenda, faded while there is
/// nothing to restore.
class AgendaRestoreButton extends StatelessWidget {
  /// Creates the button.
  const AgendaRestoreButton({required this.onPressed, super.key});

  /// The height of the button.
  static const double height = 26;

  static const double _disabledOpacity = 0.4;
  static const String _label = 'restaurar';

  /// What a click, Enter or Space does; null disables it.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TerminalTooltip(
      text: 'voltar ao tamanho padrão (0)',
      child: Opacity(
        opacity: onPressed == null ? _disabledOpacity : 1,
        child: Pressable(
          onPressed: onPressed,
          semanticLabel: _label,
          cornerRadius: TerminalCorners.control,
          builder: (_, states) =>
              _Face(isHovered: states.contains(WidgetState.hovered)),
        ),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.isHovered});

  static const double _side = 10;

  // Before the key, besides the space that is written.
  static const double _keyMargin = 6;

  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    return AnimatedContainer(
      key: const ValueKey('restore'),
      duration: motion.hover,
      curve: motion.soft,
      height: metrics.snap(AgendaRestoreButton.height),
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
      decoration: BoxDecoration(
        color: isHovered ? colors.bg3 : null,
        borderRadius: BorderRadius.circular(TerminalCorners.control),
      ),
      child: AnimatedDefaultTextStyle(
        duration: motion.hover,
        curve: motion.soft,
        style: typography.small.copyWith(
          color: isHovered ? colors.fg : colors.fg2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const WholeWidth(
              child: Text(AgendaRestoreButton._label, softWrap: false),
            ),
            SizedBox(width: metrics.snap(metrics.smallCharacter + _keyMargin)),
            const KeyCap('0', key: ValueKey('key')),
          ],
        ),
      ),
    );
  }
}
