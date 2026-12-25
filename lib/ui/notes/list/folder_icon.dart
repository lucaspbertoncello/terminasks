import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The drawing of a folder, keyed `icon`.
class FolderIcon extends StatelessWidget {
  /// Creates the drawing.
  const FolderIcon({super.key});

  /// The side of its box.
  static const double side = 16;

  @override
  Widget build(BuildContext context) {
    return TerminalGlyph(
      TerminalGlyphShape.folder,
      key: const ValueKey('icon'),
      color: TerminalTheme.of(context).colors.accent,
    );
  }
}
