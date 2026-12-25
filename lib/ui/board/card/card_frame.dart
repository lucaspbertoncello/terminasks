import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/ui/shared/fuse/fuse_bar.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The ground and the border of a card, and the fuse along its lower edge.
class CardFrame extends StatelessWidget {
  /// Creates the frame around [child].
  const CardFrame({
    required this.isHovered,
    required this.fuse,
    required this.child,
    super.key,
  });

  // Inside the border.
  static const double _left = 12;
  static const double _top = 13;
  static const double _right = 14;
  static const double _bottom = 12;

  // From each side to the fuse, which stays clear of the round corners.
  static const double _fuseInset = 7;

  /// Whether the mouse is over the card.
  final bool isHovered;

  /// What burns until the deadline; null when nothing does.
  final Fuse? fuse;

  /// What is on the card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      decoration: BoxDecoration(
        color: isHovered ? colors.bg3 : colors.bg2,
        border: Border.all(
          color: isHovered ? colors.line2 : colors.line,
          width: metrics.hairline,
        ),
        borderRadius: BorderRadius.circular(TerminalCorners.panel),
      ),
      // What goes past the edge ends inside the border. Nothing reaches the
      // corners, so they need no round cut.
      child: ClipRect(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                metrics.snap(_left),
                metrics.snap(_top),
                metrics.snap(_right),
                metrics.snap(_bottom),
              ),
              child: child,
            ),
            if (fuse case final fuse?)
              Positioned(
                left: metrics.snap(_fuseInset),
                right: metrics.snap(_fuseInset),
                bottom: 0,
                child: FuseBar(fuse: fuse),
              ),
          ],
        ),
      ),
    );
  }
}
