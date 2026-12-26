import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/is_around.dart';
import '../../../support/pump/pump_note_page.dart';

const Set<String> _head = {'notes', 'heading', 'back', 'close'};

// The bar is against the border from inside here, and over it today:
// `choice_list_size_test.dart` looks at it.
const String _bar = 'folders/scrollbar';

// The foot of a lone `( )` fades over two rows, so no row is clearly the one of
// its letters. Its place is compared, and `choice_list_look_test.dart` looks at
// the row on which it stands.
bool _isFootOfMark(String difference) {
  return RegExp(r'^folders/option:\d/box: letters stand on row none, not \d+$')
      .hasMatch(difference);
}

bool _isOfPage(String path) {
  return [
    'title',
    'folder',
    'delete',
    'ask',
    'foot',
    'text',
    'folders',
  ].contains(path.split('/').first);
}

void main() {
  final scene = notesScene();
  for (final tone in Tone.values) {
    for (final (state, isAsking) in [
      ('note', false),
      ('noteSmallest', false),
      ('noteAsk', true),
    ]) {
      testWidgets('is as today in $state, in ${tone.code}', (tester) async {
        final look = await pumpNotePageLook(
          tester,
          state,
          tone: tone,
          page: notePageOf(isAsking: isAsking),
        );

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => _isOfPage(path) || _head.contains(path),
        );

        expect(differences, isEmpty);
      });
    }

    testWidgets('the title with the focus is as today, in ${tone.code}', (
      tester,
    ) async {
      final look = await pumpNotePageLook(tester, 'titleFocused', tone: tone);
      tester.widget<EditableText>(noteTitle).focusNode.requestFocus();
      await tester.pumpAndSettle();

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: (path) => _isOfPage(path) && !path.startsWith('foot'),
      );

      expect(differences, isEmpty);
    });

    for (final part in ['title', 'folder', 'delete']) {
      testWidgets('$part under the mouse is as today, in ${tone.code}', (
        tester,
      ) async {
        final look = await pumpNotePageLook(tester, 'noteHover', tone: tone);
        final mouse = await addMouse(tester);
        await mouse.moveTo(look.parts[part]!.rect.center);
        await tester.pumpAndSettle();

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path == part,
        );

        expect(differences, isEmpty);
      });
    }

    for (final part in ['confirm', 'keep']) {
      testWidgets('$part under the mouse is as today, in ${tone.code}', (
        tester,
      ) async {
        final look = await pumpNotePageLook(
          tester,
          'askHover',
          tone: tone,
          page: notePageOf(isAsking: true),
        );
        final today = look.parts['ask/$part']!;
        final mouse = await addMouse(tester);
        await mouse.moveTo(today.rect.center);
        await tester.pumpAndSettle();

        // That state did not measure the question around it: it has no path.
        final chip = find.byKey(ValueKey(part));
        expect(
          tester.getRect(chip),
          rectMoreOrLessEquals(today.rect, epsilon: 1),
        );
        final photo = await capturePixels(tester);
        expect(today.probes, hasLength(5));
        for (final probe in today.probes) {
          final color = tone == Tone.dark ? probe.dark! : probe.light!;
          expect(isAround(photo, probe.at, color), isTrue, reason: probe.side);
        }
      });
    }

    for (final (state, book, id) in [
      ('noteFolders', scene.book, 'moving'),
      ('noteManyFolders', scene.many, scene.many.notesOf('f2').first.id),
    ]) {
      testWidgets('the list of folders is as today in $state, in '
          '${tone.code}', (tester) async {
        final look = await pumpNotePageLook(
          tester,
          state,
          tone: tone,
          page: notePageOf(book: book, id: id),
        );
        await tester.tap(noteFolder);
        await tester.pumpAndSettle();

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path.startsWith('folders') && path != _bar,
        );

        expect(differences.where((it) => !_isFootOfMark(it)), isEmpty);
      });
    }

    testWidgets('a folder of the list under the mouse is as today, in '
        '${tone.code}', (tester) async {
      final look = await pumpNotePageLook(tester, 'foldersHover', tone: tone);
      await tester.tap(noteFolder);
      await tester.pumpAndSettle();
      final lit = look.parts.entries.firstWhere(
        (part) =>
            part.key.startsWith('folders/') && part.value.probes.isNotEmpty,
      );
      final mouse = await addMouse(tester);
      await mouse.moveTo(lit.value.rect.center);
      await tester.pumpAndSettle();

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: (path) => path.startsWith('folders'),
      );

      expect(differences.where((it) => !_isFootOfMark(it)), isEmpty);
    });
  }
}
