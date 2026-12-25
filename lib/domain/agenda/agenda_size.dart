import 'dart:convert';

import 'package:terminasks/domain/calendar/day.dart';

const int _standardHourHeight = 44;
const int _minHourHeight = 32;
const int _maxHourHeight = 96;
const double _openDayWeight = 1.7;
const int _widthDecimals = 3;

/// How big the hours and the days are. It does not change.
final class AgendaSize {
  const AgendaSize._(this.hourHeight, this.dayWidths);

  /// The size of what was saved. What cannot be read gives the standard one.
  factory AgendaSize.fromSaved({String? hourHeight, String? dayWidths}) {
    return AgendaSize._(_heightFrom(hourHeight), _widthsFrom(dayWidths));
  }

  /// Hours of 44 px, and the open day 1.7 times as wide as the others.
  static const AgendaSize standard = AgendaSize._(_standardHourHeight, null);

  /// How many pixels an hour takes.
  final int hourHeight;

  /// The share of each day, from Monday, or null when nobody dragged them.
  final List<double>? dayWidths;

  /// This size with hours of [height] pixels, rounded and from 32 to 96.
  AgendaSize withHourHeight(double height) {
    return AgendaSize._(_heightWithin(height), dayWidths);
  }

  /// This size with the seven days as wide as [pixels], each one kept over the
  /// average.
  AgendaSize withDayWidths(List<double> pixels) {
    final average = pixels.reduce((a, b) => a + b) / pixels.length;
    return AgendaSize._(
      hourHeight,
      List.unmodifiable([
        for (final width in pixels)
          double.parse((width / average).toStringAsFixed(_widthDecimals)),
      ]),
    );
  }

  /// The share of the width of the seven days, from Monday: the dragged ones
  /// or, without them, more for the day of [openDay].
  List<double> weightsFor(Day openDay) {
    return dayWidths ??
        [
          for (var day = DateTime.monday; day <= DateTime.sunday; day++)
            day == openDay.weekday ? _openDayWeight : 1,
        ];
  }

  /// The text in which [hourHeight] is saved.
  String get savedHourHeight => '$hourHeight';

  /// The text in which [dayWidths] are saved, empty when there are none.
  String get savedDayWidths => dayWidths == null ? '' : jsonEncode(dayWidths);

  @override
  bool operator ==(Object other) =>
      other is AgendaSize &&
      other.hourHeight == hourHeight &&
      other.savedDayWidths == savedDayWidths;

  @override
  int get hashCode => Object.hash(hourHeight, savedDayWidths);

  @override
  String toString() => 'AgendaSize($savedHourHeight, $savedDayWidths)';
}

// Zero is what today's app takes for nothing saved.
int _heightFrom(String? saved) {
  final height = double.tryParse(saved ?? '');
  if (height == null || height.isNaN || height == 0) {
    return _standardHourHeight;
  }
  return _heightWithin(height);
}

int _heightWithin(double height) {
  return height.clamp(_minHourHeight, _maxHourHeight).round();
}

List<double>? _widthsFrom(String? saved) {
  final Object? decoded;
  try {
    decoded = jsonDecode(saved ?? '');
  } on FormatException {
    return null;
  }
  if (decoded is! List<Object?> || decoded.length != DateTime.daysPerWeek) {
    return null;
  }
  final widths = [
    for (final width in decoded)
      if (width is num && width > 0 && width.isFinite) width.toDouble(),
  ];
  return widths.length == decoded.length ? List.unmodifiable(widths) : null;
}
