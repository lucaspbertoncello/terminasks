import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/popover/popover_placement.dart';

const Rect _anchor = Rect.fromLTWH(100, 200, 120, 36);

void main() {
  test('it opens the gap below, at the left of its owner', () {
    expect(
      _place(content: const Size(230, 90)),
      const Rect.fromLTWH(100, 242, 230, 90),
    );
  });

  test('it is as wide as the widest of the content, the owner and the least '
      'width', () {
    expect(_place(content: const Size(230, 90), minWidth: 200).width, 230);
    expect(_place(content: const Size(50, 90)).width, 120);
    expect(_place(content: const Size(50, 90), minWidth: 200).width, 200);
  });

  test('it stays 8 px or more from the right side', () {
    final place = _place(
      anchor: const Rect.fromLTWH(900, 200, 60, 36),
      content: const Size(230, 90),
    );

    expect(place, const Rect.fromLTWH(762, 242, 230, 90));
  });

  test('and from the left side', () {
    final place = _place(
      anchor: const Rect.fromLTWH(3, 200, 60, 36),
      content: const Size(230, 90),
    );

    expect(place.left, 8);
  });

  group('one at the right of its owner', () {
    test('ends where the owner ends', () {
      final place = _place(
        anchor: const Rect.fromLTWH(600, 200, 120, 36),
        content: const Size(230, 90),
        alignsRight: true,
      );

      expect(place, const Rect.fromLTWH(490, 242, 230, 90));
    });

    test('stays 8 px or more from the left side', () {
      final place = _place(content: const Size(230, 90), alignsRight: true);

      expect((place.left, place.width), (8, 230));
    });

    test('and from the right side', () {
      final place = _place(
        anchor: const Rect.fromLTWH(900, 200, 98, 36),
        content: const Size(230, 90),
        alignsRight: true,
      );

      expect(place.right, 992);
    });
  });

  test('wider than the window, it takes the room between the two sides', () {
    final place = _place(content: const Size(2000, 90));

    expect((place.left, place.right), (8, 992));
  });

  test('higher than the room below, it is cut to it', () {
    final place = _place(content: const Size(230, 900));

    expect((place.top, place.bottom), (242, 592));
  });

  group('one that may open upwards', () {
    const low = Rect.fromLTWH(100, 400, 120, 36);

    test('opens below when it fits there, to the last pixel', () {
      final place = _place(
        anchor: low,
        content: const Size(230, 150),
        mayOpenUpwards: true,
      );

      expect((place.top, place.bottom), (442, 592));
    });

    test('opens above when it does not fit below', () {
      final place = _place(
        anchor: low,
        content: const Size(230, 151),
        mayOpenUpwards: true,
      );

      expect((place.top, place.bottom), (243, 394));
    });

    test('is cut to the room above', () {
      final place = _place(
        anchor: low,
        content: const Size(230, 900),
        mayOpenUpwards: true,
      );

      expect((place.top, place.bottom), (8, 394));
    });

    test('stays below when there is no more room above', () {
      final place = _place(content: const Size(230, 900), mayOpenUpwards: true);

      expect((place.top, place.bottom), (242, 592));
    });
  });

  test('one that may not open upwards is cut below', () {
    final place = _place(
      anchor: const Rect.fromLTWH(100, 400, 120, 36),
      content: const Size(230, 900),
    );

    expect((place.top, place.bottom), (442, 592));
  });

  test('with no room at all it has no size, and not a negative one', () {
    final place = popoverRect(
      anchor: const Rect.fromLTWH(0, 0, 10, 36),
      content: const Size(230, 900),
      window: const Size(12, 20),
      gap: 6,
      minWidth: 0,
      mayOpenUpwards: true,
    );

    expect(place.size, Size.zero);
  });
}

Rect _place({
  required Size content,
  Rect anchor = _anchor,
  double minWidth = 0,
  bool mayOpenUpwards = false,
  bool alignsRight = false,
}) {
  return popoverRect(
    anchor: anchor,
    content: content,
    window: const Size(1000, 600),
    gap: 6,
    minWidth: minWidth,
    mayOpenUpwards: mayOpenUpwards,
    alignsRight: alignsRight,
  );
}
