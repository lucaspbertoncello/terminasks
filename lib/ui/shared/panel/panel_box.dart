import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/floating/dialog_box.dart';
import 'package:terminasks/ui/shared/floating/dialog_place.dart';
import 'package:terminasks/ui/shared/focus/focus_in_sight.dart';
import 'package:terminasks/ui/shared/scroll/key_scrolling.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What opens in the middle of the window, over the dark ground: its name,
/// `esc fecha` and [child], all of it scrolling when the box would pass 86% of
/// the height of the window. Read aloud as a dialog.
///
/// The keys scroll it while the focus is in it. It holds the focus that nothing
/// in it has: when it opens, and after a click on a blank of it. What Tab
/// reaches in it is seen whole, with its ring.
class PanelBox extends StatelessWidget {
  /// Creates the box of [title].
  const PanelBox({
    required this.boxKey,
    required this.title,
    required this.width,
    required this.child,
    this.focusNode,
    super.key,
  });

  static const double _mostOfHeight = 0.86;

  /// The key of the box itself, since this component fills the window.
  final Key boxKey;

  /// The name of the panel as it is written, in small letters; the screen
  /// reader hears it with a capital one.
  final String title;

  /// The width of the box, when the window has room for it.
  final double width;

  /// What stays below the title.
  final Widget child;

  /// The focus of the box itself, when who uses it gives it one.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return DialogPlace(
      name: '${title[0].toUpperCase()}${title.substring(1)}',
      width: width,
      mostOfHeight: _mostOfHeight,
      child: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(requestFocusCallback: _show),
        child: KeyScrolling(
          builder: (controller) => FocusScope(
            autofocus: true,
            includeSemantics: false,
            child: Focus(
              focusNode: focusNode,
              canRequestFocus: focusNode != null,
              skipTraversal: true,
              includeSemantics: false,
              child: _Box(
                key: boxKey,
                title: title,
                controller: controller,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How Tab gives the focus here: always with the whole of the ring in sight,
  /// so it does not matter from which side the control was reached.
  static void _show(
    FocusNode node, {
    ScrollPositionAlignmentPolicy? alignmentPolicy,
    double? alignment,
    Duration? duration,
    Curve? curve,
  }) {
    giveFocusInSight(node);
  }
}

/// The box with its border and shadow, and what scrolls in it.
class _Box extends StatelessWidget {
  const _Box({
    required this.title,
    required this.controller,
    required this.child,
    super.key,
  });

  static const double _top = 16;
  static const double _bottom = 18;

  // In characters.
  static const double _side = 2.4;

  // Under the title.
  static const double _titleGap = 14;

  final String title;
  final ScrollController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final side = _side * metrics.bodyCharacter;
    return Container(
      decoration: dialogBox(theme),
      child: TerminalScrollArea(
        controller: controller,
        padding: EdgeInsets.fromLTRB(
          metrics.snap(side),
          metrics.snap(_top),
          // Rounded down, for each column of the help to hold its 22 letters
          // everywhere.
          metrics.stroke(side),
          metrics.snap(_bottom),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Title(title),
            SizedBox(height: metrics.snap(_titleGap)),
            child,
          ],
        ),
      ),
    );
  }
}

/// The name of the box and how to close it.
class _Title extends StatelessWidget {
  const _Title(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    final faint = typography.body.copyWith(color: colors.fg3);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // The dialog already has its name.
        ExcludeSemantics(
          child: WholeWidth(
            key: const ValueKey('title'),
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: '─ '),
                  TextSpan(
                    text: title,
                    style: TextStyle(
                      color: colors.fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              softWrap: false,
              style: faint,
              // The dash may come from another font, which would make the line
              // higher.
              strutStyle: StrutStyle.fromTextStyle(
                faint,
                forceStrutHeight: true,
              ),
            ),
          ),
        ),
        WholeWidth(
          key: const ValueKey('close'),
          child: Text('esc fecha', softWrap: false, style: faint),
        ),
      ],
    );
  }
}
