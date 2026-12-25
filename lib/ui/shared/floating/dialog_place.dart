import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_center/whole_center.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Where a dialog opens: in the middle of its room, on whole pixels, and named
/// for the screen reader.
class DialogPlace extends StatelessWidget {
  /// Puts [child], the box of the dialog, in the middle.
  const DialogPlace({
    required this.name,
    required this.width,
    required this.mostOfHeight,
    required this.child,
    super.key,
  });

  // The least that stays between the box and each side of the window.
  static const double _edge = 16;

  /// The name of the dialog.
  final String name;

  /// The width of the box, when the window has room for it.
  final double width;

  /// The part of the height of the room that the box may take.
  final double mostOfHeight;

  /// The box.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return LayoutBuilder(
      builder: (context, room) {
        final boxWidth = min(
          metrics.snap(width),
          metrics.wholeWithin(room.maxWidth - 2 * metrics.snap(_edge)),
        );
        return WholeCenter(
          limits: BoxConstraints(
            minWidth: boxWidth,
            maxWidth: boxWidth,
            maxHeight: metrics.wholeWithin(room.maxHeight * mostOfHeight),
          ),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.dialog,
            scopesRoute: true,
            namesRoute: true,
            label: name,
            child: child,
          ),
        );
      },
    );
  }
}
