import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The most room that the lines of a list may take.
///
/// Unlike with a `ConstrainedBox`, who asks how wide [child] would be, as a
/// popover, hears of its scrollbar too when it is higher than [maxHeight].
class ChoiceListRoom extends SingleChildRenderObjectWidget {
  /// Creates the room of [child].
  const ChoiceListRoom({
    required this.maxWidth,
    required this.maxHeight,
    required Widget super.child,
    super.key,
  });

  /// The most width.
  final double maxWidth;

  /// The most height.
  final double maxHeight;

  BoxConstraints get _most {
    return BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight);
  }

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderChoiceListRoom(additionalConstraints: _most);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderChoiceListRoom).additionalConstraints = _most;
  }
}

class _RenderChoiceListRoom extends RenderConstrainedBox {
  _RenderChoiceListRoom({required super.additionalConstraints});

  @override
  double computeMaxIntrinsicWidth(double height) {
    return super.computeMaxIntrinsicWidth(
      min(height, additionalConstraints.maxHeight),
    );
  }
}
