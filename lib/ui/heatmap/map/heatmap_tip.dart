import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/floating/floating_box.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What a tip says, and the cell that it is about, in the box of the grid.
typedef HeatmapTipContent = ({String text, Rect cell});

/// Tells in a line, over one of the cells of [child], what its day has.
///
/// It takes no mouse and no focus, and the screen reader does not hear it: the
/// day already says the same.
class HeatmapTip extends StatefulWidget {
  /// Shows [content] over [child], or nothing with null.
  const HeatmapTip({required this.content, required this.child, super.key});

  /// What it says, and where.
  final HeatmapTipContent? content;

  /// The grid.
  final Widget child;

  @override
  State<HeatmapTip> createState() => _HeatmapTipState();
}

class _HeatmapTipState extends State<HeatmapTip> {
  // Always on, as in a Popover: it cannot be turned on while the screen is
  // being built, which is when the content changes.
  final OverlayPortalController _portal = OverlayPortalController()..show();

  @override
  Widget build(BuildContext context) {
    final content = widget.content;
    // The two are the same widget, for the grid to stay as it is. The second
    // looks for the grid at each frame: not while there is nothing to say.
    return content == null
        ? OverlayPortal(
            controller: _portal,
            overlayChildBuilder: (_) => const SizedBox.shrink(),
            child: widget.child,
          )
        : OverlayPortal.overlayChildLayoutBuilder(
            controller: _portal,
            overlayChildBuilder: (context, grid) => IgnorePointer(
              child: ExcludeSemantics(
                child: CustomSingleChildLayout(
                  delegate: _OverCell(
                    MatrixUtils.transformRect(
                      grid.childPaintTransform,
                      content.cell,
                    ),
                    TerminalTheme.of(context).metrics,
                  ),
                  child: _TipBox(content.text),
                ),
              ),
            ),
            child: widget.child,
          );
  }
}

/// Puts the tip over the middle of [cell], inside the window.
class _OverCell extends SingleChildLayoutDelegate {
  const _OverCell(this.cell, this.metrics);

  static const double _gap = 8;

  /// Where the cell is in the window.
  final Rect cell;

  /// The measures of the screen.
  final TerminalMetrics metrics;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.loosen();
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const edge = TerminalMetrics.floatingEdge;
    final left = min(
      cell.center.dx - childSize.width / 2,
      size.width - edge - childSize.width,
    );
    final top = cell.top - _gap - childSize.height;
    return Offset(metrics.snap(max(edge, left)), metrics.snap(max(edge, top)));
  }

  @override
  bool shouldRelayout(_OverCell oldDelegate) {
    return cell != oldDelegate.cell || metrics != oldDelegate.metrics;
  }
}

class _TipBox extends StatelessWidget {
  const _TipBox(this.text);

  static const double _sideRoom = 10;
  static const double _room = 4;

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:colors, :metrics, :typography) = theme;
    return Container(
      key: const ValueKey('tip'),
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_sideRoom),
        vertical: metrics.snap(_room),
      ),
      decoration: floatingBox(
        theme,
        radius: TerminalCorners.control,
        shadow: browserShadow(
          color: colors.shadow,
          down: 12,
          blur: 28,
          spread: -12,
        ),
      ),
      child: WholeWidth(
        child: Text(
          text,
          softWrap: false,
          style: typography.small.copyWith(color: colors.fg),
        ),
      ),
    );
  }
}
