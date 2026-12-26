import 'dart:async';
import 'dart:ui';

/// Tells when a click is the second of two on the same place, as a browser
/// counts them.
final class DoubleClick {
  // From one press to the other: the time, and how far on each axis.
  static const Duration _longest = Duration(milliseconds: 500);
  static const double _farthest = 2;

  // Runs from the first press for as long as a second one counts.
  Timer? _wait;
  Offset? _first;
  Offset? _pressed;
  bool _isSecond = false;

  /// The button went down at [place].
  void press(Offset place) {
    final first = _first;
    _pressed = place;
    _isSecond = first != null && _isClose(place - first);
    if (!_isSecond) {
      _forget();
      _wait = Timer(_longest, () => _first = null);
    }
  }

  /// The press became a click: whether it is the second one.
  bool release() {
    if (_isSecond) {
      _forget();
      return true;
    }
    // A first press held for too long is forgotten before it is released.
    _first = (_wait?.isActive ?? false) ? _pressed : null;
    return false;
  }

  /// The press did not become a click: it is not the first of two.
  void cancel() => _forget();

  /// Lets go of the time that runs.
  void dispose() => _forget();

  bool _isClose(Offset way) {
    return way.dx.abs() <= _farthest && way.dy.abs() <= _farthest;
  }

  void _forget() {
    _wait?.cancel();
    _first = null;
    _isSecond = false;
  }
}
