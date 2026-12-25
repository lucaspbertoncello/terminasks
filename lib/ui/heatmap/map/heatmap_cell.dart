import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';

/// One day of a heatmap in its place, with all that is drawn of it.
final class HeatmapCell {
  /// Reads [day] from [heatmap], once.
  HeatmapCell(
    Heatmap heatmap,
    this.day, {
    required this.column,
    required this.row,
  }) : _heatmap = heatmap,
       level = heatmap.levelOf(day),
       isFuture = heatmap.isFuture(day),
       isInStretch = heatmap.isInStretch(day),
       isToday = day == heatmap.today,
       isOpen = day == heatmap.openDay;

  final Heatmap _heatmap;

  /// The day.
  final Day day;

  /// The week of the year where it is, from 0.
  final int column;

  /// Its day of the week, from 0, Monday.
  final int row;

  /// The level of its color, from 0 to 4.
  final int level;

  /// Whether it has not come yet.
  final bool isFuture;

  /// Whether it is among the ones that the unit covers around the open day.
  final bool isInStretch;

  /// Whether it is today.
  final bool isToday;

  /// Whether it is the day that is open.
  final bool isOpen;

  /// What it tells. Only who reads the screen aloud asks for all of them.
  late final String text = _heatmap.textOf(day);
}
