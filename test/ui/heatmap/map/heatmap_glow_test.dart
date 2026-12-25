import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_glow.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

const TerminalMotion _motion = TerminalMotion(isReduced: false);
const HeatmapLight _out = (light: 0, line: 0);
const HeatmapLight _lit = (light: 1, line: 1);

// Three stretches of a year, by their places in it.
const _may = (first: 120, last: 150);
const _june = (first: 151, last: 180);
const _july = (first: 181, last: 211);

double _ease(double share) => Curves.ease.transform(share);

HeatmapGlow _glow(WidgetTester tester) {
  final glow = HeatmapGlow(tester);
  addTearDown(glow.dispose);
  return glow;
}

Future<void> _wait(WidgetTester tester, int milliseconds) {
  return tester.pump(Duration(milliseconds: milliseconds));
}

void main() {
  testWidgets('a stretch lights up little by little, and its line sooner', (
    tester,
  ) async {
    final glow = _glow(tester)..moveTo(_may, _motion);
    await tester.pump();
    expect(glow.at(130), _out);

    await _wait(tester, 80);
    expect(glow.at(130).line, moreOrLessEquals(_ease(0.5)));
    await _wait(tester, 45);
    expect(glow.at(130).light, moreOrLessEquals(_ease(0.5)));
    await _wait(tester, 25);
    expect(glow.at(130).line, lessThan(1));
    await _wait(tester, 10);
    expect(glow.at(130).line, 1);
    await _wait(tester, 80);
    expect(glow.at(130).light, lessThan(1));
    await _wait(tester, 10);
    expect(glow.at(130), _lit);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('it goes out in the same way', (tester) async {
    final glow = _glow(tester)..show(_may);

    glow.moveTo(null, _motion);
    await tester.pump();
    expect(glow.at(130), _lit);
    await _wait(tester, 80);
    expect(glow.at(130).line, moreOrLessEquals(1 - _ease(0.5)));
    await _wait(tester, 45);
    expect(glow.at(130).light, moreOrLessEquals(1 - _ease(0.5)));
    await _wait(tester, 115);
    expect(glow.at(130).light, greaterThan(0));
    await _wait(tester, 10);
    expect(glow.at(130), _out);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('only the cells of the stretch are lit, from the first to the '
      'last', (tester) async {
    final glow = _glow(tester)..show(_may);

    expect([119, 120, 150, 151].map(glow.at), [_out, _lit, _lit, _out]);
  });

  testWidgets('each stretch starts from where it is', (tester) async {
    final glow = _glow(tester)..moveTo(_may, _motion);
    await tester.pump();
    await _wait(tester, 60);
    final half = glow.at(130);
    expect(half.light, inExclusiveRange(0, 1));

    glow.moveTo(_june, _motion);
    await tester.pump();
    expect(glow.at(130), half);
    expect(glow.at(160), _out);

    await _wait(tester, 60);
    final (may, june) = (glow.at(130), glow.at(160));
    expect(may.light, inExclusiveRange(0, half.light));
    expect(june.light, inExclusiveRange(0, 1));

    glow.moveTo(_may, _motion);
    await tester.pump();
    expect(glow.at(130), may);
    expect(glow.at(160), june);
    await _wait(tester, 250);
    expect(glow.at(130), _lit);
    expect(glow.at(160), _out);
  });

  testWidgets('one that is going out goes on at its pace when the mouse goes '
      'further', (tester) async {
    final glow = _glow(tester)..show(_may);
    glow.moveTo(_june, _motion);
    await tester.pump();
    await _wait(tester, 100);

    glow.moveTo(_july, _motion);
    await tester.pump();
    await _wait(tester, 100);

    expect(glow.at(130).light, moreOrLessEquals(1 - _ease(0.8)));
    await _wait(tester, 50);
    expect(glow.at(130), _out);
    await tester.pumpAndSettle();
  });

  testWidgets('the same stretch again does not start over', (tester) async {
    final glow = _glow(tester)..moveTo(_may, _motion);
    await tester.pump();
    await _wait(tester, 125);

    glow.moveTo(_may, _motion);
    await _wait(tester, 125);

    expect(glow.at(130), _lit);
  });

  testWidgets('shown, a stretch is lit at once and the others are out', (
    tester,
  ) async {
    final glow = _glow(tester)..moveTo(_may, _motion);
    await tester.pump();
    await _wait(tester, 60);
    var told = 0;
    glow
      ..addListener(() => told++)
      ..show(_june);

    expect(glow.at(130), _out);
    expect(glow.at(160), _lit);
    expect(told, 1);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);

    // And from there it goes on little by little.
    glow.moveTo(null, _motion);
    await tester.pump();
    await _wait(tester, 125);
    expect(glow.at(160).light, moreOrLessEquals(1 - _ease(0.5)));
    await tester.pumpAndSettle();
  });

  testWidgets('with motion reduced, everything is at once', (tester) async {
    const reduced = TerminalMotion(isReduced: true);
    final glow = _glow(tester)..moveTo(_may, reduced);
    expect(glow.at(130), _lit);

    glow.moveTo(_june, reduced);
    expect(glow.at(130), _out);
    expect(glow.at(160), _lit);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
