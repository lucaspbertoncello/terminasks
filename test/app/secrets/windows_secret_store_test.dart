import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/secrets/windows_secret_store.dart';
import 'package:win32/win32.dart'
    show CRED_TYPE_DOMAIN_PASSWORD, ERROR_NO_SUCH_LOGON_SESSION;

import '../../support/fakes/counting_allocator.dart';
import '../../support/fakes/fake_credentials.dart';
import '../../support/secrets/is_secret_store_failure.dart';

const String _name = 'terminasks-of-a-test';

/// With letters of two bytes, to tell UTF-8 from the others.
const String _text = 'não é segredo';

void main() {
  late FakeCredentials windows;
  late CountingAllocator allocator;
  late WindowsSecretStore store;

  setUp(() {
    windows = FakeCredentials();
    allocator = CountingAllocator();
    addTearDown(allocator.freeAll);
    addTearDown(windows.lent.freeAll);
    store = WindowsSecretStore(
      name: _name,
      calls: windows.calls,
      allocator: allocator,
    );
  });

  test(
    'keeps the text in UTF-8, under its name, only in this computer',
    () async {
      await store.write(_text);

      expect(windows.saved.keys, [_name]);
      final kept = windows.saved[_name];
      expect(kept?.type, savedText(_text).type);
      expect(kept?.persist, savedText(_text).persist);
      expect(kept?.bytes, utf8.encode(_text));
    },
  );

  test('another text takes the place of the first', () async {
    await store.write(_text);
    await store.write('another');

    expect(await store.read(), 'another');
  });

  test('reads the text that is under its name', () async {
    windows.saved[_name] = savedText(_text);
    windows.saved['another'] = savedText('of another');

    expect(await store.read(), _text);
  });

  test(
    'without the name there is no text, and that is not a failure',
    () async {
      windows.saved['another'] = savedText('of another');

      expect(await store.read(), isNull);
    },
  );

  test('a password of a network with the same name is not the text', () async {
    windows.saved[_name] = (
      type: CRED_TYPE_DOMAIN_PASSWORD,
      persist: savedText(_text).persist,
      bytes: utf8.encode(_text),
    );

    expect(await store.read(), isNull);
    await store.delete();
    expect(windows.saved, hasLength(1));
  });

  test('what another program left there never breaks the reading', () async {
    windows.saved[_name] = savedBytes([0x61, 0xff, 0xfe]);
    expect(await store.read(), startsWith('a'));

    windows.saved[_name] = savedBytes([]);
    expect(await store.read(), '');
  });

  test('deletes only what is under its name', () async {
    windows.saved[_name] = savedText(_text);
    windows.saved['another'] = savedText('of another');

    await store.delete();

    expect(windows.saved.keys, ['another']);
  });

  test('deleting what is not there is not a failure', () async {
    await expectLater(store.delete(), completes);
  });

  test('any other answer of Windows is a refusal, with its code', () async {
    windows.refusal = ERROR_NO_SUCH_LOGON_SESSION;
    final isRefused = throwsA(isVaultRefusal(code: 1312));

    await expectLater(store.read(), isRefused);
    await expectLater(store.write(_text), isRefused);
    await expectLater(store.delete(), isRefused);
  });

  group('the memory with the text', () {
    final bytes = utf8.encode(_text);
    final wiped = List.filled(bytes.length, 0);

    test('is wiped before it is given back, after a writing', () async {
      await store.write(_text);

      expect(allocator.givenBack, contains(equals(wiped)));
      expect(allocator.givenBack, isNot(contains(equals(bytes))));
      expect(allocator.held, isEmpty);
    });

    test('is wiped before it is given back, after a refusal', () async {
      windows.refusal = ERROR_NO_SUCH_LOGON_SESSION;
      await expectLater(
        store.write(_text),
        throwsA(isVaultRefusal(code: 1312)),
      );

      expect(allocator.givenBack, contains(equals(wiped)));
      expect(allocator.givenBack, isNot(contains(equals(bytes))));
      expect(allocator.held, isEmpty);
    });

    test('is wiped before it goes back to Windows, after a reading', () async {
      windows.saved[_name] = savedText(_text);

      await store.read();

      expect(windows.lent.givenBack, contains(equals(wiped)));
      expect(windows.lent.givenBack, isNot(contains(equals(bytes))));
      expect(windows.lent.held, isEmpty);
      expect(allocator.taken, greaterThan(0));
      expect(allocator.held, isEmpty);
    });
  });

  test(
    'nothing stays in the memory when there is nothing to read or to delete, '
    'nor when Windows refuses',
    () async {
      await store.read();
      await store.delete();
      windows.refusal = ERROR_NO_SUCH_LOGON_SESSION;
      await expectLater(store.read(), throwsA(isVaultRefusal(code: 1312)));
      await expectLater(store.delete(), throwsA(isVaultRefusal(code: 1312)));

      expect(allocator.taken, greaterThan(0));
      expect(allocator.held, isEmpty);
    },
  );
}
