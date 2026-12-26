import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/notes/links/link_actions.dart';
import 'package:terminasks/ui/notes/links/link_actions_provider.dart';
import 'package:terminasks/ui/notes/links/link_menu_popover.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/links/window_presence.dart';
import 'package:terminasks/ui/shared/keys/held_keys.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Opens the menu of a link over the text of a note, which is [child].
///
/// It closes with what closes every popover, and also when the text scrolls or
/// the person goes to another program. The focus goes back to who had it, but
/// not after a press out of the text.
class LinkMenuArea extends ConsumerStatefulWidget {
  /// Creates the area.
  const LinkMenuArea({
    required this.scroll,
    required this.onEdit,
    required this.onLeave,
    required this.child,
    super.key,
  });

  /// Who scrolls the text.
  final ScrollController scroll;

  /// Goes to change a link.
  final void Function(int link) onEdit;

  /// Hears that the menu closed and does not give the focus back.
  final VoidCallback onLeave;

  /// The text.
  final Widget child;

  @override
  ConsumerState<LinkMenuArea> createState() => LinkMenuAreaState();
}

/// The menu of the links of a note, for who is asked for it.
class LinkMenuAreaState extends ConsumerState<LinkMenuArea> {
  final HeldKeys _heldKeys = HeldKeys();
  late final WindowPresence _window = WindowPresence(
    onLeave: _closeAndReturn,
    onReturn: _returnFocus,
  );

  // Null while there is no menu.
  _OpenMenu? _menu;

  // Who gets the focus when the person comes back to the window.
  FocusNode? _awaited;

  // Whether the press that is on its way began in the text.
  bool _isPressInText = false;

  @override
  void initState() {
    super.initState();
    _window.start();
    widget.scroll.addListener(_closeAndReturn);
  }

  @override
  void deactivate() {
    // Flutter would give the focus to the card that had it, and select it.
    if (_menu != null) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    super.deactivate();
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_closeAndReturn);
    _window.dispose();
    _heldKeys.dispose();
    super.dispose();
  }

  /// Opens the menu of the link at [place].
  void open(LinkPlace place) {
    final area = context.findRenderObject();
    if (area is! RenderBox) {
      return;
    }
    final metrics = TerminalTheme.of(context).metrics;
    final Offset(:dx, :dy) = area.globalToLocal(place.at);
    final owner = _menu?.owner ?? FocusManager.instance.primaryFocus;
    _isPressInText = false;
    setState(() {
      _menu = _OpenMenu(
        place,
        at: Offset(metrics.snap(dx), metrics.snap(dy)),
        owner: owner,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Listener(
          onPointerDown: (_) => _isPressInText = true,
          child: widget.child,
        ),
        if (_menu case final menu?)
          Positioned(
            // Another link has another menu, that starts from its first line.
            key: ObjectKey(menu),
            left: menu.at.dx,
            top: menu.at.dy,
            child: LinkMenuPopover(
              address: menu.place.address,
              onOpen: () => _act((it) => it.open(menu.place.address)),
              onCopy: () => _act((it) => it.copy(menu.place.address)),
              onEdit: () => _edit(menu.place.link),
              onLeave: _closeAndReturn,
              onClose: _hearClose,
            ),
          ),
      ],
    );
  }

  void _act(Future<void> Function(LinkActions it) act) {
    _closeAndReturn();
    unawaited(act(ref.read(linkActionsProvider)));
  }

  void _edit(int link) {
    _close();
    widget.onEdit(link);
  }

  void _hearClose(PopoverClose reason) {
    // A press on the text does not leave the note: who writes goes on writing,
    // and who reads may be asking for the menu of another link.
    if (reason != PopoverClose.outside || _isPressInText) {
      _closeAndReturn();
      return;
    }
    _close();
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onLeave();
  }

  void _closeAndReturn() {
    if (_menu case final menu?) {
      _close();
      _awaited = menu.owner;
      _returnFocus();
    }
  }

  void _close() {
    _heldKeys.keep();
    setState(() => _menu = null);
  }

  /// While the person is in another program, the focus waits.
  void _returnFocus() {
    if (!_window.isHere) {
      return;
    }
    final owner = _awaited;
    _awaited = null;
    if (owner != null) {
      // After Flutter gives it to who it thinks that had it.
      scheduleMicrotask(() => giveFocus(owner));
    }
  }
}

/// The menu that is on the screen.
final class _OpenMenu {
  const _OpenMenu(this.place, {required this.at, required this.owner});

  /// The link that it is of.
  final LinkPlace place;

  /// Its corner, in the area.
  final Offset at;

  /// Who had the focus as it opened.
  final FocusNode? owner;
}
