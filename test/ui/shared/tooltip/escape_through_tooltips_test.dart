import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/tooltip/escape_through_tooltips.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

import '../../../support/input/show_tooltip.dart';
import '../../../support/pump/pump_themed.dart';

const String _text = 'modo claro ou escuro (c)';
const Rect _middle = Rect.fromLTWH(400, 200, 80, 24);

void main() {
  late List<LogicalKeyboardKey> heard;
  setUp(() => heard = []);

  testWidgets('one Escape closes the tooltip and reaches what has the focus', (
    tester,
  ) async {
    await pumpThemed(tester, _Scene(onKey: heard.add));
    await showTooltip(tester, _middle.center);
    expect(find.text(_text), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(find.text(_text), findsNothing);
    expect(heard, [LogicalKeyboardKey.escape]);
  });

  testWidgets('a list that is open still keeps the Escape for itself', (
    tester,
  ) async {
    var closes = 0;
    await pumpThemed(
      tester,
      _Scene(onKey: heard.add, onCloseList: () => closes++),
    );
    await showTooltip(tester, _middle.center);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(find.text(_text), findsNothing);
    expect(closes, 1);
    expect(heard, isEmpty);
  });

  testWidgets('another key leaves the tooltip where it is', (tester) async {
    await pumpThemed(tester, _Scene(onKey: heard.add));
    await showTooltip(tester, _middle.center);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.pump();

    expect(find.text(_text), findsOneWidget);
    expect(heard, [LogicalKeyboardKey.keyB]);
  });

  testWidgets('off the screen it hears nothing, and Flutter keeps the Escape '
      'for the tooltip', (tester) async {
    final scene = _Scene(onKey: heard.add);
    await tester.pumpWidget(_app(EscapeThroughTooltips(child: scene)));

    await tester.pumpWidget(_app(scene));
    await showTooltip(tester, _middle.center);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(find.text(_text), findsNothing);
    expect(heard, isEmpty);
  });
}

/// An app without anything that the frame of the window adds.
Widget _app(Widget child) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    builder: (_, _) => TerminalTheme(
      data: TerminalThemeData(
        tone: Tone.dark,
        font: AppFont.geist,
        pixelRatio: 1,
        isMotionReduced: false,
      ),
      child: Overlay.wrap(child: child),
    ),
  );
}

/// Something with the focus, something with a tooltip and, when somebody hears
/// it close, an open list.
class _Scene extends StatelessWidget {
  const _Scene({required this.onKey, this.onCloseList});

  final ValueChanged<LogicalKeyboardKey> onKey;
  final VoidCallback? onCloseList;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent) {
          onKey(event.logicalKey);
        }
        return KeyEventResult.ignored;
      },
      child: Stack(
        children: [
          Positioned.fromRect(
            rect: _middle,
            child: const TerminalTooltip(
              text: _text,
              child: ColoredBox(color: Color(0xFF000000)),
            ),
          ),
          if (onCloseList case final onClose?)
            Popover(
              isOpen: true,
              onClose: (_) => onClose(),
              builder: (_) => const SizedBox(width: 50, height: 30),
              child: const SizedBox(width: 60, height: 20),
            ),
        ],
      ),
    );
  }
}
