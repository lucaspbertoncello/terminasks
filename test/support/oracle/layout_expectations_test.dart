import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../pump/pump_themed.dart';
import 'layout_expectations.dart';
import 'oracle.dart';

const String _piece = 'mode';

final Rect _today = oracleLayout(Tone.dark)[_piece] ?? Rect.zero;

void main() {
  testWidgets('a piece less than 1 px away is where it is today', (
    tester,
  ) async {
    await _pumpPiece(tester, _today.shift(const Offset(0.9, -0.9)));

    expectWhereItIsToday(tester, Tone.dark, [_piece]);
  });

  for (final (what, box) in [
    ('2 px wider', _grown(width: 1.8)),
    ('2 px narrower', _grown(width: -1.8)),
    ('2 px higher', _grown(height: 1.8)),
    ('2 px lower', _grown(height: -1.8)),
    ('2 px away', _today.shift(const Offset(2, 0))),
  ]) {
    testWidgets('a piece almost $what is not', (tester) async {
      await _pumpPiece(tester, box);

      expect(
        () => expectWhereItIsToday(tester, Tone.dark, [_piece]),
        throwsA(isA<TestFailure>()),
      );
    });
  }
}

/// Today's box, larger by [width] and [height] around the same center: each
/// side stays less than 1 px away.
Rect _grown({double width = 0, double height = 0}) {
  return Rect.fromCenter(
    center: _today.center,
    width: _today.width + width,
    height: _today.height + height,
  );
}

Future<void> _pumpPiece(WidgetTester tester, Rect box) {
  return pumpThemed(
    tester,
    Stack(
      children: [
        Positioned.fromRect(
          rect: box,
          child: const SizedBox(key: ValueKey(_piece)),
        ),
      ],
    ),
  );
}
