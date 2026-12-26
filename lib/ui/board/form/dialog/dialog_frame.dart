import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/form/dialog/body_focus.dart';
import 'package:terminasks/ui/shared/floating/dialog_box.dart';
import 'package:terminasks/ui/shared/floating/dialog_place.dart';
import 'package:terminasks/ui/shared/scroll/key_scrolling.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of the dialog, in the middle of its room: a head and a foot that
/// stay, and between them, after a line and before another, a body that scrolls
/// when it does not fit, also with the keys while the focus is in it or after a
/// press on it.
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

  static const double _mostOfHeight = 0.88;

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
    return DialogPlace(
      name: name,
      width: _width,
      mostOfHeight: _mostOfHeight,
      child: _Box(this),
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
      decoration: dialogBox(theme),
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
              child: KeyScrolling(
                builder: (controller) => BodyFocus(
                  child: TerminalScrollArea(
                    controller: controller,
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
            ),
          ),
          line,
          frame.foot,
        ],
      ),
    );
  }
}
