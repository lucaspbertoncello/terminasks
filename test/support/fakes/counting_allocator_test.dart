import 'dart:ffi';

import 'package:flutter_test/flutter_test.dart';

import 'counting_allocator.dart';

void main() {
  late CountingAllocator allocator;

  setUp(() => allocator = CountingAllocator());
  tearDown(() => allocator.freeAll());

  test('CountingAllocator holds only what was not given back', () {
    final first = allocator<Uint8>(3);
    allocator<Uint32>(2);
    expect(allocator.held, [3, 8]);

    allocator.free(first);

    expect(allocator.held, [8]);
    expect(allocator.taken, 2);
  });

  test('CountingAllocator shows what is written in what it holds', () {
    allocator<Uint8>(2).asTypedList(2).setAll(0, [7, 8]);
    allocator<Uint8>().value = 9;

    expect(allocator.contents, [
      [7, 8],
      [9],
    ]);
  });

  test('CountingAllocator remembers what was in a piece given back', () {
    final piece = allocator<Uint8>(2);
    piece.asTypedList(2).setAll(0, [7, 8]);
    expect(allocator.givenBack, isEmpty);

    allocator.free(piece);

    expect(allocator.givenBack, [
      [7, 8],
    ]);
  });

  test('CountingAllocator tells a piece that is given back twice', () {
    final piece = allocator<Uint8>();
    allocator.free(piece);

    expect(() => allocator.free(piece), throwsStateError);
  });
}
