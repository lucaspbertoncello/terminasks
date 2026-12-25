import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_and_compare.dart';
import '../../../support/look/today_look.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_themed.dart';

const TerminalButton _today = TerminalButton(
  key: ValueKey('todayButton'),
  label: 'hoje',
  keyName: 't',
  onPressed: _ignore,
);
const TerminalButton _newTask = TerminalButton(
  key: ValueKey('newTaskButton'),
  label: '+ nova tarefa',
  semanticLabel: 'nova tarefa',
  keyName: 'n',
  kind: TerminalButtonKind.primary,
  onPressed: _ignore,
);

final Finder _button = find.byType(TerminalButton);

void main() {
  for (final tone in Tone.values) {
    for (final (name, button) in [
      ('todayButton', _today),
      ('newTaskButton', _newTask),
    ]) {
      final parts = {name, '$name/key'};

      testWidgets('$name is the one of today, in ${tone.code}', (tester) async {
        expect(
          await pumpAndCompare(
            tester,
            TodayLook.read('board'),
            button,
            at: name,
            covers: parts,
            tone: tone,
          ),
          isEmpty,
        );
      });

      testWidgets('$name under the mouse is the one of today, '
          'in ${tone.code}', (tester) async {
        final look = TodayLook.read('hover');
        final atRest = await pumpAndCompare(
          tester,
          look,
          button,
          at: name,
          covers: parts,
          tone: tone,
        );
        expect(atRest, isNotEmpty);

        await (await addMouse(tester)).moveTo(tester.getCenter(_button));
        await tester.pumpAndSettle();

        expect(
          await lookDifferences(
            tester,
            look,
            tone: tone,
            covers: parts.contains,
          ),
          isEmpty,
        );
      });
    }
  }

  testWidgets('without a press it is faded, and the mouse changes nothing', (
    tester,
  ) async {
    for (final kind in [TerminalButtonKind.plain, TerminalButtonKind.primary]) {
      await pumpThemed(
        tester,
        _corner(
          TerminalButton(
            label: 'hoje',
            keyName: 't',
            kind: kind,
            onPressed: null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final ground = groundOf(tester, _button);
      expect(
        ground,
        kind == TerminalButtonKind.primary
            ? clayPalette(Tone.dark).accent
            : isNull,
      );

      final mouse = await addMouse(tester);
      await mouse.moveTo(tester.getCenter(_button));
      await tester.pumpAndSettle();

      expect(_opacity(tester), 0.4);
      expect(groundOf(tester, _button), ground);
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.basic,
      );
      await mouse.removePointer();
    }
  });

  testWidgets('it is whole again once there is what to do', (tester) async {
    await pumpThemed(
      tester,
      _corner(const TerminalButton(label: 'hoje', onPressed: null)),
    );
    expect(_opacity(tester), 0.4);

    await pumpThemed(tester, _corner(_today));

    expect(_opacity(tester), 1);
  });

  testWidgets('a click on the key also presses it', (tester) async {
    var presses = 0;
    await pumpThemed(
      tester,
      _corner(
        TerminalButton(label: 'hoje', keyName: 't', onPressed: () => presses++),
      ),
    );

    await tester.tap(find.byType(KeyCap), kind: PointerDeviceKind.mouse);

    expect(presses, 1);
  });

  testWidgets('is read by its label, without the key', (tester) async {
    await pumpThemed(tester, _corner(_today));

    expect(
      tester.getSemantics(_button),
      isSemantics(label: 'hoje', isButton: true, isEnabled: true),
    );
  });

  testWidgets('is read by another name when it has one', (tester) async {
    await pumpThemed(tester, _corner(_newTask));

    expect(tester.getSemantics(_button), isSemantics(label: 'nova tarefa'));
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('the key fills whole pixels at $pixelRatio', (tester) async {
      await pumpThemed(tester, _corner(_newTask), pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(_button),
        tester.getRect(find.byType(KeyCap)),
      ], pixelRatio);
    });
  }
}

Widget _corner(TerminalButton button) {
  return Align(alignment: Alignment.topLeft, child: button);
}

double _opacity(WidgetTester tester) {
  return tester
      .widget<Opacity>(
        find.descendant(of: _button, matching: find.byType(Opacity)),
      )
      .opacity;
}

void _ignore() {}
