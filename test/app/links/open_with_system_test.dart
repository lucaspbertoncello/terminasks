import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/links/open_with_system.dart';
import 'package:url_launcher/url_launcher.dart';

/// Asks to open [address] of a system that answers [answer], and gives what
/// the app was told and what reached the system.
Future<(bool, List<(String, LaunchMode)>)> _open(
  String address, {
  Future<bool> Function()? answer,
}) async {
  final asked = <(String, LaunchMode)>[];
  final isOpen = await openWithSystem(
    address,
    launch: (url, {mode = LaunchMode.platformDefault}) {
      asked.add((url.toString(), mode));
      return answer?.call() ?? Future.value(true);
    },
  );
  return (isOpen, asked);
}

void main() {
  for (final (address, asked) in [
    ('https://example.com/a?b=c#d', 'https://example.com/a?b=c#d'),
    ('http://example.com', 'http://example.com'),
    ('HTTPS://A.example.com/X', 'https://a.example.com/X'),
    ('mailto:ana@example.com', 'mailto:ana@example.com'),
    ("https://example.com/copo_d'água", "https://example.com/copo_d'%C3%A1gua"),
  ]) {
    test('$address is opened out of the app', () async {
      final (isOpen, reached) = await _open(address);

      expect(isOpen, isTrue);
      expect(reached, [(asked, LaunchMode.externalApplication)]);
    });
  }

  for (final address in [
    'file:///C:/Windows/notepad.exe',
    'javascript:alert(1)',
    'example.com',
    'uma palavra',
    '',
    'https://[',
  ]) {
    test('"$address" does not reach the system', () async {
      final (isOpen, reached) = await _open(address);

      expect(isOpen, isFalse);
      expect(reached, isEmpty);
    });
  }

  test('a system that has nothing to open it with says no', () async {
    final (isOpen, _) = await _open(
      'mailto:ana@example.com',
      answer: () async => false,
    );

    expect(isOpen, isFalse);
  });

  for (final (name, fail) in <(String, Future<bool> Function())>[
    ('fails', () async => throw PlatformException(code: 'no browser')),
    ('breaks at once', () => throw StateError('broken')),
  ]) {
    test('a system that $name is a no, and not an error', () async {
      final (isOpen, asked) = await _open('https://example.com', answer: fail);

      expect(isOpen, isFalse);
      expect(asked, hasLength(1));
    });
  }
}
