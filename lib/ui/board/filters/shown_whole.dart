import 'package:flutter/widgets.dart';

/// Rolls what [child] is in until all of it is seen, with room around it for
/// the ring of the focus, and at once: when the focus arrives in it, and when
/// [isOpen] turns true, as its list opens.
class ShownWhole extends StatefulWidget {
  /// Creates the watch over [child].
  const ShownWhole({required this.child, this.isOpen = false, super.key});

  /// The room that the ring of the focus takes around a box.
  static const double ringRoom = 4;

  /// Whether the list of [child] is open.
  final bool isOpen;

  /// What is to be seen.
  final Widget child;

  @override
  State<ShownWhole> createState() => _ShownWholeState();
}

class _ShownWholeState extends State<ShownWhole> {
  @override
  void didUpdateWidget(ShownWhole oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      // A list may be opened with no focus, and nothing scrolls in a build.
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (isHere) {
        if (isHere) {
          _show();
        }
      },
      child: widget.child,
    );
  }

  void _show() {
    if (!mounted) {
      return;
    }
    final box = context.findRenderObject();
    box?.showOnScreen(rect: box.paintBounds.inflate(ShownWhole.ringRoom));
  }
}
