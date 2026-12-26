import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/ui/shared/dashed_frame/dashed_frame.dart';
import 'package:terminasks/ui/shared/fuse/fuse_bar.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The ground and the border of a card, and the fuse along its lower edge.
class CardFrame extends StatefulWidget {
  /// Creates the frame around [child].
  const CardFrame({
    required this.isHovered,
    required this.isSkipped,
    required this.isLifted,
    required this.cutsOverflow,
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

  /// Whether its task was skipped, which leaves only dashes around the card
  /// while it is on the board.
  final bool isSkipped;

  /// Whether the card is lifted from the board: the accent goes around it, and
  /// it casts a shadow.
  final bool isLifted;

  /// Whether what goes past the border is cut inside it, and not seen over it
  /// and beyond.
  final bool cutsOverflow;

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
    final CardFrame(:cutsOverflow, :fuse, :child) = widget;
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:metrics, :motion) = theme;
    final inside = ClipRect(
      // Nothing reaches the corners, so they need no round cut.
      clipBehavior: cutsOverflow ? Clip.hardEdge : Clip.none,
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
    );
    if (widget.isSkipped && !widget.isLifted) {
      return _DashedEdge(isHovered: widget.isHovered, child: inside);
    }
    return AnimatedContainer(
      duration: _hasLiftPace ? motion.lift : motion.hover,
      curve: motion.soft,
      decoration: _decorationIn(theme),
      child: inside,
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

/// The dashes around the card of a skipped task, which has a ground only under
/// the mouse.
class _DashedEdge extends StatelessWidget {
  const _DashedEdge({required this.isHovered, required this.child});

  final bool isHovered;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :motion) = TerminalTheme.of(context);
    final line = isHovered ? colors.line2 : colors.line;
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      decoration: BoxDecoration(
        // From nothing of this same color: from another one, it would come
        // through a darker one.
        color: isHovered ? colors.bg3 : fadeColor(colors.bg3, 0),
        borderRadius: BorderRadius.circular(TerminalCorners.panel),
      ),
      child: TweenAnimationBuilder(
        tween: ColorTween(end: line),
        duration: motion.hover,
        curve: motion.soft,
        builder: (_, color, inside) => DashedFrame(
          color: color ?? line,
          radius: TerminalCorners.panel,
          child: inside,
        ),
        child: child,
      ),
    );
  }
}
