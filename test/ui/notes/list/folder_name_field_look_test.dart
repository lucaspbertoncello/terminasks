import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/look_differences.dart';
import '../../../support/look/look_part.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_notes_list.dart';

const String _cutByTheDate = 'note:recipes/name';

// The hint of today has the grey of the browser, and ours the one of the app.
const String _newField = 'fresh/field';

/// Whether some pixel 1 px around [at] has about the color [color].
bool _isAround(ScreenPixels photo, Offset at, Color color) {
  return [
    for (var x = -1; x <= 1; x++)
      for (var y = -1; y <= 1; y++)
        photo.at(at.dx.round() + x, at.dy.round() + y),
  ].any((found) => isCloseColor(found, color, 3));
}

void main() {
  for (final tone in Tone.values) {
    testWidgets('the row of a new folder is as today, in ${tone.code}', (
      tester,
    ) async {
      final look = await pumpNotesLook(
        tester,
        'newFolder',
        tone: tone,
        prompt: const NamingFolder(),
      );

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: (path) =>
            path == 'fresh' ||
            path == 'fresh/icon' ||
            isOfList(path) &&
                path != _cutByTheDate &&
                !path.startsWith('folder:undefined'),
      );

      expect(differences, isEmpty);
    });

    testWidgets('the field of a new folder is where today has it, in '
        '${tone.code}', (tester) async {
      final look = await pumpNotesLook(
        tester,
        'newFolder',
        tone: tone,
        prompt: const NamingFolder(),
      );
      final LookPart today = look.parts[_newField]!;

      final field = tester.getRect(find.byKey(const ValueKey('field')));
      expect(field, rectMoreOrLessEquals(today.rect, epsilon: 1));
      final hint = styleOf(tester, 'nome da pasta');
      expect(hint?.fontSize, 15);
      expect(hint?.fontWeight, FontWeight.w400);
      expect(hint?.color, clayPalette(tone).fg3);
      final photo = await capturePixels(tester);
      expect(today.probes, hasLength(5));
      for (final probe in today.probes) {
        final color = tone == Tone.dark ? probe.dark! : probe.light!;
        expect(_isAround(photo, probe.at, color), isTrue, reason: probe.side);
      }
    });

    testWidgets('a folder being renamed is as today, in ${tone.code}', (
      tester,
    ) async {
      final look = await pumpNotesLook(
        tester,
        'renameFolder',
        tone: tone,
        prompt: const NamingFolder(id: 'house'),
      );

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: (path) => isOfList(path) && path != _cutByTheDate,
      );

      expect(differences, isEmpty);
    });
  }
}
