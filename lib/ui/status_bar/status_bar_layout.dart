import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// The parts of the status bar, from left to right.
enum StatusBarPart {
  /// The mode of the keys.
  mode,

  /// The day and the time.
  clock,

  /// What there is to say.
  message,

  /// The keys most used, which a narrow bar does not have.
  hints,

  /// The line where a command is written, when it is open. It is there in place
  /// of the clock, the message and the hints.
  line,

  /// The button that downloads a new version, when there is one.
  newVersion,

  /// The button of the notes, when there is one.
  notes,

  /// The switch of the tone.
  tone,
}

/// Puts the parts of the status bar one after the other, and the buttons and
/// the switch of the tone at the right side.
///
/// The places are counted in exact pixels, as today's app lays them out, and
/// only then moved to whole ones. The message keeps its gaps when it is empty.
/// The line of the hints moves its own, from the exact place where it starts.
class StatusBarLayout extends MultiChildLayoutDelegate {
  /// Creates the layout of a bar whose mode is [modeWidth] wide, and the switch
  /// of the tone [toneWidth], before the rounding.
  StatusBarLayout(
    this.metrics, {
    required this.modeWidth,
    required this.toneWidth,
  });

  /// The measures of the screen.
  final TerminalMetrics metrics;

  /// How wide the block of the mode is.
  final double modeWidth;

  /// How wide the switch of the tone is.
  final double toneWidth;

  // Between the parts, in characters.
  static const double _gap = 1.6;
  static const double _betweenButtons = 0.4;

  @override
  void performLayout(Size size) {
    final gap = _gap * metrics.smallCharacter;
    final free = BoxConstraints.loose(size);
    final tone = layoutChild(StatusBarPart.tone, free);
    final toneLeft = metrics.snap(size.width - tone.width);
    _place(StatusBarPart.tone, toneLeft, size, tone);
    // What is left for the others.
    final end = _layOutButtons(size, toneLeft: toneLeft) - gap;

    final mode = layoutChild(StatusBarPart.mode, free);
    _place(StatusBarPart.mode, 0, size, mode);
    final start = modeWidth + gap;
    if (hasChild(StatusBarPart.line)) {
      _layOutLine(size, start: start, end: end);
    } else {
      _layOutWords(size, start: start, end: end, height: mode.height);
    }
  }

  /// Puts the buttons that the bar has before the switch of the tone, from
  /// right to left, and returns where the first one starts.
  double _layOutButtons(Size size, {required double toneLeft}) {
    var lastLeft = toneLeft;
    var exactLeft = size.width - toneWidth;
    for (final part in [StatusBarPart.notes, StatusBarPart.newVersion]) {
      if (hasChild(part)) {
        final button = layoutChild(part, BoxConstraints.loose(size));
        exactLeft -= _betweenButtons * metrics.smallCharacter + button.width;
        lastLeft = exactLeft;
        _place(part, lastLeft, size, button);
      }
    }
    return lastLeft;
  }

  /// Puts the line where a command is written in all that is between [start]
  /// and [end].
  void _layOutLine(Size size, {required double start, required double end}) {
    final width = max(0.0, metrics.snap(end) - metrics.snap(start));
    final line = layoutChild(
      StatusBarPart.line,
      BoxConstraints(minWidth: width, maxWidth: width, maxHeight: size.height),
    );
    _place(StatusBarPart.line, start, size, line);
  }

  /// Puts the clock, the message and the hints, which are [height] high, one
  /// after the other between [start] and [end].
  void _layOutWords(
    Size size, {
    required double start,
    required double end,
    required double height,
  }) {
    final gap = _gap * metrics.smallCharacter;
    final clock = layoutChild(StatusBarPart.clock, BoxConstraints.loose(size));
    _place(StatusBarPart.clock, start, size, clock);

    final messageLeft = start + clock.width + gap;
    final message = layoutChild(
      StatusBarPart.message,
      BoxConstraints(maxWidth: max(0, end - messageLeft)),
    );
    _place(StatusBarPart.message, messageLeft, size, message);

    if (hasChild(StatusBarPart.hints)) {
      final hintsLeft = messageLeft + message.width + gap;
      final right = metrics.snap(end);
      final hints = layoutChild(
        StatusBarPart.hints,
        BoxConstraints.tight(Size(max(0, right - hintsLeft), height)),
      );
      positionChild(
        StatusBarPart.hints,
        Offset(right - hints.width, _topOf(hints, size)),
      );
    }
  }

  /// Puts [part], which has the size [own], at [left] and in the middle of the
  /// height of [bar].
  void _place(StatusBarPart part, double left, Size bar, Size own) {
    positionChild(part, Offset(metrics.snap(left), _topOf(own, bar)));
  }

  double _topOf(Size own, Size bar) {
    return metrics.snap((bar.height - own.height) / 2);
  }

  @override
  bool shouldRelayout(StatusBarLayout oldDelegate) {
    return metrics != oldDelegate.metrics ||
        modeWidth != oldDelegate.modeWidth ||
        toneWidth != oldDelegate.toneWidth;
  }
}
