import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/show_tooltip.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_filter_bar.dart';

const String _tip = 'tirar todos os filtros (shift + f)';

final Finder _clear = filterPart('clearFilters');
final BoardFilter _active = BoardFilter.empty.withText('pia');

/// How much of the button is seen, from 0 to 1.
double _seen(WidgetTester tester) {
  final opacity = find.descendant(
    of: _clear,
    matching: find.byType(AnimatedOpacity),
  );
  return tester.widget<AnimatedOpacity>(opacity).opacity;
}

MouseCursor? _cursor() {
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
}

void main() {
  testWidgets('is faded and takes no click while nothing is filtered', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);
    expect(_seen(tester), 0.42);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(_clear));
    await mouse.down(tester.getCenter(_clear));
    await mouse.up();
    await tester.pumpAndSettle();

    expect(shown.asks, isEmpty);
    expect(_cursor(), SystemMouseCursors.basic);
    expect(groundOf(tester, _clear), isNull);
  });

  testWidgets('clears every filter at a click', (tester) async {
    final shown = await pumpFilterBar(tester, filter: _active);
    expect(_seen(tester), 1);

    await clickOn(tester, _clear);
    await tester.pumpAndSettle();

    expect(shown.asks, ['clear all']);
    expect(_seen(tester), 0.42);
  });

  testWidgets('takes 200 ms to fade', (tester) async {
    final shown = await pumpFilterBar(tester, filter: _active);
    final fade = find.descendant(
      of: _clear,
      matching: find.byType(FadeTransition),
    );
    double seen() => tester.widget<FadeTransition>(fade).opacity.value;

    shown.filter.value = BoardFilter.empty;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(seen(), greaterThan(0.42));

    await tester.pump(const Duration(milliseconds: 20));
    expect(seen(), 0.42);
  });

  testWidgets('lights up under the mouse', (tester) async {
    await pumpFilterBar(tester, filter: _active);
    final colors = clayPalette(Tone.dark);
    expect(styleOf(tester, 'resetar')?.color, colors.fg2);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(_clear));
    await tester.pumpAndSettle();

    expect(_cursor(), SystemMouseCursors.click);
    expect(groundOf(tester, _clear), colors.bg3);
    expect(styleOf(tester, 'resetar')?.color, colors.fg);
    expect(borderOf(tester, _clear), colors.line2);
  });

  testWidgets('says what it does when the mouse stops on it', (tester) async {
    await pumpFilterBar(tester, filter: _active);

    await showTooltip(tester, tester.getCenter(_clear));

    expect(find.text(_tip), findsOneWidget);
  });

  testWidgets('is read as a button named resetar', (tester) async {
    await pumpFilterBar(tester);
    expect(
      tester.getSemantics(
        find.descendant(of: _clear, matching: find.byType(Pressable)),
      ),
      isSemantics(label: 'resetar', isButton: true, isEnabled: false),
    );
  });
}
