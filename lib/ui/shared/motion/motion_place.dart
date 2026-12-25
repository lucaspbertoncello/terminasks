import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

/// Gives a name to the place of [child]. Without a [MotionPlaces] above, it
/// does nothing.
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
}
