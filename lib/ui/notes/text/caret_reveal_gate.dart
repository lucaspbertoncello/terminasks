import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Keeps what is in [child] from scrolling what is around it to come into
/// sight, while [isShut].
///
/// Whoever scrolls it goes on: to stop the scroll that Flutter began would also
/// stop the one of the person.
class CaretRevealGate extends SingleChildRenderObjectWidget {
  /// Creates the gate around [child].
  const CaretRevealGate({
    required this.isShut,
    required Widget super.child,
    super.key,
  });

  /// Whether nobody in [child] may scroll now. Asked each time that somebody
  /// tries.
  final ValueGetter<bool> isShut;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderCaretRevealGate(isShut);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderCaretRevealGate).isShut = isShut;
  }
}

class _RenderCaretRevealGate extends RenderProxyBox {
  _RenderCaretRevealGate(this.isShut);

  ValueGetter<bool> isShut;

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    if (isShut()) {
      return;
    }
    super.showOnScreen(
      descendant: descendant,
      rect: rect,
      duration: duration,
      curve: curve,
    );
  }
}
