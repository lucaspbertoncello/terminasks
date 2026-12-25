import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/ui/shared/fuse/fuse_bar.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The ground and the border of a card, and the fuse along its lower edge.
class CardFrame extends StatefulWidget {
  /// Creates the frame around [child].
  const CardFrame({
    required this.isHovered,
    required this.isLifted,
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

  /// Whether the card is lifted from the board: the accent goes around it, and
  /// it casts a shadow.
  final bool isLifted;

  /// What burns until the deadline; null when nothing does.
  final Fuse? fuse;

  /// What is on the card.
  final Widget child;

  @override
  State<CardFrame> createState() => _CardFrameState();
}

class _CardFrameState extends State<CardFrame> {
  // Whether its look changes at the pace of what is lifted, or put back, and
  // not of what the mouse comes to.
  bool _hasLiftPace = false;

  @override
  void didUpdateWidget(CardFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLifted != oldWidget.isLifted) {
      _hasLiftPace = true;
    } else if (widget.isHovered != oldWidget.isHovered) {
      _hasLiftPace = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final CardFrame(:fuse, :child) = widget;
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:metrics, :motion) = theme;
    return AnimatedContainer(
      duration: _hasLiftPace ? motion.lift : motion.hover,
      curve: motion.soft,
      decoration: _decorationIn(theme),
      // What goes past the edge ends inside the border. Nothing reaches the
      // corners, so they need no round cut.
      child: ClipRect(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                metrics.snap(CardFrame._left),
                metrics.snap(CardFrame._top),
                metrics.snap(CardFrame._right),
                metrics.snap(CardFrame._bottom),
              ),
              child: child,
            ),
            if (fuse case final fuse?)
              Positioned(
                left: metrics.snap(CardFrame._fuseInset),
                right: metrics.snap(CardFrame._fuseInset),
                bottom: 0,
                child: FuseBar(fuse: fuse),
              ),
          ],
        ),
      ),
    );
  }

  /// Where [shadow] comes from.
  BoxShadow _unseen(BoxShadow shadow) {
    return BoxShadow(color: shadow.color.withValues(alpha: 0));
  }

  BoxDecoration _decorationIn(TerminalThemeData theme) {
    final CardFrame(:isHovered, :isLifted) = widget;
    final TerminalThemeData(:colors, :metrics) = theme;
    final hairline = metrics.hairline;
    final shadow = browserShadow(
      color: colors.shadow,
      down: 18,
      blur: 40,
      spread: -14,
    );
    final ring = BoxShadow(color: colors.accent, spreadRadius: hairline);
    final line = isHovered ? colors.line2 : colors.line;
    return BoxDecoration(
      color: isHovered || isLifted ? colors.bg3 : colors.bg2,
      border: Border.all(
        color: isLifted ? colors.accent : line,
        width: hairline,
      ),
      borderRadius: BorderRadius.circular(TerminalCorners.panel),
      // At rest they are there without a color, for it to come little by
      // little, as in a browser.
      boxShadow: isLifted ? [shadow, ring] : [_unseen(shadow), _unseen(ring)],
    );
  }
}
