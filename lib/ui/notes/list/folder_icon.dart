import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The drawing of a folder, keyed `icon`.
class FolderIcon extends StatelessWidget {
  /// Creates the drawing.
  const FolderIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return TerminalGlyph(
      TerminalGlyphShape.folder,
      key: const ValueKey('icon'),
      color: TerminalTheme.of(context).colors.accent,
    );
  }
}
