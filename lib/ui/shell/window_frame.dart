import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/focus/keyboard_focus_ring.dart';
import 'package:terminasks/ui/shared/tooltip/escape_through_tooltips.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/window/title_bar.dart';
import 'package:terminasks/ui/window/window_resize_edges.dart';

/// What every screen of the app has around it: the bar at the top, the ground
/// and the edges that resize the window.
///
/// Lists and tooltips open over all of it, Escape goes through the tooltips,
/// and the focus ring follows the keyboard.
class WindowFrame extends StatelessWidget {
  /// Creates a frame around [body] that fills the window.
  const WindowFrame({
    required this.body,
    this.titleContent,
    this.side,
    this.footer,
    this.layers = const [],
    super.key,
  });

  /// What goes between the bar at the top and the [footer], over the ground.
  final Widget body;

  /// What goes in the bar at the top, beside the brand.
  final Widget? titleContent;

  /// What goes at the right side of the body and over it, as high as it is. Its
  /// shadow falls on the bar at the top, and goes under the [footer].
  final Widget? side;

  /// The bar at the bottom, when there is one.
  final Widget? footer;

  /// What goes over the whole window, bars too, from the bottom to the top. Only
  /// the edges that resize are above.
  final List<Widget> layers;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return KeyboardFocusRing(
      child: EscapeThroughTooltips(
        child: Overlay.wrap(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TitleBar(content: titleContent),
                  Expanded(
                    child: AnimatedContainer(
                      key: const ValueKey('ground'),
                      duration: theme.motion.toneGround,
                      curve: theme.motion.soft,
                      color: theme.colors.bg,
                      child: Stack(
                        fit: StackFit.expand,
                        // The shadow of the side goes out of the body.
                        clipBehavior: Clip.none,
                        children: [
                          body,
                          Align(alignment: Alignment.topRight, child: side),
                        ],
                      ),
                    ),
                  ),
                  ?footer,
                ],
              ),
              ...layers,
              const Positioned.fill(child: WindowResizeEdges()),
            ],
          ),
        ),
      ),
    );
  }
}
