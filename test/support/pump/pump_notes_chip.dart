import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';

import 'pump_themed.dart';

/// Shows a chip of the notes alone, at the top left of the screen, in a room as
/// wide as [maxWidth].
Future<void> pumpNotesChip(
  WidgetTester tester, {
  NotesChipKind kind = NotesChipKind.plain,
  Tone tone = Tone.dark,
  String label = 'excluir',
  String? semanticLabel,
  VoidCallback? onPressed,
  FocusNode? focusNode,
  bool opensList = false,
  bool? isExpanded,
  double? maxWidth,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth ?? double.infinity),
        child: NotesChip(
          label: label,
          kind: kind,
          semanticLabel: semanticLabel,
          focusNode: focusNode,
          opensList: opensList,
          isExpanded: isExpanded,
          onPressed: onPressed ?? () {},
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
}
