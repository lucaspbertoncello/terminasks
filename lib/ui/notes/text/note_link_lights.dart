import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// How much each link of a note that is being written is lit by the mouse, from
/// 0 to 1. One goes out while another lights up.
class NoteLinkLights extends ChangeNotifier {
  /// Creates the lights, all of them out.
  NoteLinkLights(TickerProvider vsync)
    : _change = AnimationController(vsync: vsync, value: 1) {
    _change.addListener(notifyListeners);
  }

  // From how each one was to how it is.
  final AnimationController _change;
  Curve _curve = Curves.linear;
  Map<int, double> _before = const {};
  int? _lit;

  /// How much the link number [link] is lit now.
  double of(int link) {
    final before = _before[link] ?? 0;
    final after = link == _lit ? 1 : 0;
    return before + (after - before) * _curve.transform(_change.value);
  }

  /// Lights up only the link number [link], or none, in [duration].
  void light(int? link, {required Duration duration, required Curve curve}) {
    if (link == _lit) {
      return;
    }
    _before = {
      for (final known in {..._before.keys, ?_lit})
        if (of(known) case final light when light > 0) known: light,
    };
    _lit = link;
    _curve = curve;
    _change
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _change.dispose();
    super.dispose();
  }
}
