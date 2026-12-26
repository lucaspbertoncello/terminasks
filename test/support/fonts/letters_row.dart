import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The row of the screen on which the letters of [text] stand, a text or a
/// field in one of the styles of [font]. It reads the style and the place, and
/// not the ink, which each system draws in its own way.
double lettersRow(WidgetTester tester, Finder text, AppFont font) {
  final box = tester.renderObject<RenderBox>(
    find.descendant(of: text, matching: _written, matchRoot: true),
  );
  final style = switch (box) {
    RenderParagraph(:final text) => text.style,
    RenderEditable(:final text) => text?.style,
    _ => null,
  };
  if (style == null) {
    throw StateError('$text has no style');
  }
  final top = box.localToGlobal(Offset.zero).dy;
  return top + TerminalTypography(font: font).rowOf(style);
}

final Finder _written = find.byElementPredicate((element) {
  return element is RenderObjectElement &&
      (element.renderObject is RenderParagraph ||
          element.renderObject is RenderEditable);
});
