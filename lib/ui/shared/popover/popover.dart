import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/shared/popover/popover_entrance.dart';
import 'package:terminasks/ui/shared/popover/popover_layout.dart';
import 'package:terminasks/ui/shared/popover/popover_panel.dart';
import 'package:terminasks/ui/shared/popover/popover_placement.dart';
import 'package:terminasks/ui/shared/popover/popover_watcher.dart';

/// A list that hangs from [child].
///
/// It closes with Esc, wherever the focus is, with a press outside, which still
/// does what it does there, and with a change of the size of the window. It
/// always asks through [onClose], and leaves the focus to who uses it.
class Popover extends StatefulWidget {
  /// Creates the list that [builder] draws, on the screen while [isOpen].
  const Popover({
    required this.isOpen,
    required this.onClose,
    required this.builder,
    required this.child,
    this.gap = 4,
    this.indent = 0,
    this.alignsRight = false,
    this.minWidth = 0,
    this.mayOpenUpwards = false,
    this.roomNeeded,
    this.padding = const EdgeInsets.all(4),
    this.entrance,
    this.panelKey,
    this.keepsFocus = false,
    super.key,
  });

  /// Whether the list is on the screen.
  final bool isOpen;

  /// Asks who uses it to close the list, and says why.
  final ValueChanged<PopoverClose> onClose;

  /// Draws what is in the list. It gets the width of its widest line, and
  /// scrolls when it is higher than its room. That width is asked before the
  /// layout: it cannot have a [LayoutBuilder] nor a [ListView].
  final WidgetBuilder builder;

  /// What the list hangs from. A press on it does not close the list.
  final Widget child;

  /// How far from [child] the list starts.
  final double gap;

  /// How far inside the left side of [child] the list starts, or inside the
  /// right one it ends.
  final double indent;

  /// Whether the list ends at the right side of [child], instead of starting at
  /// the left one.
  final bool alignsRight;

  /// The least width of the list, which is never narrower than [child].
  final double minWidth;

  /// Whether the list goes above [child] when it does not fit below and there
  /// is more room there. The side is decided as it opens, and stays.
  final bool mayOpenUpwards;

  /// The room below that makes the list open there. Without it, the height that
  /// the list has as it opens decides.
  final double? roomNeeded;

  /// What stays between the border and what is in the list.
  final EdgeInsets padding;

  /// How the list appears; without it, as every list does.
  final PopoverEntrance? entrance;

  /// The key of the box with the border.
  final Key? panelKey;

  /// See [PopoverPanel.keepsFocus].
  final bool keepsFocus;

  @override
  State<Popover> createState() => _PopoverState();
}

class _PopoverState extends State<Popover> {
  // Always on: it cannot be turned on while the screen is being built, which is
  // when [Popover.isOpen] changes. While closed, it draws nothing.
  final OverlayPortalController _portal = OverlayPortalController()..show();

  late final PopoverWatcher _watcher = PopoverWatcher(
    (reason) => widget.onClose(reason),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isOpen) {
      _watcher.start();
    }
  }

  @override
  void didUpdateWidget(Popover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen) {
        _watcher.start();
      } else {
        _watcher.stop();
      }
    }
  }

  @override
  void dispose() {
    _watcher.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The list and its owner are one: a press on one is not outside the other.
    return TapRegion(
      groupId: this,
      onTapOutside: widget.isOpen
          ? (_) => widget.onClose(PopoverClose.outside)
          : null,
      // The two are the same widget, for what is in the owner to stay as it is.
      // The first looks for the owner at each frame, and the window is painted
      // again: not while there is no list.
      child: widget.isOpen
          ? OverlayPortal.overlayChildLayoutBuilder(
              controller: _portal,
              overlayChildBuilder: (_, place) =>
                  _HangingList(widget, place: place, groupId: this),
              child: widget.child,
            )
          : OverlayPortal(
              controller: _portal,
              overlayChildBuilder: (_) => const SizedBox.shrink(),
              child: widget.child,
            ),
    );
  }
}

/// The open list, where its owner is now.
class _HangingList extends StatelessWidget {
  const _HangingList(this.asked, {required this.place, required this.groupId});

  final Popover asked;

  /// Where the owner is in the window.
  final OverlayChildLayoutInfo place;

  /// Of the owner: a press on the list is not outside of it.
  final Object groupId;

  @override
  Widget build(BuildContext context) {
    final anchor = MatrixUtils.transformRect(
      place.childPaintTransform,
      Offset.zero & place.childSize,
    );
    return PopoverLayout(
      anchor: anchor,
      placeOf: (content, window, {isAbove}) => popoverRect(
        anchor: anchor,
        content: content,
        window: window,
        gap: asked.gap,
        indent: asked.indent,
        alignsRight: asked.alignsRight,
        minWidth: asked.minWidth,
        mayOpenUpwards: asked.mayOpenUpwards,
        roomNeeded: asked.roomNeeded,
        isAbove: isAbove,
      ),
      child: TapRegion(
        groupId: groupId,
        child: PopoverPanel(
          boxKey: asked.panelKey,
          padding: asked.padding,
          entrance: asked.entrance,
          keepsFocus: asked.keepsFocus,
          child: Builder(builder: asked.builder),
        ),
      ),
    );
  }
}
