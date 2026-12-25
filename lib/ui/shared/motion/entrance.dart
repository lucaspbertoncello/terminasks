import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/motion/curve_after.dart';
import 'package:terminasks/ui/shared/motion/hidden_window.dart';

/// Brings something in each time its [cue] changes, and not when it is first
/// shown.
///
/// With the window hidden, or in no time, it is in its place at once.
class Entrance<T extends Object> extends StatefulWidget {
  /// Creates the entrance of what [builder] draws.
  const Entrance({
    required this.cue,
    required this.duration,
    required this.builder,
    this.delay = Duration.zero,
    this.curve = Curves.linear,
    this.isNew = false,
    super.key,
  });

  /// What it is about: another one comes in.
  final T cue;

  /// What it waits before it comes in.
  final Duration delay;

  /// How long it takes to come in, after the [delay].
  final Duration duration;

  /// How it goes along the way.
  final Curve curve;

  /// Whether it also comes in when it is first shown.
  final bool isNew;

  /// Draws it with the way it has gone, from 0 to 1, and with the cue there was
  /// before this one, which is null in the first one.
  final Widget Function(Animation<double> way, T? before) builder;

  @override
  State<Entrance<T>> createState() => _EntranceState<T>();
}

class _EntranceState<T extends Object> extends State<Entrance<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  late final HiddenWindow _window;

  T? _before;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(vsync: this, value: 1);
    _window = HiddenWindow(onHide: () => _clock.value = 1);
    if (widget.isNew) {
      _comeIn();
    }
  }

  @override
  void didUpdateWidget(Entrance<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cue != oldWidget.cue) {
      _before = oldWidget.cue;
      _comeIn();
    }
  }

  @override
  void dispose() {
    _window.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Entrance(:delay, :duration, :curve) = widget;
    final way = CurveTween(curve: curveAfter(delay, duration, curve));
    return widget.builder(_clock.drive(way), _before);
  }

  void _comeIn() {
    if (_window.isHidden) {
      _clock.value = 1;
    } else {
      _clock
        ..duration = widget.delay + widget.duration
        ..forward(from: 0);
    }
  }
}
