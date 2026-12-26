import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/app_version.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/key_hints.dart';
import 'package:terminasks/ui/status_bar/notes_button.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/version/new_version_button.dart';

import '../../support/input/has_focus.dart';
import '../../support/input/press_tab.dart';
import '../../support/look/today_look.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/pump/pump_bar_part.dart';

const double _character = 7.8;

final Finder _version = find.byKey(const ValueKey('newVersion'));
final Finder _notes = find.byKey(const ValueKey('notesButton'));
final Finder _tone = find.byKey(const ValueKey('toneButton'));

/// A bar [width] wide that says [message] and has a new version to download.
Future<void> _pump(
  WidgetTester tester, {
  double width = 1920,
  String? message,
  bool hasNotesButton = true,
  double pixelRatio = 1,
}) {
  return pumpBarPart(
    tester,
    Align(
      alignment: Alignment.bottomLeft,
      child: SizedBox(
        width: width,
        child: StatusBar(
          mode: AppMode.normal,
          message: message == null
              ? null
              : StatusMessage(message, kind: StatusMessageKind.info),
          newVersionButton: NewVersionButton(
            version: const AppVersion(1, 1, 0),
            onPressed: () {},
          ),
          notesButton: hasNotesButton
              ? NotesButton(isOpen: false, hasNotes: true, onPressed: () {})
              : null,
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

void main() {
  testWidgets('the button of the new version is where it was drawn', (
    tester,
  ) async {
    final look = TodayLook.read('newVersion', file: 'backup_look.json');

    await _pump(tester);

    for (final (part, found) in [
      ('newVersion', _version),
      ('notesButton', _notes),
    ]) {
      final (drawn, rect) = (look.parts[part]!.rect, tester.getRect(found));
      expect(rect.left, moreOrLessEquals(drawn.left, epsilon: 1));
      expect(rect.top, moreOrLessEquals(drawn.top, epsilon: 1));
      expect(rect.width, moreOrLessEquals(drawn.width, epsilon: 1));
      expect(rect.height, drawn.height);
    }
  });

  testWidgets('without the button of the notes it comes before the switch of '
      'the tone', (tester) async {
    await _pump(tester, hasNotesButton: false);

    expect(
      tester.getRect(_tone).left - tester.getRect(_version).right,
      moreOrLessEquals(0.4 * _character, epsilon: 0.51),
    );
  });

  testWidgets('the hints stop before it', (tester) async {
    await _pump(tester, width: 1100);

    expect(
      tester.getRect(_version).left -
          tester.getRect(find.byType(KeyHints)).right,
      moreOrLessEquals(1.6 * _character, epsilon: 1),
    );
  });

  testWidgets('in a bar of 980 px it fits whole, and a long message is cut '
      'before it', (tester) async {
    final long = 'saiu a versão 1.1.0: ${'comprida demais ' * 20}';
    await _pump(tester, width: 980, message: long);

    final row = [
      for (final part in [
        find.byKey(const ValueKey('mode')),
        find.byKey(const ValueKey('clock')),
        find.text(long),
        _version,
        _notes,
        _tone,
      ])
        tester.getRect(part),
    ];
    for (var next = 1; next < row.length; next++) {
      expect(row[next].left, greaterThan(row[next - 1].right));
    }
    expect(row[3].width, 124);
    expect(row[4].width, 62);
    expect(
      row[3].left - row[2].right,
      moreOrLessEquals(1.6 * _character, epsilon: 1),
    );
    expect(row.last.right, 980 - 16);
  });

  testWidgets('Tab reaches it before the notes and the tone', (tester) async {
    await _pump(tester);

    for (final part in [_version, _notes, _tone]) {
      await pressTab(tester);

      expect(hasFocus(tester, part), isTrue, reason: '$part');
    }
  });

  testWidgets('it fills whole pixels at 1.25', (tester) async {
    await _pump(tester, pixelRatio: 1.25, width: 1536);

    expectWholePixels([tester.getRect(_version)], 1.25);
  });
}
