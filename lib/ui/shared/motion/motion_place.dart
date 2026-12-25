import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

/// Gives a name to the place of [child]. Without a [MotionPlaces] above, it
/// does nothing.
///
/// While the place slides, the [child] is seen on its way, and takes the mouse
/// there. It should be a [RepaintBoundary]: only its place is painted then.
class MotionPlace extends SingleChildRenderObjectWidget {
  /// Creates the place called [name].
  const MotionPlace({required this.name, super.child, super.key});

  /// What the place is called, such as `card:` and the id of a task. When two
  /// have the same name, it is of the one that came last.
  final String name;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderMotionPlace(name, MotionPlaces.maybeOf(context));
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderMotionPlace).update(
      name,
      MotionPlaces.maybeOf(context),
    );
  }
}

class _RenderMotionPlace extends RenderProxyBox {
  _RenderMotionPlace(this._name, this._places);

  String _name;
  MotionPlacesState? _places;

  void update(String name, MotionPlacesState? places) {
    if (name == _name && places == _places) {
      return;
    }
    _places?.remove(_name, this);
    _name = name;
    _places = places;
    if (attached) {
      places?.add(name, this);
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _places?.add(_name, this);
  }

  @override
  void detach() {
    _places?.remove(_name, this);
    super.detach();
  }

  @override
  void performLayout() {
    final before = hasSize ? size : null;
    super.performLayout();
    if (size != before) {
      _places?.tellResized();
    }
  }

  Offset get _shift => _places?.shiftOf(this) ?? Offset.zero;

  @override
  void paint(PaintingContext context, Offset offset) {
    _places?.aim(this);
    super.paint(context, offset + _shift);
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final Offset(:dx, :dy) = _shift;
    transform.translateByDouble(dx, dy, 0, 1);
  }

  /// It may be seen out of its size: only what is in it knows whether it is
  /// hit.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    return hitTestChildren(result, position: position);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return result.addWithPaintOffset(
      offset: _shift,
      position: position,
      hitTest: (result, position) =>
          super.hitTestChildren(result, position: position),
    );
  }
}
