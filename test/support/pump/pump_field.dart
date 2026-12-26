import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The parts of a field on the screen, for a test to act on.
typedef ShownField = ({TextEditingController text, FocusNode focus});

/// Where [pumpField] puts the left top corner of the field.
const Offset fieldCorner = Offset(20, 10);

/// Shows a field named `título` with [text], 300 px wide, ready to be captured.
/// It is written in [style], one of those of [font], or in the text of the app.
Future<ShownField> pumpField(
  WidgetTester tester, {
  String text = '',
  String? hint,
  int? maxLength,
  bool isMultiline = false,
  ValueChanged<String>? onChanged,
  ValueChanged<String>? onSubmitted,
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  TextStyle? style,
  double pixelRatio = 1,
}) async {
  final field = (text: TextEditingController(text: text), focus: FocusNode());
  addTearDown(field.text.dispose);
  addTearDown(field.focus.dispose);
  await pumpThemed(
    tester,
    _FieldPlace(
      tone: tone,
      child: TerminalTextField(
        controller: field.text,
        focusNode: field.focus,
        semanticLabel: 'título',
        style: style ?? TerminalTypography(font: font).body,
        hint: hint,
        maxLength: maxLength,
        isMultiline: isMultiline,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    ),
    tone: tone,
    font: font,
    pixelRatio: pixelRatio,
  );
  return field;
}

/// The point in the middle of the letter [index] of the first line of the
/// field, which has letters of 9 px.
Offset letterAt(int index) => fieldCorner + Offset(9 * index + 4.5, 12);

class _FieldPlace extends StatelessWidget {
  const _FieldPlace({required this.tone, required this.child});

  final Tone tone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Stack(
          children: [
            Positioned(
              left: fieldCorner.dx,
              top: fieldCorner.dy,
              width: 300,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
