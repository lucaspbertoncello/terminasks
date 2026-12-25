import 'dart:math';

import 'package:terminasks/domain/agenda/day_span.dart';

/// Blocks that overlap share the width: this one starts in `lane`, of
/// `laneCount`, and takes `laneSpan` of them.
typedef LaneShare = ({int lane, int laneCount, int laneSpan});

/// The share of a block that has the day to itself.
const LaneShare wholeDay = (lane: 0, laneCount: 1, laneSpan: 1);

typedef _Entry<T> = ({T item, DaySpan span, int index});

/// Gives each item its lane: by the start and, among equals, the longest first
/// and then in the order in which they came.
///
/// A block grows to the right while nothing of its group is in the way.
List<({T item, DaySpan span, LaneShare share})> packLanes<T>(
  Iterable<({T item, DaySpan span})> items,
) {
  final sorted = <_Entry<T>>[
    for (final (index, entry) in items.indexed)
      (item: entry.item, span: entry.span, index: index),
  ]..sort(_compare);
  final packed = <({T item, DaySpan span, LaneShare share})>[];
  final group = <({_Entry<T> entry, int lane})>[];
  final laneEnds = <int>[];
  var reach = 0;
  void close() {
    for (final (:entry, :lane) in group) {
      final share = (
        lane: lane,
        laneCount: laneEnds.length,
        laneSpan: _laneSpan(group, entry.span, lane, laneEnds.length),
      );
      packed.add((item: entry.item, span: entry.span, share: share));
    }
    group.clear();
    laneEnds.clear();
  }

  for (final entry in sorted) {
    if (group.isNotEmpty && entry.span.start >= reach) {
      close();
    }
    final lane = _takeLane(laneEnds, entry.span);
    reach = group.isEmpty ? entry.span.end : max(reach, entry.span.end);
    group.add((entry: entry, lane: lane));
  }
  close();
  return packed;
}

// The sort of Dart may swap equals in a long list: the index settles them.
int _compare<T>(_Entry<T> a, _Entry<T> b) {
  if (a.span.start != b.span.start) {
    return a.span.start.compareTo(b.span.start);
  }
  if (a.span.end != b.span.end) {
    return b.span.end.compareTo(a.span.end);
  }
  return a.index.compareTo(b.index);
}

// The first lane that is free when the block starts, or a new one.
int _takeLane(List<int> laneEnds, DaySpan span) {
  final free = laneEnds.indexWhere((end) => end <= span.start);
  if (free < 0) {
    laneEnds.add(span.end);
    return laneEnds.length - 1;
  }
  laneEnds[free] = span.end;
  return free;
}

int _laneSpan<T>(
  List<({_Entry<T> entry, int lane})> group,
  DaySpan span,
  int lane,
  int laneCount,
) {
  var next = lane + 1;
  while (next < laneCount &&
      !group.any(
        (other) => other.lane == next && _cross(other.entry.span, span),
      )) {
    next++;
  }
  return next - lane;
}

bool _cross(DaySpan a, DaySpan b) => a.start < b.end && b.start < a.end;
