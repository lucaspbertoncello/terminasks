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

  /// The button of the notes, when there is one.
  notes,

  /// The switch of the tone.
  tone,
}

/// Puts the parts of the status bar one after the other, and the button of the
/// notes and the switch of the tone at the right side.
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
  static const double _beforeTone = 0.4;

  @override
  void performLayout(Size size) {
    final gap = _gap * metrics.smallCharacter;
    final free = BoxConstraints.loose(size);
    final tone = layoutChild(StatusBarPart.tone, free);
    final toneLeft = metrics.snap(size.width - tone.width);
    _place(StatusBarPart.tone, toneLeft, size, tone);
    var lastLeft = toneLeft;
    if (hasChild(StatusBarPart.notes)) {
      final notes = layoutChild(StatusBarPart.notes, free);
      final notesEnd =
          size.width - toneWidth - _beforeTone * metrics.smallCharacter;
      lastLeft = notesEnd - notes.width;
      _place(StatusBarPart.notes, lastLeft, size, notes);
    }
    // What is left for the others.
    final end = lastLeft - gap;

    final mode = layoutChild(StatusBarPart.mode, free);
    _place(StatusBarPart.mode, 0, size, mode);
    final clockLeft = modeWidth + gap;
    final clock = layoutChild(StatusBarPart.clock, free);
    _place(StatusBarPart.clock, clockLeft, size, clock);

    final messageLeft = clockLeft + clock.width + gap;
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
        BoxConstraints.tight(Size(max(0, right - hintsLeft), mode.height)),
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
