import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Where a box of the week strip starts and how wide it is.
typedef WeekPlace = ({double left, double width});

/// Where each box of the week strip is, counted from its left side.
///
/// The places are counted in exact pixels, as today's app lays them out, and
/// only then is each side moved to a whole one: rounding each width by itself
/// would carry the error on to the days after it.
final class WeekLayout {
  /// The places for a week with today at [todayIndex], from 0 to 6, or without
  /// it when that is null.
  factory WeekLayout(
    TerminalMetrics metrics, {
    required int? todayIndex,
    required bool isCompact,
  }) {
    var end = 0.0;
    WeekPlace place(double gap, double width) {
      final start = end + gap;
      end = start + width;
      final left = metrics.snap(start);
      return (left: left, width: metrics.snap(end) - left);
    }

    final arrowGap = _arrowGap * metrics.bodyCharacter;
    final previous = place(0, _arrowSide);
    final tabs = [
      for (var index = 0; index < DateTime.daysPerWeek; index++)
        place(
          index == 0 ? arrowGap : _dayGap,
          _tabWidth(
            metrics,
            isToday: index == todayIndex,
            isCompact: isCompact,
          ),
        ),
    ];
    final next = place(arrowGap, _arrowSide);
    return WeekLayout._(previous, tabs, next, metrics.snap(end));
  }

  const WeekLayout._(this.previous, this.tabs, this.next, this.width);

  /// The height of the strip.
  static const double height = 28;

  /// The side of the dot of a day.
  static const double dotSide = 6;

  /// The radius of the corners of a tab, of the marker behind it and of a
  /// button.
  static const double corner = 4;

  // The side of the buttons of the week before and after.
  static const double _arrowSide = 28;

  // Between a button and the days, in characters.
  static const double _arrowGap = 0.5;
  static const double _dayGap = 2;

  // In characters, too.
  static const double _padding = 1.1;
  static const double _compactPadding = 0.6;
  static const double _partGap = 0.7;

  // As `qui`, the number of a day and the star of today.
  static const int _nameLetters = 3;
  static const int _numberLetters = 2;
  static const int _starLetters = 1;

  /// The button of the week before.
  final WeekPlace previous;

  /// The tabs of the seven days, from Monday.
  final List<WeekPlace> tabs;

  /// The button of the week after.
  final WeekPlace next;

  /// The width of the whole strip.
  final double width;

  /// The room at each side inside a tab.
  static double paddingOf(TerminalMetrics metrics, {required bool isCompact}) {
    final characters = isCompact ? _compactPadding : _padding;
    return characters * metrics.bodyCharacter;
  }

  /// The room between the name, the number and the dot of a tab.
  static double partGapOf(TerminalMetrics metrics) {
    return _partGap * metrics.bodyCharacter;
  }

  /// The dot takes its room even on a day that has none.
  static double _tabWidth(
    TerminalMetrics metrics, {
    required bool isToday,
    required bool isCompact,
  }) {
    final star = isToday ? _starLetters : 0;
    final name = (isCompact ? 0 : _nameLetters) + star;
    final gaps = name == 0 ? 1 : 2;
    return 2 * paddingOf(metrics, isCompact: isCompact) +
        (name + _numberLetters) * metrics.bodyCharacter +
        gaps * partGapOf(metrics) +
        dotSide;
  }
}
