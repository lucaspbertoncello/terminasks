import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';
import 'package:terminasks/ui/shared/scroll/shown_whole.dart';
import 'package:terminasks/ui/shared/scroll/sideways_scroll.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Scrolls the days of a week sideways between its two buttons when they do not
/// fit there. It fills the room between them.
///
/// The open day is brought whole into sight each time it changes, or its place
/// does; after that the days stay where the person takes them.
class WeekScroller extends StatefulWidget {
  /// Creates the scroll of [child].
  const WeekScroller({
    required this.layout,
    required this.monday,
    required this.openIndex,
    required this.room,
    required this.child,
    super.key,
  });

  /// How far above and below the strip the days are still drawn: up to the
  /// sides of the bar, for a tab that jumps and for the ring of the focus.
  static const double reach = 6;

  /// Where each day is in the strip.
  final WeekLayout layout;

  /// The first day of the week.
  final Day monday;

  /// Which of the days is open, from 0 to 6.
  final int openIndex;

  /// The width of the strip, with its two buttons.
  final double room;

  /// The days, in the places of [layout].
  final Widget child;

  @override
  State<WeekScroller> createState() => _WeekScrollerState();
}

class _WeekScrollerState extends State<WeekScroller> {
  final GlobalKey _days = GlobalKey();

  late final ScrollController _controller = ScrollController(
    initialScrollOffset: _nearestTo(0),
  );

  @override
  void didUpdateWidget(WeekScroller oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isSamePlace =
        widget.monday == oldWidget.monday &&
        widget.room == oldWidget.room &&
        listEquals(widget.layout.tabs, oldWidget.layout.tabs);
    if (isSamePlace && widget.openIndex == oldWidget.openIndex) {
      return;
    }
    if (isSamePlace && !TerminalTheme.of(context).motion.isReduced) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _slide());
    } else {
      _show();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final reach = metrics.snap(WeekScroller.reach);
    // Tab goes through all the days before the next button: by the places
    // alone, what is past the side of the room would come after it.
    return FocusTraversalGroup(
      child: SidewaysScroll(
        controller: _controller,
        padding: EdgeInsets.symmetric(vertical: reach),
        // The window is dragged by what is empty.
        hitTestBehavior: HitTestBehavior.deferToChild,
        child: SizedBox(
          key: _days,
          width: _length,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -_start,
                width: widget.layout.width,
                top: 0,
                bottom: 0,
                child: widget.child,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Where the room of the days starts in the strip.
  double get _start => widget.layout.previous.width;

  /// How wide the days are, with the room between them and the buttons.
  double get _length => widget.layout.next.left - _start;

  /// The scroll nearest to [pixels] that has the open day whole in sight, with
  /// the ring of its focus.
  double _nearestTo(double pixels) {
    final WeekScroller(:layout, :openIndex, :room) = widget;
    final seen = room - _start - layout.next.width;
    final ring = _metrics.snap(ShownWhole.ringRoom);
    final (:left, :width) = layout.tabs[openIndex];
    final atStart = left - _start - ring;
    final atEnd = left + width - _start + ring - seen;
    return min(max(pixels, atEnd), atStart).clamp(0, max(0, _length - seen));
  }

  TerminalMetrics get _metrics => TerminalTheme.of(context).metrics;

  /// Has the open day in sight in the frame that is being built.
  void _show() {
    final position = _controller.position;
    final place = _nearestTo(position.pixels);
    position.correctPixels(place);
    _days.currentContext?.findRenderObject()?.markNeedsLayout();
    // What was sliding would go on to where it was going.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && position.isScrollingNotifier.value) {
        position.jumpTo(place);
      }
    });
  }

  /// Slides to the open day beside its marker.
  void _slide() {
    if (!mounted) {
      return;
    }
    final TerminalThemeData(:motion) = TerminalTheme.of(context);
    final position = _controller.position;
    unawaited(
      position.animateTo(
        _nearestTo(position.pixels),
        duration: motion.dayIndicator,
        curve: motion.glide,
      ),
    );
  }
}
