import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';
import 'package:terminasks/ui/board/form/pickers/hour_row.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The hours that a field offers. It opens with the chosen one in the middle,
/// or the first one after it, and later moves only when that one leaves the
/// view.
///
/// It is part of the field: a press on it does not take the focus away.
class HourList extends StatefulWidget {
  /// Creates the list of [options].
  const HourList({
    required this.semanticLabel,
    required this.options,
    required this.chosen,
    required this.blockStart,
    required this.onChoose,
    super.key,
  });

  /// The name the screen reader says.
  final String semanticLabel;

  /// The hours, in order.
  final List<ClockTime> options;

  /// The hour of the form; null when it was never set.
  final ClockTime? chosen;

  /// The start of the block, when the list says how long each hour makes it.
  final ClockTime? blockStart;

  /// Hears the hour that is pressed.
  final ValueChanged<ClockTime> onChoose;

  @override
  State<HourList> createState() => _HourListState();
}

class _HourListState extends State<HourList> {
  static const double _maxHeight = 208;
  static const double _padding = 4;

  ScrollController? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll ??= ScrollController(initialScrollOffset: _offsetInTheMiddle());
  }

  @override
  void didUpdateWidget(HourList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chosen != oldWidget.chosen) {
      _bringIntoView();
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  TerminalMetrics get _metrics => TerminalTheme.of(context).metrics;

  double get _length {
    return widget.options.length * HourRow.heightIn(_metrics) +
        2 * _metrics.snap(_padding);
  }

  double get _height => min(_metrics.snap(_maxHeight), _length);

  /// Where the line of the chosen hour starts, or of the first one after it.
  double? _lineTop() {
    final chosen = widget.chosen;
    if (chosen == null) {
      return null;
    }
    final index = widget.options.indexWhere((time) => !time.isBefore(chosen));
    return index < 0
        ? null
        : _metrics.snap(_padding) + index * HourRow.heightIn(_metrics);
  }

  double _offsetInTheMiddle() {
    final top = _lineTop() ?? 0;
    final middle = top - (_height - HourRow.heightIn(_metrics)) / 2;
    return _metrics.snap(middle).clamp(0, _length - _height);
  }

  void _bringIntoView() {
    final (scroll, top) = (_scroll, _lineTop());
    if (scroll == null || top == null) {
      return;
    }
    final bottom = top + HourRow.heightIn(_metrics);
    if (top < scroll.offset || bottom > scroll.offset + _height) {
      scroll.jumpTo(_offsetInTheMiddle());
    }
  }

  @override
  Widget build(BuildContext context) {
    final HourList(:blockStart, :chosen) = widget;
    return TextFieldTapRegion(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.semanticLabel,
        child: SizedBox(
          height: _height,
          child: TerminalScrollArea(
            controller: _scroll,
            padding: EdgeInsets.all(_metrics.snap(_padding)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final time in widget.options)
                  HourRow(
                    time,
                    key: ValueKey('time:$time'),
                    length: blockStart == null
                        ? null
                        : blockLength(blockStart, time),
                    isChosen: time == chosen,
                    onPressed: () => widget.onChoose(time),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
