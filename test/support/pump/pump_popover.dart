import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/shared/popover/popover_entrance.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The box with the border of the list that [pumpPopover] shows.
final Finder popoverPanel = find.byKey(_panelKey);

/// What the list of [pumpPopover] hangs from.
final Finder popoverOwner = find.byKey(_ownerKey);

/// Where [popoverOwner] is, unless the test says another place.
const Rect popoverOwnerAt = Rect.fromLTWH(100, 200, 120, 36);

const Key _panelKey = ValueKey('panel');
const Key _ownerKey = ValueKey('owner');

/// Shows a button that opens and closes the list [content], over a ground that
/// counts its presses in [onGround], ready to be captured. What closes the list
/// is told to [onClose].
Future<void> pumpPopover(
  WidgetTester tester,
  Widget content, {
  Rect ownerAt = popoverOwnerAt,
  double minWidth = 0,
  bool mayOpenUpwards = false,
  double? roomNeeded,
  double indent = 0,
  bool alignsRight = false,
  EdgeInsets? padding,
  PopoverEntrance? entrance,
  ValueChanged<PopoverClose>? onClose,
  VoidCallback? onGround,
  FocusNode? ownerFocus,
  Tone tone = Tone.dark,
  double pixelRatio = 1,
  Size physicalSize = const Size(1000, 600),
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    _Ground(
      tone: tone,
      onPressed: onGround,
      ownerAt: ownerAt,
      owner: _Owner(
        focus: ownerFocus,
        popover: (isOpen, close, owner) => Popover(
          isOpen: isOpen,
          onClose: (reason) {
            onClose?.call(reason);
            close();
          },
          gap: 6,
          indent: indent,
          alignsRight: alignsRight,
          minWidth: minWidth,
          mayOpenUpwards: mayOpenUpwards,
          roomNeeded: roomNeeded,
          padding: padding ?? const EdgeInsets.all(4),
          entrance: entrance,
          panelKey: _panelKey,
          builder: (_) => content,
          child: owner,
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
    physicalSize: physicalSize,
    isMotionReduced: isMotionReduced,
  );
}

class _Ground extends StatelessWidget {
  const _Ground({
    required this.tone,
    required this.onPressed,
    required this.ownerAt,
    required this.owner,
  });

  final Tone tone;
  final VoidCallback? onPressed;
  final Rect ownerAt;
  final Widget owner;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Overlay.wrap(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onPressed,
                ),
              ),
              Positioned.fromRect(rect: ownerAt, child: owner),
            ],
          ),
        ),
      ),
    );
  }
}

class _Owner extends StatefulWidget {
  const _Owner({required this.popover, required this.focus});

  /// Hangs the list from the button that it is given.
  final Widget Function(bool isOpen, VoidCallback close, Widget owner) popover;

  final FocusNode? focus;

  @override
  State<_Owner> createState() => _OwnerState();
}

class _OwnerState extends State<_Owner> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return widget.popover(
      _isOpen,
      () => setState(() => _isOpen = false),
      Pressable(
        key: _ownerKey,
        onPressed: () => setState(() => _isOpen = !_isOpen),
        semanticLabel: 'categoria',
        cornerRadius: 0,
        isExpanded: _isOpen,
        focusNode: widget.focus,
        builder: (_, _) => const SizedBox.expand(),
      ),
    );
  }
}
