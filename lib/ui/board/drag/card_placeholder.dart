import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/dashed_frame/dashed_frame.dart';
import 'package:terminasks/ui/shared/whole_center/whole_center.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Leaves a dashed frame in the place of a card while it is dragged.
///
/// It is always around the card, which keeps its state and its size.
class CardPlaceholder extends StatelessWidget {
  /// Creates the frame of [child], which is the one that shows when it is not
  /// [isOn].
  const CardPlaceholder({required this.isOn, required this.child, super.key});

  static const String _text = '-- solte aqui --';

  /// Whether the frame takes the place of the card.
  final bool isOn;

  /// The card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Visibility(
          visible: !isOn,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          maintainSemantics: true,
          maintainFocusability: true,
          child: child,
        ),
        if (isOn) const Positioned.fill(child: _Frame()),
      ],
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: DashedFrame(
            key: const ValueKey('placeholder'),
            color: colors.line2,
            radius: TerminalCorners.panel,
            child: WholeCenter(
              child: Text(
                CardPlaceholder._text,
                softWrap: false,
                style: typography.body.copyWith(color: colors.fg3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
