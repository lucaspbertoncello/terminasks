import 'package:flutter/animation.dart';

/// How long each movement of the app takes, and its curve.
final class TerminalMotion {
  /// Creates the durations; all of them are zero when motion is reduced.
  const TerminalMotion({required this._isReduced});

  final bool _isReduced;

  /// The colors of what is under the mouse.
  Duration get hover => _milliseconds(140);

  /// The ground and the border of a button.
  Duration get button => _milliseconds(160);

  /// The ground of the mode block in the status bar.
  Duration get modeGround => _milliseconds(200);

  /// The grounds of the app when the tone changes.
  Duration get toneGround => _milliseconds(300);

  /// The knob of the tone switch.
  Duration get toneKnob => _milliseconds(320);

  /// The curve of colors: the `ease` of CSS.
  Curve get soft => Curves.ease;

  /// The curve of what changes place: leaves fast and lands slowly.
  Curve get glide => const Cubic(0.16, 1, 0.3, 1);

  Duration _milliseconds(int milliseconds) {
    return _isReduced ? Duration.zero : Duration(milliseconds: milliseconds);
  }
}
