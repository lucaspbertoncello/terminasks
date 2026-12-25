import 'package:flutter/widgets.dart';

/// Where named things are in the window, for what moves between them.
///
/// Each thing is a `MotionPlace` somewhere below.
class MotionPlaces extends StatefulWidget {
  /// Knows the places inside [child].
  const MotionPlaces({required this.child, super.key});

  /// What has the places.
  final Widget child;

  /// The places around [context], or null when nothing knows them there.
  static MotionPlacesState? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_PlacesScope>()?.places;
  }

  @override
  State<MotionPlaces> createState() => MotionPlacesState();
}

/// Finds a place by its name. It answers once the window is laid out, also
/// while it is being painted.
class MotionPlacesState extends State<MotionPlaces> {
  final Map<String, RenderBox> _boxes = {};
  final _Resized _resized = _Resized();

  /// Tells that one of the places changed its size. It does so while the window
  /// is being laid out: who hears it may only ask to be painted.
  Listenable get resized => _resized;

  /// Where the layout puts [name], in the window. Null when it is not there.
  Rect? slotOf(String name) {
    final box = _boxes[name];
    if (box == null || !box.hasSize) {
      return null;
    }
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// Where [name] is seen, in the window. Null when it is not there.
  ///
  /// Nothing is seen away from its slot yet.
  Rect? shownOf(String name) => slotOf(name);

  /// Gives [name] to [box], also when another one still has it.
  void add(String name, RenderBox box) => _boxes[name] = box;

  /// Forgets [box], unless [name] is already of another one.
  void remove(String name, RenderBox box) {
    if (_boxes[name] == box) {
      _boxes.remove(name);
    }
  }

  /// A place has another size.
  void tellResized() => _resized.tell();

  @override
  void dispose() {
    _resized.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _PlacesScope(places: this, child: widget.child);
  }
}

class _Resized extends ChangeNotifier {
  void tell() => notifyListeners();
}

class _PlacesScope extends InheritedWidget {
  const _PlacesScope({required this.places, required super.child});

  final MotionPlacesState places;

  @override
  bool updateShouldNotify(_PlacesScope oldWidget) => places != oldWidget.places;
}
