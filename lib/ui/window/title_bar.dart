import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/brand/brand.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/window/window_buttons.dart';
import 'package:terminasks/ui/window/window_drag_area.dart';

/// The bar at the top of the app, which is also the title bar of the window.
class TitleBar extends StatelessWidget {
  /// Creates a bar as wide as the room it is given.
  const TitleBar({super.key});

  // The line at the bottom comes on top of this.
  static const double _height = 40;
  static const double _brandLeft = 16;

  // The Mac keeps its own three buttons, at the left.
  static const double _brandLeftOnMac = 78;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    final height = metrics.snap(_height);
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
        height: height + metrics.hairline,
        child: Stack(
          children: [
            const Positioned.fill(child: WindowDragArea()),
            Positioned(
              left: metrics.snap(isMac ? _brandLeftOnMac : _brandLeft),
              top: metrics.snap((height - Brand.height) / 2),
              // The brand moves the window too: the drag goes through it.
              child: const IgnorePointer(child: Brand()),
            ),
            if (!isMac)
              const Positioned(top: 0, right: 0, child: WindowButtons()),
          ],
        ),
      ),
    );
  }
}
