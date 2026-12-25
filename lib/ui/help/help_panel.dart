import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/help/help_list.dart';
import 'package:terminasks/ui/shared/floating/dialog_box.dart';
import 'package:terminasks/ui/shared/floating/dialog_place.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of the help, in the middle of its room, with the keys of the app.
/// What does not fit in it scrolls.
class HelpPanel extends StatelessWidget {
  /// Creates the box.
  const HelpPanel({super.key});

  static const double _width = 740;
  static const double _mostOfHeight = 0.86;

  @override
  Widget build(BuildContext context) {
    return const DialogPlace(
      name: 'Atalhos',
      width: _width,
      mostOfHeight: _mostOfHeight,
      child: _Box(),
    );
  }
}

/// The box with its border and shadow, and what scrolls in it.
class _Box extends StatelessWidget {
  const _Box();

  static const double _top = 16;
  static const double _bottom = 18;

  // In characters.
  static const double _side = 2.4;

  // Under the title.
  static const double _titleGap = 14;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final side = _side * metrics.bodyCharacter;
    return Container(
      key: const ValueKey('help'),
      decoration: dialogBox(theme),
      child: TerminalScrollArea(
        padding: EdgeInsets.fromLTRB(
          metrics.snap(side),
          metrics.snap(_top),
          // Rounded down, for each column to hold its 22 letters everywhere.
          metrics.stroke(side),
          metrics.snap(_bottom),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Title(),
            SizedBox(height: metrics.snap(_titleGap)),
            const HelpList(),
          ],
        ),
      ),
    );
  }
}

/// The name of the box and how to close it.
class _Title extends StatelessWidget {
  const _Title();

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
                    text: 'atalhos',
                    style: TextStyle(
                      color: colors.fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              softWrap: false,
              style: faint,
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
