import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/filters/filter_box.dart';
import 'package:terminasks/ui/board/filters/release_list_focus.dart';
import 'package:terminasks/ui/shared/scroll/shown_whole.dart';
import 'package:terminasks/ui/shared/scroll/sideways_scroll.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Rolls the line of the filters sideways when it does not fit in its room.
///
/// What scrolls is cut at the right side of the room, and a ring of the focus
/// away from the others.
///
/// Tab goes through all of it before what is around: by the places alone, what
/// is past the side of the room would come after what stands there.
class FilterScroller extends StatefulWidget {
  /// Creates the line of [child].
  const FilterScroller({
    required this.onUserScroll,
    required this.child,
    super.key,
  });

  /// Hears the person scroll the line, which closes the open list. The focus
  /// that was on the list is let go before.
  final VoidCallback onUserScroll;

  /// What may be wider than the room.
  final Widget child;

  @override
  State<FilterScroller> createState() => _FilterScrollerState();
}

class _FilterScrollerState extends State<FilterScroller> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final ring = metrics.snap(ShownWhole.ringRoom);
    // As high as the line: what the ring needs is taken from around it.
    return FocusTraversalGroup(
      child: SizedBox(
        height: metrics.snap(FilterBox.height),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -ring,
              top: -ring,
              right: 0,
              bottom: -ring,
              child: NotificationListener<UserScrollNotification>(
                onNotification: _hearScroll,
                child: SidewaysScroll(
                  controller: _controller,
                  padding: EdgeInsets.all(ring),
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _hearScroll(UserScrollNotification scroll) {
    // Deeper are the scrolls of the search and of the open list.
    if (scroll.depth == 0 && scroll.direction != ScrollDirection.idle) {
      releaseListFocus();
      widget.onUserScroll();
    }
    return false;
  }
}
