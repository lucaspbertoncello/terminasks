import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/scrollbar_thumb.dart';

void main() {
  test('it takes of the bar what is seen of the content', () {
    final thumb = _thumb(seen: 200, hidden: 600, pixels: 0);

    expect((thumb.start, thumb.length), (0, 50));
  });

  test('it reaches the end of the bar with the content', () {
    final thumb = _thumb(seen: 200, hidden: 600, pixels: 600);

    expect((thumb.start, thumb.length), (150, 50));
  });

  test('it is never shorter than 28, and still reaches both ends', () {
    expect(_thumb(seen: 200, hidden: 9800, pixels: 0).length, 28);
    expect(_thumb(seen: 200, hidden: 9800, pixels: 9800).start, 172);
  });

  test('in a bar shorter than that, it takes all of it', () {
    final thumb = _thumb(seen: 20, hidden: 600, pixels: 300);

    expect((thumb.start, thumb.length), (0, 20));
    expect(thumb.contentAlong(5), 0);
  });

  test('it stays in the bar when the content goes past its end', () {
    expect(_thumb(seen: 200, hidden: 600, pixels: -40).start, 0);
    expect(_thumb(seen: 200, hidden: 600, pixels: 640).start, 150);
  });

  test('with nothing hidden, it takes the whole bar', () {
    final thumb = _thumb(seen: 200, hidden: 0, pixels: 0);

    expect((thumb.start, thumb.length), (0, 200));
  });

  test('its whole way takes the content from one end to the other', () {
    final thumb = _thumb(seen: 200, hidden: 600, pixels: 0);

    expect(thumb.contentAlong(150), 600);
    expect(thumb.contentAlong(-15), -60);
  });

  test('it holds the points from its start to before its end', () {
    final thumb = _thumb(seen: 200, hidden: 600, pixels: 300);

    expect([74.9, 75.0, 124.9, 125.0].map(thumb.holds), [
      false,
      true,
      true,
      false,
    ]);
  });
}

ScrollbarThumb _thumb({
  required double seen,
  required double hidden,
  required double pixels,
}) {
  return ScrollbarThumb.of(
    FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: hidden,
      pixels: pixels,
      viewportDimension: seen,
      axisDirection: AxisDirection.down,
      devicePixelRatio: 1,
    ),
  );
}
