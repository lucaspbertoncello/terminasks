import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/popover/popover_layout.dart';
import 'package:terminasks/ui/shared/popover/popover_panel.dart';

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
    this.minWidth = 0,
    this.mayOpenUpwards = false,
    this.panelKey,
    super.key,
  });

  /// Whether the list is on the screen.
  final bool isOpen;

  /// Asks who uses it to close the list.
  final VoidCallback onClose;

  /// Draws what is in the list. It gets the width of its widest line, and
  /// scrolls when it is higher than its room. That width is asked before the
  /// layout: it cannot have a [LayoutBuilder] nor a [ListView].
  final WidgetBuilder builder;

  /// What the list hangs from. A press on it does not close the list.
  final Widget child;

  /// How far from [child] the list starts.
  final double gap;

  /// The least width of the list, which is never narrower than [child].
  final double minWidth;

  /// Whether the list goes above [child] when it does not fit below and there
  /// is more room there.
  final bool mayOpenUpwards;

  /// The key of the box with the border.
  final Key? panelKey;

  @override
  State<Popover> createState() => _PopoverState();
}

class _PopoverState extends State<Popover> with WidgetsBindingObserver {
  // Always on: it cannot be turned on while the screen is being built, which is
  // when [Popover.isOpen] changes. While closed, it draws nothing.
  final OverlayPortalController _portal = OverlayPortalController()..show();

  Size? _windowWhenOpened;

  @override
  void initState() {
    super.initState();
    if (widget.isOpen) {
      _listen();
    }
  }

  @override
  void didUpdateWidget(Popover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen) {
        _listen();
      } else {
        _stopListening();
      }
    }
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    // It also comes with no change in the size.
    if (_windowSize != _windowWhenOpened) {
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    // The list and its owner are one: a press on one is not outside the other.
    return TapRegion(
      groupId: this,
      onTapOutside: widget.isOpen ? (_) => widget.onClose() : null,
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: _portal,
        overlayChildBuilder: (_, place) => widget.isOpen
            ? _HangingList(widget, place: place, groupId: this)
            : const SizedBox.shrink(),
        child: widget.child,
      ),
    );
  }

  // The app has only one window.
  Size? get _windowSize {
    return WidgetsBinding
        .instance
        .platformDispatcher
        .implicitView
        ?.physicalSize;
  }

  void _listen() {
    _windowWhenOpened = _windowSize;
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addEarlyKeyEventHandler(_closeWithEsc);
  }

  void _stopListening() {
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeEarlyKeyEventHandler(_closeWithEsc);
  }

  /// Runs before whatever has the focus hears the key.
  KeyEventResult _closeWithEsc(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      widget.onClose();
    }
    return KeyEventResult.handled;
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
    return PopoverLayout(
      anchor: MatrixUtils.transformRect(
        place.childPaintTransform,
        Offset.zero & place.childSize,
      ),
      gap: asked.gap,
      minWidth: asked.minWidth,
      mayOpenUpwards: asked.mayOpenUpwards,
      child: TapRegion(
        groupId: groupId,
        child: PopoverPanel(
          boxKey: asked.panelKey,
          child: Builder(builder: asked.builder),
        ),
      ),
    );
  }
}
