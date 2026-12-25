import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Says in a few words what [child] does, when the mouse stops on it.
///
/// The screen reader does not hear it: what has a tooltip has a label.
class TerminalTooltip extends StatelessWidget {
  /// Creates the tooltip of [child].
  const TerminalTooltip({required this.text, required this.child, super.key});

  static const Duration _wait = Duration(milliseconds: 600);

  // From the child, and the least from the sides of the window.
  static const double _gap = 6;
  static const double _edge = 8;

  /// What it says, in one line.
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
      tooltipBuilder: (_, _) => _TooltipBox(text),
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
    final distance = targetSize.height / 2 + _gap;
    final below = target.dy + distance;
    final fitsBelow = below + size.height <= window.height - _edge;
    final left = min(
      target.dx - size.width / 2,
      window.width - _edge - size.width,
    );
    return Offset(
      metrics.snap(max(_edge, left)),
      metrics.snap(fitsBelow ? below : target.dy - distance - size.height),
    );
  }
}

class _TooltipBox extends StatelessWidget {
  const _TooltipBox(this.text);

  static const double _radius = 4;

  // Above the text and below it. At its sides there is one character.
  static const double _padding = 4;

  final String text;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: metrics.snap(metrics.smallCharacter),
          vertical: metrics.snap(_padding),
        ),
        decoration: BoxDecoration(
          color: colors.bg1,
          border: Border.all(color: colors.line2, width: metrics.hairline),
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: WholeWidth(
          child: Text(
            text,
            softWrap: false,
            style: typography.small.copyWith(color: colors.fg),
          ),
        ),
      ),
    );
  }
}
