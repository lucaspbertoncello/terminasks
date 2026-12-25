import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id.dart';

void main() {
  final ids = [for (var i = 0; i < 1000; i++) newId()];

  test('is a UUID of version 4', () {
    final uuid = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );

    expect(ids, everyElement(matches(uuid)));
    expect(ids, everyElement(hasLength(36)));
  });

  test('a thousand in a row are all different', () {
    expect(ids.toSet(), hasLength(1000));
  });

  test('every other digit takes any value', () {
    const fixedDigits = {8, 13, 14, 18, 19, 23};
    for (var place = 0; place < 36; place++) {
      if (!fixedDigits.contains(place)) {
        final digits = {for (final id in ids) id[place]};
        expect(digits, hasLength(16), reason: 'the digit $place');
      }
    }
  });
}
