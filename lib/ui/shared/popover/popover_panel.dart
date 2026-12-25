import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of a popover, which comes down as it appears.
class PopoverPanel extends StatelessWidget {
  /// Creates the box around [child].
  const PopoverPanel({required this.child, this.boxKey, super.key});

  static const double _radius = 6;
  static const double _padding = 4;

  // From how far above it comes.
  static const double _way = 4;

  /// What is in the box, which scrolls when it is higher than its room.
  final Widget child;

  /// The key of the box with the border.
  final Key? boxKey;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: motion.popover,
      curve: motion.glide,
      builder: (_, shown, box) => Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, (shown - 1) * _way),
          child: box,
        ),
      ),
      child: Container(
        key: boxKey,
        padding: EdgeInsets.all(metrics.snap(_padding)),
        decoration: BoxDecoration(
          color: colors.bg1,
          border: Border.all(color: colors.line2, width: metrics.hairline),
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: [
            browserShadow(
              color: colors.shadow,
              down: 18,
              blur: 40,
              spread: -16,
            ),
          ],
        ),
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(primary: false, child: child),
        ),
      ),
    );
  }
}
