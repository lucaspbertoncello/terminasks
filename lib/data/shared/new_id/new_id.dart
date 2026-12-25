import 'dart:math';

const int _byteCount = 16;

final Random _random = Random.secure();

/// A new random UUID, of version 4, as `9b2f0c1e-5a7d-4c3b-8e6f-0123456789ab`.
String newId() {
  final bytes = List.generate(_byteCount, (_) => _random.nextInt(256));
  // The bits that tell the version, 4, and the variant.
  bytes[6] = bytes[6] & 0x0f | 0x40;
  bytes[8] = bytes[8] & 0x3f | 0x80;
  final digits = [
    for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
  ].join();
  return [
    digits.substring(0, 8),
    digits.substring(8, 12),
    digits.substring(12, 16),
    digits.substring(16, 20),
    digits.substring(20),
  ].join('-');
}
