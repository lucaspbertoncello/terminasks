import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/ui/board/cursor/cursor_painter.dart';
import 'package:terminasks/ui/board/cursor/cursor_rest.dart';
import 'package:terminasks/ui/shared/motion/hidden_window.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The cursor of the keyboard: a frame around the selected card, drawn over all
/// the columns, which it covers.
///
/// It slides when another card is selected or when the card changes its place,
/// and goes along when a column or the board scrolls. It is not seen while the
/// card is not on the board, or is cut by its column.
class BoardCursor extends StatefulWidget {
  /// Creates the cursor around the task [selected] of [columns].
  const BoardCursor({required this.columns, required this.selected, super.key});

  /// What is on the board.
  final List<BoardColumn> columns;

  /// The id of the selected task, which may not be on the board.
  final String? selected;

  @override
  State<BoardCursor> createState() => _BoardCursorState();
}

class _BoardCursorState extends State<BoardCursor>
    with TickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(vsync: this);
  late final AnimationController _fade = AnimationController(vsync: this);

  // The ones that begin when this frame ends.
  final Set<AnimationController> _beginning = {};

  late final HiddenWindow _window = HiddenWindow(
    onHide: () => _slide.value = _fade.value = 1,
  );

  MotionPlacesState? _places;
  ScrollNotificationObserverState? _scrolling;
  ScrollableState? _board;

  // Where it was at rest in the last painting. Null when it was not seen, or
  // was on its way out.
  CursorRest? _rest;

  // Where it was at rest when it last began to go away.
  CursorRest? _lost;

  // Where the slide began, in the content of the column; null without a slide.
  Rect? _from;

  // The last place it was drawn in, in the cursor.
  Rect? _drawn;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _places = MotionPlaces.maybeOf(context);
    _board = Scrollable.maybeOf(context);
    _scrolling?.removeListener(_followScroll);
    _scrolling = ScrollNotificationObserver.maybeOf(context)
      ?..addListener(_followScroll);
  }

  @override
  void dispose() {
    _scrolling?.removeListener(_followScroll);
    _window.dispose();
    _slide.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    _slide.duration = theme.motion.cursorSlide;
    _fade.duration = theme.motion.cursorFade;
    // Only the cursor is painted again when it moves.
    return RepaintBoundary(
      child: CustomPaint(
        painter: CursorPainter(
          theme,
          placeIn: (size) => _placeIn(size, theme.motion),
          repaint: Listenable.merge([_slide, _fade, _places?.resized]),
        ),
      ),
    );
  }

  /// What scrolls is painted apart, and would leave the cursor behind.
  void _followScroll(ScrollNotification _) {
    context.findRenderObject()?.markNeedsPaint();
  }

  /// Where to draw it now. A painting may not begin a movement: it draws the
  /// first instant of one, which begins after the frame.
  CursorPlace? _placeIn(Size size, TerminalMotion motion) {
    final isStill = motion.isReduced || _window.isHidden;
    final seen = _rest;
    final now = _rest = _findRest(size);
    if (now == null) {
      if (isStill) {
        _drawn = null;
      } else if (seen != null) {
        _lost = seen;
        _begin(_fade);
      }
      return _leavingPlace(motion);
    }
    // What lasted less than a frame was never seen: a cursor that has not begun
    // to fade goes on from where it was.
    final before = seen ?? (_progressOf(_fade) == 0 ? _lost : null);
    if (before == null || before.room != now.room || isStill) {
      _from = null;
    } else if (isElsewhere(before, now)) {
      _from = _drawn?.translate(0, -now.contentTop);
      _begin(_slide);
    }
    final way = motion.follow.transform(_progressOf(_slide));
    final slot = Rect.lerp(_from ?? now.slot, now.slot, way) ?? now.slot;
    final card = slot.translate(0, now.contentTop);
    _drawn = card;
    return (card: card, opacity: 1);
  }

  CursorPlace? _leavingPlace(TerminalMotion motion) {
    final card = _drawn;
    if (card == null) {
      return null;
    }
    final gone = motion.soft.transform(_progressOf(_fade));
    return (card: card, opacity: 1 - gone);
  }

  CursorRest? _findRest(Size size) {
    return findCursorRest(
      id: widget.selected,
      columns: widget.columns,
      places: _places,
      cursor: context.findRenderObject(),
      room: Size(_board?.position.viewportDimension ?? size.width, size.height),
    );
  }

  double _progressOf(AnimationController movement) {
    return _beginning.contains(movement) ? 0 : movement.value;
  }

  void _begin(AnimationController movement) {
    if (_beginning.add(movement)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _beginning.remove(movement);
        if (mounted) {
          movement.forward(from: 0);
        }
      });
    }
  }
}
