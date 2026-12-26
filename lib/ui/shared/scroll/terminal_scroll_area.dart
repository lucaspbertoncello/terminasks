import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/pinned_header_layout.dart';
import 'package:terminasks/ui/shared/scroll/scroll_area_layout.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scrollbar.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Scrolls [child] when it does not fit, with a scrollbar that takes room from
/// it only then, or always with [keepsBarRoom].
///
/// The wheel, two fingers and a finger scroll it; dragging with the mouse does
/// not. The [child] is measured before it is laid out, which a [LayoutBuilder]
/// does not allow: one in it has to be inside a box that has a size already.
/// Before that, the area itself only says how wide it would be. A popover asks
/// for it, with no end to the height: one in it has to be inside a box that says
/// how high it can be, as the `ChoiceListRoom` does.
class TerminalScrollArea extends StatefulWidget {
  /// Creates an area as large as its room across, and as long as [child] up to
  /// the end of its room.
  const TerminalScrollArea({
    required this.child,
    this.axis = Axis.vertical,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.header,
    this.keepsBarRoom = false,
    super.key,
  }) : assert(header == null || axis == Axis.vertical);

  /// What scrolls.
  final Widget child;

  /// The way in which it scrolls.
  final Axis axis;

  /// The room around [child], which scrolls with it.
  final EdgeInsets padding;

  /// Who else scrolls it, when somebody does.
  final ScrollController? controller;

  /// What is always at the top, over [child] and as wide as it, only along the
  /// vertical axis. The bar runs beside both, and measures both.
  final Widget? header;

  /// Whether the room of the bar is there also when it is not, so that [child]
  /// always has the same width.
  final bool keepsBarRoom;

  @override
  State<TerminalScrollArea> createState() => _TerminalScrollAreaState();
}

class _TerminalScrollAreaState extends State<TerminalScrollArea> {
  final ScrollController _ownController = ScrollController();

  @override
  void dispose() {
    _ownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalScrollArea(:child, :axis, :padding, :header) = widget;
    // Above a header, what scrolls would be seen in the room of the padding.
    assert(header == null || padding.top == 0, 'the header is at the top');
    final controller = widget.controller ?? _ownController;
    // Scrolling moves the drawing, without making it again.
    final drawn = RepaintBoundary(child: child);
    return ScrollAreaLayout(
      axis: axis,
      keepsBarRoom: widget.keepsBarRoom,
      content: ScrollConfiguration(
        // The bar is ours, and nothing glows at the ends.
        behavior: ScrollConfiguration.of(context)
            .copyWith(scrollbars: false, overscroll: false),
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: axis,
          padding: padding,
          physics: WholePixelPhysics(TerminalTheme.of(context).metrics),
          child: header == null
              ? drawn
              : PinnedHeaderLayout(
                  header: RepaintBoundary(child: header),
                  content: drawn,
                ),
        ),
      ),
      bar: TerminalScrollbar(
        key: const ValueKey('scrollbar'),
        controller: controller,
        axis: axis,
      ),
    );
  }
}
