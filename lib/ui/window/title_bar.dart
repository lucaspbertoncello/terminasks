import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/brand/brand.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/window/window_buttons.dart';
import 'package:terminasks/ui/window/window_drag_area.dart';

/// The bar at the top of the app, which is also the title bar of the window.
class TitleBar extends StatelessWidget {
  /// Creates a bar as wide as the room it is given.
  const TitleBar({this.content, super.key});

  /// What fills the space between the brand and the buttons of the window, as
  /// high as they are. Where it has nothing to press, the window is dragged.
  final Widget? content;

  /// How high the bar is, with the line under it.
  static double heightOf(TerminalMetrics metrics) {
    return metrics.titleBar + metrics.hairline;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return DecoratedBox(
      key: const ValueKey('titleBar'),
      decoration: BoxDecoration(
        color: theme.colors.bg1,
        border: Border(
          bottom: BorderSide(color: theme.colors.line, width: metrics.hairline),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: heightOf(metrics),
        child: Stack(
          children: [
            const Positioned.fill(child: WindowDragArea()),
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              height: metrics.titleBar,
              child: _BarRow(content),
            ),
          ],
        ),
      ),
    );
  }
}

/// The brand, the [content] and the buttons of the window, side by side. What
/// is empty lets the mouse through.
class _BarRow extends StatelessWidget {
  const _BarRow(this.content);

  static const double _brandLeft = 16;

  // The Mac keeps its own three buttons, at the left.
  static const double _brandLeftOnMac = 78;

  // Between the brand and the content, in characters.
  static const double _contentGap = 2;

  static const double _contentRight = 16;

  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: metrics.snap(isMac ? _brandLeftOnMac : _brandLeft),
            top: metrics.snap((metrics.titleBar - Brand.height) / 2),
            right: metrics.snap(_contentGap * metrics.bodyCharacter),
          ),
          // The brand moves the window too: the drag goes through it. And what
          // comes after it starts on a whole pixel.
          child: const IgnorePointer(child: WholeWidth(child: Brand())),
        ),
        Expanded(child: content ?? const SizedBox.shrink()),
        SizedBox(width: metrics.snap(_contentRight)),
        if (!isMac) const WindowButtons(),
      ],
    );
  }
}
