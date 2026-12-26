import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'today_look.dart';
import 'written_text.dart';

/// A part of [TodayLook] as this app draws it: what draws it, where it is in
/// the window and what is written in it.
typedef FoundPart = ({RenderBox box, Rect rect, List<WrittenRun> runs});

/// Every place on the screen of the part that [look] calls [path].
///
/// Each name of the path is a `ValueKey<String>` inside the one before it, with
/// no other in between: the title of a card is not that of its column. Only a
/// key that is itself a part of the same owner may be there, since today's app
/// draws some parts inside others (`date/today` is inside `date/weekday`). Not
/// one that has a part of the same name: the title of a line of the list is not
/// that of the panel.
///
/// The `extra` of a card has no key: it is a piece of the text of its `due`.
///
/// With [within], only what has this key and what is inside of it is looked at:
/// the title of an open note is not the one of a card.
List<FoundPart> findLookPart(
  WidgetTester tester,
  TodayLook look,
  String path, {
  Key? within,
}) {
  final names = path.split('/');
  if (names.last == 'extra') {
    final due = [...names.take(names.length - 1), 'due'].join('/');
    final text = look.parts[path]?.text ?? '';
    return [
      for (final found in findLookPart(tester, look, due, within: within))
        ?_pieceOf(found, text),
    ];
  }
  return [
    for (final element in _keyedElements(tester, names, look, within))
      if (element.renderObject case final RenderBox box)
        (
          box: box,
          rect: _onScreen(box, Offset.zero & box.size),
          runs: writtenRuns(element),
        ),
  ];
}

List<Element> _keyedElements(
  WidgetTester tester,
  List<String> names,
  TodayLook look,
  Key? within,
) {
  final found = <Element>[];
  void visit(Element element, List<String> keysAbove) {
    var keys = keysAbove;
    if (element.widget.key case ValueKey<String>(:final value)) {
      keys = [...keysAbove, value];
      if (_leadTo(names, keys, look)) {
        found.add(element);
      }
    }
    element.debugVisitOnstageChildren((child) => visit(child, keys));
  }

  void enter(Element element) {
    if (within == null || element.widget.key == within) {
      visit(element, const []);
    } else {
      element.debugVisitOnstageChildren(enter);
    }
  }

  tester.binding.rootElement?.visitChildren(enter);
  return found;
}

/// Whether [keys], the last one innermost, are those of the part [names].
bool _leadTo(List<String> names, List<String> keys, TodayLook look) {
  if (keys.last != names.last) {
    return false;
  }
  return [
    for (final (index, key) in keys.indexed)
      if (key == names.first) keys.sublist(index + 1),
  ].any((inside) => _follow(names, inside, look));
}

/// Whether [keys], found inside the first of [names], are the other names.
bool _follow(List<String> names, List<String> keys, TodayLook look) {
  var known = 1;
  for (final key in keys) {
    if (known < names.length && key == names[known]) {
      known++;
      continue;
    }
    final between = [...names.take(known), key].join('/');
    if (!look.parts.containsKey(between) ||
        look.parts.containsKey('$between/${names.last}')) {
      return false;
    }
  }
  return known == names.length;
}

/// The piece of [part] that says [text], or null when it says something else.
FoundPart? _pieceOf(FoundPart part, String text) {
  final runs = cutText(part.runs, text);
  final boxes = [
    for (final run in runs)
      if (run.box case final RenderParagraph paragraph)
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(
            baseOffset: run.start,
            extentOffset: run.start + run.text.length,
          ),
          // The whole line: the default measures only the letters.
          boxHeightStyle: BoxHeightStyle.max,
        ))
          _onScreen(paragraph, box.toRect()),
  ];
  if (boxes.isEmpty) {
    return null;
  }
  return (
    box: runs.first.box,
    rect: boxes.reduce((all, box) => all.expandToInclude(box)),
    runs: runs,
  );
}

Rect _onScreen(RenderBox box, Rect rect) {
  return MatrixUtils.transformRect(box.getTransformTo(null), rect);
}
