import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/window/title_bar.dart';
import 'package:terminasks/ui/window/window_resize_edges.dart';

/// What every screen of the app has around it: the bar at the top, the ground
/// and the edges that resize the window.
class WindowFrame extends StatelessWidget {
  /// Creates a frame around [body] that fills the window.
  const WindowFrame({required this.body, this.footer, super.key});

  /// What goes between the bar at the top and the [footer], over the ground.
  final Widget body;

  /// The bar at the bottom, when there is one.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TitleBar(),
            Expanded(
              child: AnimatedContainer(
                key: const ValueKey('ground'),
                duration: theme.motion.toneGround,
                curve: theme.motion.soft,
                color: theme.colors.bg,
                child: body,
              ),
            ),
            ?footer,
          ],
        ),
        const Positioned.fill(child: WindowResizeEdges()),
      ],
    );
  }
}
