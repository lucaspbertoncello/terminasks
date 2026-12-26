import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/links/link_menu.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/shared/popover/popover_entrance.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The menu of a link, on the screen while this is. Its corner is where this is
/// put, which has no size.
class LinkMenuPopover extends StatelessWidget {
  /// Creates the menu of the link that goes to [address].
  const LinkMenuPopover({
    required this.address,
    required this.onOpen,
    required this.onCopy,
    required this.onEdit,
    required this.onLeave,
    required this.onClose,
    super.key,
  });

  // How small it starts.
  static const double _scale = 0.97;

  /// Where the link goes.
  final String address;

  /// See [LinkMenu.onOpen].
  final VoidCallback onOpen;

  /// See [LinkMenu.onCopy].
  final VoidCallback onCopy;

  /// See [LinkMenu.onEdit].
  final VoidCallback onEdit;

  /// See [LinkMenu.onClose].
  final VoidCallback onLeave;

  /// See [Popover.onClose].
  final ValueChanged<PopoverClose> onClose;

  @override
  Widget build(BuildContext context) {
    return Popover(
      isOpen: true,
      gap: 0,
      minWidth: LinkMenu.minWidth,
      mayOpenUpwards: true,
      // The menu has its own.
      padding: EdgeInsets.zero,
      panelKey: const ValueKey('linkMenu'),
      // A press out of the lines must not take the keys from them.
      keepsFocus: true,
      entrance: PopoverEntrance(
        time: TerminalTheme.of(context).motion.linkMenuIn,
        way: 0,
        scale: _scale,
        from: Alignment.topLeft,
      ),
      onClose: onClose,
      builder: (_) => LinkMenu(
        address: address,
        onOpen: onOpen,
        onCopy: onCopy,
        onEdit: onEdit,
        onClose: onLeave,
      ),
      child: const SizedBox.shrink(),
    );
  }
}
