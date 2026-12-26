import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/character_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The name of a key inside a cap, as on a keyboard.
class KeyCap extends StatelessWidget {
  /// Creates the cap of the key called [name].
  const KeyCap(this.name, {this.isOnAccent = false, super.key});

  /// The height of a cap, and the least width of one, before they are fitted to
  /// the pixels of the screen.
  static const double size = 20;

  static const double _padding = 5;
  static const double _edge = 1;
  static const double _base = 2;

  /// What is written on the key.
  final String name;

  /// Whether what is behind it is the accent, as in a primary button.
  final bool isOnAccent;

  /// How wide the cap of the key called [name] is, before it is fitted to the
  /// pixels of the screen. Its letters are measured: an arrow that the font of
  /// the app lacks comes from another one, and is wider than its letters.
  static double widthOf(TerminalTypography typography, String name) {
    final letters = textWidth(name, typography.keyName);
    return max(size, letters + 2 * (_padding + _edge));
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics, :typography) =
        TerminalTheme.of(context);
    final edge = BorderSide(
      color: isOnAccent ? tints.primaryKeyBorder : colors.line2,
      width: metrics.stroke(_edge),
    );
    final side = metrics.snap(size);
    return Container(
      height: side,
      constraints: BoxConstraints(minWidth: side),
      // The container adds the border to this.
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(_padding)),
      decoration: BoxDecoration(
        color: isOnAccent ? tints.primaryKeyGround : colors.bg2,
        border: Border(
          left: edge,
          top: edge,
          right: edge,
          bottom: edge.copyWith(width: metrics.stroke(_base)),
        ),
        borderRadius: BorderRadius.circular(TerminalCorners.control),
      ),
      child: Align(
        widthFactor: 1,
        child: WholeWidth(
          child: Text(
            name,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: typography.keyName.copyWith(
              color: isOnAccent ? colors.onAccent : colors.fg2,
            ),
          ),
        ),
      ),
    );
  }
}
