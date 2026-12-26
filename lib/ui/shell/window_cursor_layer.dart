import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/shell/window_cursor_provider.dart';

/// Gives the mouse the cursor of [windowCursorProvider] over the whole window,
/// [child]. Everything else of the mouse goes through it.
class WindowCursorLayer extends ConsumerWidget {
  /// Creates the layer over [child].
  const WindowCursorLayer({required this.child, super.key});

  /// The window.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cursor = ref.watch(windowCursorProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (cursor != null)
          MouseRegion(
            cursor: cursor,
            opaque: false,
            hitTestBehavior: HitTestBehavior.translucent,
          ),
      ],
    );
  }
}
