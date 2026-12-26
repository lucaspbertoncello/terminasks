import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The one that the whole app of a test has.
final Provider<FakeLinkOpener> fakeLinkOpenerProvider = Provider(
  (_) => FakeLinkOpener(),
);

/// A system that opens no address, and keeps what it was asked to.
final class FakeLinkOpener {
  /// The addresses that came, in order.
  final List<String> opened = [];

  /// Whether it has what to open them with.
  bool canOpen = true;

  /// What it answers in place of [canOpen], for the test that answers late.
  Future<bool>? held;

  /// Takes the place of who opens the links.
  Future<bool> open(String address) {
    opened.add(address);
    return held ?? Future.value(canOpen);
  }
}
