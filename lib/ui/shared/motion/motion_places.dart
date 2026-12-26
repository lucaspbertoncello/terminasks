import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/motion/motion_slides.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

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

/// Finds a place by its name, and slides it to another slot. It answers once
/// the window is laid out, also while it is being painted.
class MotionPlacesState extends State<MotionPlaces>
    with TickerProviderStateMixin {
  final Map<String, RenderBox> _boxes = {};
  // Where a name was seen, for the box that takes it in the next layout.
  final Map<String, ({Rect from, Duration duration})> _carried = {};
  // Who waits for a name to be without a place.
  final Map<String, Completer<void>> _awaited = {};
  late final MotionSlides _slides = MotionSlides(this);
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

  /// How large [name] is. Null when it is not there.
  Size? sizeOf(String name) {
    final box = _boxes[name];
    return box != null && box.hasSize ? box.size : null;
  }

  /// Where [name] is seen, in the window: away from its slot while it slides to
  /// it. Null when it is not there.
  Rect? shownOf(String name) {
    final box = _boxes[name];
    return box == null ? null : slotOf(name)?.shift(_slides.shiftOf(box));
  }

  /// Ends once there is no place called [name], and at once when there is none
  /// already. A name that another box takes in the same frame goes on.
  Future<void> gone(String name) {
    if (!_boxes.containsKey(name)) {
      return Future.value();
    }
    return (_awaited[name] ??= Completer<void>()).future;
  }

  /// Takes each place of [from] from where it was seen, in the window, to the
  /// slot that the next layout gives it, in [duration].
  ///
  /// What gets the name of one of them only in that layout does not slide,
  /// unless it is also told to [carry].
  void slide(Map<String, Rect> from, Duration duration) {
    from.keys.forEach(_carried.remove);
    _slides.start(
      {
        for (final MapEntry(key: name, value: seen) in from.entries)
          ?_boxes[name]: seen.topLeft,
      },
      duration: duration,
      curve: TerminalTheme.of(context).motion.glide,
    );
  }

  /// Takes what gets [name] in the next layout from where the name is seen now
  /// to its slot, in [duration]. It is for a thing that is built again
  /// elsewhere, as a card in another column.
  void carry(String name, Duration duration) {
    final from = shownOf(name);
    if (from == null) {
      return;
    }
    _carried[name] = (from: from, duration: duration);
    WidgetsBinding.instance.addPostFrameCallback((_) => _carried.remove(name));
  }

  /// How far from its slot [box] is seen now.
  Offset shiftOf(RenderBox box) => _slides.shiftOf(box);

  /// The window is laid out, and [box] is about to be painted.
  void aim(RenderBox box) => _slides.aim(box);

  /// Gives [name] to [box], also when another one still has it.
  void add(String name, RenderBox box) {
    _boxes[name] = box;
    if (_carried.remove(name) case (:final from, :final duration)?) {
      slide({name: from}, duration);
    }
  }

  /// Forgets [box], unless [name] is already of another one.
  void remove(String name, RenderBox box) {
    _slides.forget(box);
    if (_boxes[name] == box) {
      _boxes.remove(name);
      if (_awaited.containsKey(name)) {
        // What takes the name over may only come later in this same frame.
        scheduleMicrotask(() => _tellGone(name));
      }
    }
  }

  void _tellGone(String name) {
    if (!_boxes.containsKey(name)) {
      _awaited.remove(name)?.complete();
    }
  }

  /// A place has another size.
  void tellResized() => _resized.tell();

  @override
  void dispose() {
    _slides.dispose();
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
