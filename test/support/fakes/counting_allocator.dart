import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

/// Native memory that knows what was taken from it and not given back.
final class CountingAllocator implements Allocator {
  final Map<int, int> _held = {};

  /// How many pieces were taken, given back or not.
  int taken = 0;

  /// What was written in each piece at the moment it was given back, in order.
  final List<Uint8List> givenBack = [];

  /// The size in bytes of each piece that was not given back, from the least.
  List<int> get held => _held.values.toList()..sort();

  /// What is written in each piece that was not given back, from the oldest.
  List<Uint8List> get contents => [
    for (final MapEntry(key: address, value: length) in _held.entries)
      _copyOf(address, length),
  ];

  @override
  Pointer<T> allocate<T extends NativeType>(int byteCount, {int? alignment}) {
    final piece = calloc.allocate<T>(byteCount, alignment: alignment);
    _held[piece.address] = byteCount;
    taken++;
    return piece;
  }

  @override
  void free(Pointer pointer) {
    final length = _held.remove(pointer.address);
    if (length == null) {
      throw StateError('This piece was not taken, or was given back twice');
    }
    givenBack.add(_copyOf(pointer.address, length));
    calloc.free(pointer);
  }

  /// Gives back all that is held: nobody may be using it any more.
  void freeAll() {
    for (final address in _held.keys.toList()) {
      free(Pointer<Void>.fromAddress(address));
    }
  }

  Uint8List _copyOf(int address, int length) {
    return Uint8List.fromList(
      Pointer<Uint8>.fromAddress(address).asTypedList(length),
    );
  }
}
