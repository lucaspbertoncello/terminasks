import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

/// What may drag the window or its edges. The trackpad is left out: there, two
/// fingers scroll. Its click arrives as a mouse.
const Set<PointerDeviceKind> windowDragDevices = {
  PointerDeviceKind.mouse,
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
};

/// The place that moves the window when dragged, and that maximizes or restores
/// it with a double click.
///
/// It goes behind what is clicked, never around it: waiting for the second
/// click, it would hold every click inside it for 300 ms.
class WindowDragArea extends ConsumerWidget {
  /// Creates an area that takes all the room it is given.
  const WindowDragArea({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(appWindowProvider);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      supportedDevices: windowDragDevices,
      onPanStart: (_) => window.startDragging(),
      onDoubleTap: window.toggleMaximized,
    );
  }
}
