import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/floating/floating_box.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of the dialog, in the middle of its room: a head and a foot that
/// stay, and between them, after a line and before another, a body that scrolls
/// when it does not fit.
class DialogFrame extends StatelessWidget {
  /// Creates the box, named [name] for the screen reader.
  const DialogFrame({
    required this.name,
    required this.traversal,
    required this.head,
    required this.body,
    required this.foot,
    super.key,
  });

  static const double _width = 600;

  // The least that stays between the box and each side of the window.
  static const double _edge = 16;

  static const double _mostOfHeight = 0.88;
  static const double _radius = 8;

  // Around the body.
  static const double _bodyTop = 18;
  static const double _bodyBottom = 10;

  /// The name of the dialog.
  final String name;

  /// How Tab goes inside the body.
  final FocusTraversalPolicy traversal;

  /// What stays at the top.
  final Widget head;

  /// What is in the middle.
  final Widget body;

  /// What stays at the bottom.
  final Widget foot;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return LayoutBuilder(
      builder: (context, room) => CustomSingleChildLayout(
        delegate: _Middle(
          metrics,
          width: min(
            metrics.snap(_width),
            metrics.wholeWithin(room.maxWidth - 2 * metrics.snap(_edge)),
          ),
          maxHeight: metrics.wholeWithin(room.maxHeight * _mostOfHeight),
        ),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          role: SemanticsRole.dialog,
          scopesRoute: true,
          namesRoute: true,
          label: name,
          child: _Box(this),
        ),
      ),
    );
  }
}

/// The box with its border and shadow, and its three parts.
class _Box extends StatelessWidget {
  const _Box(this.frame);

  final DialogFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:colors, :metrics) = theme;
    final side = metrics.snap(2 * metrics.bodyCharacter);
    final line = SizedBox(
      height: metrics.hairline,
      child: ColoredBox(color: colors.line),
    );
    return Container(
      key: const ValueKey('form'),
      decoration: floatingBox(
        theme,
        radius: DialogFrame._radius,
        shadow: browserShadow(
          color: colors.shadow,
          down: 30,
          blur: 60,
          spread: -20,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          frame.head,
          line,
          // A group of its own: what is scrolled out of sight still comes
          // before the foot.
          Flexible(
            child: FocusTraversalGroup(
              policy: frame.traversal,
              child: TerminalScrollArea(
                padding: EdgeInsets.fromLTRB(
                  side,
                  metrics.snap(DialogFrame._bodyTop),
                  side,
                  metrics.snap(DialogFrame._bodyBottom),
                ),
                child: frame.body,
              ),
            ),
          ),
          line,
          frame.foot,
        ],
      ),
    );
  }
}

/// Puts the box in the middle of its room, on whole pixels.
class _Middle extends SingleChildLayoutDelegate {
  const _Middle(this._metrics, {required this.width, required this.maxHeight});

  final TerminalMetrics _metrics;
  final double width;
  final double maxHeight;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return Offset(
      _metrics.snap((size.width - childSize.width) / 2),
      _metrics.snap((size.height - childSize.height) / 2),
    );
  }

  @override
  bool shouldRelayout(_Middle oldDelegate) {
    return _metrics != oldDelegate._metrics ||
        width != oldDelegate.width ||
        maxHeight != oldDelegate.maxHeight;
  }
}
