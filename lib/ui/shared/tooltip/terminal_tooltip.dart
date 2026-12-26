import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/floating/floating_box.dart';
import 'package:terminasks/ui/shared/tooltip/quiet_tooltips.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Says in a few words what [child] does, when the mouse stops on it, unless
/// the [QuietTooltips] around say that none is to be seen.
///
/// The screen reader does not hear it: what has a tooltip has a label. Over a
/// locked control, whose label does not say why, use `LockedTooltip`.
class TerminalTooltip extends StatelessWidget {
  /// Creates the tooltip of [child].
  const TerminalTooltip({required this.text, required this.child, super.key});

  static const Duration _wait = Duration(milliseconds: 600);

  // From the child.
  static const double _gap = 6;

  /// What it says: in one line, or in more when the window is not wide enough.
  final String text;

  /// What the mouse stops on.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return RawTooltip(
      semanticsTooltip: null,
      hoverDelay: _wait,
      dismissDelay: Duration.zero,
      animationStyle: AnimationStyle.noAnimation,
      // A finger does not open it.
      triggerMode: TooltipTriggerMode.manual,
      ignorePointer: true,
      positionDelegate: (place) => _placeOf(place, metrics),
      tooltipBuilder: (context, _) => QuietTooltips.of(context)
          ? const SizedBox.shrink()
          : _TooltipBox(text),
      child: child,
    );
  }

  /// Below the child, in the middle of its width, or above it when there is no
  /// room below.
  Offset _placeOf(TooltipPositionContext place, TerminalMetrics metrics) {
    final TooltipPositionContext(
      :target,
      :targetSize,
      tooltipSize: size,
      overlaySize: window,
    ) = place;
    const edge = TerminalMetrics.floatingEdge;
    final distance = targetSize.height / 2 + _gap;
    final below = target.dy + distance;
    final fitsBelow = below + size.height <= window.height - edge;
    final left = min(
      target.dx - size.width / 2,
      window.width - edge - size.width,
    );
    return Offset(
      metrics.snap(max(edge, left)),
      metrics.snap(fitsBelow ? below : target.dy - distance - size.height),
    );
  }
}

class _TooltipBox extends StatelessWidget {
  const _TooltipBox(this.text);

  // Above the text and below it. At its sides there is one character.
  static const double _padding = 4;

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final window = MediaQuery.widthOf(context);
    return ExcludeSemantics(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: window - 2 * TerminalMetrics.floatingEdge,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: metrics.snap(metrics.smallCharacter),
          vertical: metrics.snap(_padding),
        ),
        decoration: floatingBox(theme, radius: TerminalCorners.control),
        child: WholeWidth(
          child: Text(
            text,
            style: theme.typography.small.copyWith(color: theme.colors.fg),
          ),
        ),
      ),
    );
  }
}
