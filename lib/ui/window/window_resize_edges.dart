import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/window/app_window.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';
import 'package:terminasks/ui/window/window_drag_area.dart';

/// The strips along the window that resize it, stacked over the whole app.
///
/// Only the ones the system does not take care of once its title bar is gone.
class WindowResizeEdges extends ConsumerWidget {
  /// Creates the strips, which let everything between them be clicked.
  const WindowResizeEdges({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edges = switch (defaultTargetPlatform) {
      TargetPlatform.windows => const [
        WindowEdge.top,
        WindowEdge.topLeft,
        WindowEdge.topRight,
      ],
      TargetPlatform.linux => WindowEdge.values,
      _ => const <WindowEdge>[],
    };
    return ValueListenableBuilder(
      valueListenable: ref.watch(appWindowProvider).isMaximized,
      builder: (_, isMaximized, _) => Stack(
        children: [
          if (!isMaximized)
            for (final edge in edges) _ResizeStrip(edge),
        ],
      ),
    );
  }
}

/// The strip of one edge, or the square of one corner.
class _ResizeStrip extends ConsumerWidget {
  const _ResizeStrip(this.edge);

  static const double _thickness = 6;

  final WindowEdge edge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(appWindowProvider);
    final thickness = TerminalTheme.of(context).metrics.snap(_thickness);
    final (:x, :y, :cursor) = _placeOf(edge);
    return Positioned(
      left: _inset(x, from: -1, thickness: thickness),
      right: _inset(x, from: 1, thickness: thickness),
      top: _inset(y, from: -1, thickness: thickness),
      bottom: _inset(y, from: 1, thickness: thickness),
      width: x == 0 ? null : thickness,
      height: y == 0 ? null : thickness,
      child: MouseRegion(
        cursor: cursor,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          supportedDevices: windowDragDevices,
          onPanStart: (_) => window.startResizing(edge),
        ),
      ),
    );
  }
}

/// How far a strip stays from the side [from] (-1 or 1) of the window: against
/// it when [place] is that side, a corner away when it runs between the two,
/// and free when it is on the other.
double? _inset(int place, {required int from, required double thickness}) {
  if (place == 0) {
    return thickness;
  }
  return place == from ? 0 : null;
}

/// Where [edge] is, from -1 (left, top) to 1 (right, bottom), and the cursor
/// over it.
({int x, int y, MouseCursor cursor}) _placeOf(WindowEdge edge) {
  return switch (edge) {
    WindowEdge.top => (x: 0, y: -1, cursor: SystemMouseCursors.resizeUp),
    WindowEdge.topLeft => (
      x: -1,
      y: -1,
      cursor: SystemMouseCursors.resizeUpLeft,
    ),
    WindowEdge.topRight => (
      x: 1,
      y: -1,
      cursor: SystemMouseCursors.resizeUpRight,
    ),
    WindowEdge.left => (x: -1, y: 0, cursor: SystemMouseCursors.resizeLeft),
    WindowEdge.right => (x: 1, y: 0, cursor: SystemMouseCursors.resizeRight),
    WindowEdge.bottom => (x: 0, y: 1, cursor: SystemMouseCursors.resizeDown),
    WindowEdge.bottomLeft => (
      x: -1,
      y: 1,
      cursor: SystemMouseCursors.resizeDownLeft,
    ),
    WindowEdge.bottomRight => (
      x: 1,
      y: 1,
      cursor: SystemMouseCursors.resizeDownRight,
    ),
  };
}
