import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/cursor/cursor_painter.dart';
import 'package:terminasks/ui/shared/motion/hidden_window.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Where the selected card is at rest.
///
/// The [slot] is in the content of its column, from the top of its first card:
/// scrolling moves the [contentTop], and only the layout moves the [slot]. Both
/// are measured in the cursor, whose [room] is what is seen of the board.
typedef _Rest = ({String id, Rect slot, double contentTop, Size room});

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
  // How much of the card may be out of what is seen of its column.
  static const double _mayBeCut = 6;

  // The least that counts as another place, in pixels.
  static const double _leastMove = 0.5;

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
  _Rest? _rest;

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
    final before = _rest;
    final now = _rest = _findRest(size);
    if (now == null) {
      if (isStill) {
        _drawn = null;
      } else if (before != null) {
        _begin(_fade);
      }
      return _leavingPlace(motion);
    }
    if (before == null || before.room != now.room || isStill) {
      _from = null;
    } else if (_isElsewhere(before, now)) {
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

  /// Where the selected card is, or null when it has to be without a cursor.
  _Rest? _findRest(Size size) {
    final id = widget.selected;
    final column = widget.columns
        .where((column) => column.tasks.any((task) => task.id == id))
        .firstOrNull;
    final cursor = context.findRenderObject();
    if (id == null || column == null || cursor is! RenderBox) {
      return null;
    }
    final card = _places?.slotOf(placeOfCard(id));
    final first = _places?.slotOf(placeOfCard(column.tasks.first.id));
    final list = _places?.slotOf(placeOfList(column.status));
    if (card == null || first == null || list == null || _isCut(card, list)) {
      return null;
    }
    final origin = cursor.localToGlobal(Offset.zero);
    return (
      id: id,
      slot: card.shift(Offset(-origin.dx, -first.top)),
      contentTop: first.top - origin.dy,
      room: Size(_board?.position.viewportDimension ?? size.width, size.height),
    );
  }

  bool _isCut(Rect card, Rect list) {
    const most = _mayBeCut + precisionErrorTolerance;
    return list.top - card.top > most || card.bottom - list.bottom > most;
  }

  bool _isElsewhere(_Rest before, _Rest now) {
    final (a, b) = (before.slot, now.slot);
    return before.id != now.id ||
        (a.topLeft - b.topLeft).distance >= _leastMove ||
        (a.bottomRight - b.bottomRight).distance >= _leastMove;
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
