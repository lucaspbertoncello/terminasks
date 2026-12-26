import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/ink_columns.dart';
import '../../../support/pump/pump_themed.dart';

const Color _ground = Color(0xFFFFFFFF);
const Color _letters = Color(0xFF000000);
const double _photoWidth = 2000;
const double _gap = 8;

/// A title of today's app: how it is drawn, and the columns that each of its
/// lines paints there.
typedef _Case = ({
  String name,
  TitleText title,
  Rect place,
  List<InkColumns> ink,
});

void main() {
  testWidgets("every title paints the columns of today's app", (tester) async {
    final cases = _placed([..._cards(), ..._blocks()]);
    expect(cases, hasLength(237));
    final height = cases.map((each) => each.place.bottom).reduce(max);
    await pumpThemed(
      tester,
      RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(
          color: _ground,
          child: Stack(
            children: [
              for (final (:title, :place, name: _, ink: _) in cases)
                Positioned(
                  left: place.left,
                  top: place.top,
                  width: place.width,
                  child: title,
                ),
            ],
          ),
        ),
      ),
      physicalSize: Size(_photoWidth, height),
    );

    for (final (:name, :title, :place, ink: _) in cases) {
      final height = tester.getSize(find.byWidget(title)).height;
      expect(height, place.height, reason: name);
    }
    final photo = await capturePixels(tester);

    final areas = [for (final each in cases) ..._linesOf(each)];
    final found = inkColumns(photo, areas, ground: _ground);
    final today = [
      for (final each in cases)
        for (final (line, ink) in each.ink.indexed)
          (name: '${each.name}, line $line', ink: ink),
    ];
    expect([
      for (final (index, (:name, :ink)) in today.indexed)
        if (!_isClose(found[index], ink)) '$name: ${found[index]}, not $ink',
    ], isEmpty);
  });
}

List<_Case> _cards() {
  final style = TerminalTypography(font: AppFont.geist).title
      .copyWith(color: _letters);
  return [
    for (final (index, entry) in _entries('card').indexed)
      _case(
        'card $index',
        entry,
        TitleText(entry['text'] as String, style: style),
        lineHeight: TerminalTypography.bodyLine,
      ),
  ];
}

List<_Case> _blocks() {
  const lineHeight = 18.0;
  final small = TerminalTypography(font: AppFont.geist).small;
  final style = small.copyWith(
    color: _letters,
    fontWeight: FontWeight.w500,
    height: lineHeight / 13,
  );
  return [
    for (final (index, entry) in _entries('block').indexed)
      _case(
        'block $index',
        entry,
        TitleText(
          entry['text'] as String,
          style: style,
          maxLines: entry['maxLines'] as int,
          splitsWords: false,
        ),
        lineHeight: lineHeight,
      ),
  ];
}

List<Map<String, Object?>> _entries(String kind) {
  final file = readOracleFile('title_breaks.json') as Map<String, Object?>;
  return oracleEntries(file[kind]);
}

_Case _case(
  String name,
  Map<String, Object?> entry,
  TitleText title, {
  required double lineHeight,
}) {
  final ink = [
    for (final columns in (entry['ink'] as List<Object?>).cast<List<Object?>>())
      (first: columns.first as int, last: columns.last as int),
  ];
  final width = (entry['width'] as num).toDouble();
  final place = Offset.zero & Size(width, ink.length * lineHeight);
  return (name: name, title: title, place: place, ink: ink);
}

/// The [cases] side by side, in as many rows as they need.
List<_Case> _placed(List<_Case> cases) {
  final placed = <_Case>[];
  var (left, top, bottom) = (0.0, 0.0, 0.0);
  for (final (:name, :title, :place, :ink) in cases) {
    if (left + place.width > _photoWidth) {
      (left, top) = (0, bottom + _gap);
    }
    final at = Offset(left, top) & place.size;
    placed.add((name: name, title: title, place: at, ink: ink));
    left = at.right + _gap;
    bottom = max(bottom, at.bottom);
  }
  return placed;
}

/// Where each line of a title is, with the gap after it: nothing is there.
List<Rect> _linesOf(_Case each) {
  final Rect(:left, :top, :width, :height) = each.place;
  final line = height / each.ink.length;
  return [
    for (var index = 0; index < each.ink.length; index++)
      Rect.fromLTWH(left, top + index * line, width + _gap, line),
  ];
}

bool _isClose(InkColumns? found, InkColumns today) {
  return found != null &&
      (found.first - today.first).abs() <= 1 &&
      (found.last - today.last).abs() <= 1;
}
