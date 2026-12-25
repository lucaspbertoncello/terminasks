import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/item/agenda_grip.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_box.dart';
import 'package:terminasks/ui/agenda/item/block_text.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Where each thing of a block of one size goes.
final class AgendaBlockPlaces {
  /// Counts the places in a block of [size] on the screen of [metrics].
  AgendaBlockPlaces(this.size, this.metrics) : text = blockText(size.height);

  /// From the sides of the block to what is in it.
  static const double sides = 9;

  static const double _top = 5;
  static const double _boxTop = 7.5;
  static const double _gap = 8;

  // Inside its sides, a block this wide or less has no box, or only the mark of
  // an extreme.
  static const double _boxless = 104;
  static const double _markOnly = 200;

  /// The size of the block.
  final Size size;

  /// The measures of the screen.
  final TerminalMetrics metrics;

  /// How the title is laid.
  final ({bool isShort, int lines}) text;

  /// Whether the block is wide enough for the box.
  bool get hasBox => size.width - 2 * sides > _boxless;

  /// Whether there is room for the `!` of an extreme only.
  bool get isMarkOnly => size.width - 2 * sides <= _markOnly;

  /// What can be clicked of the box, or null when there is none.
  Rect? get boxArea {
    if (!hasBox) {
      return null;
    }
    final top = text.isShort
        ? metrics.snap((size.height - AgendaTaskBox.side) / 2)
        : metrics.snap(_boxTop);
    const reach = AgendaTaskBox.reach;
    return Rect.fromLTWH(
      metrics.snap(sides) - metrics.snap(reach),
      top - metrics.snap(reach),
      metrics.snap(AgendaTaskBox.area),
      metrics.snap(AgendaTaskBox.area),
    );
  }

  /// Where the tag and the title are.
  Rect get textArea {
    const line = TerminalTypography.blockLine;
    final left = sides + (hasBox ? AgendaTaskBox.side + _gap : 0);
    final (:isShort, :lines) = text;
    final top = isShort ? (size.height - line) / 2 : _top;
    return Rect.fromLTWH(
      metrics.snap(left),
      metrics.snap(top),
      max(0, size.width - left - sides),
      metrics.snap(isShort ? line : line * lines),
    );
  }

  /// Whether [at] is on the strip of the grip.
  bool isOnGrip(Offset at) {
    return at.dy >= size.height - metrics.snap(AgendaGrip.height);
  }
}
