import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:terminasks/data/secrets/secret_store.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:win32/win32.dart';

/// The functions of Windows over its vault, which the tests change.
typedef CredentialCalls = ({
  Win32Result<bool> Function(Pointer<CREDENTIAL> credential, int flags) write,
  Win32Result<bool> Function(
    PCWSTR name,
    CRED_TYPE type,
    Pointer<Pointer<CREDENTIAL>> credential,
  )
  read,
  void Function(Pointer credential) free,
  Win32Result<bool> Function(PCWSTR name, CRED_TYPE type) delete,
});

const CredentialCalls _windows = (
  write: CredWrite,
  read: CredRead,
  free: CredFree,
  delete: CredDelete,
);

/// The Credential Manager of Windows.
final class WindowsSecretStore implements SecretStore {
  /// Creates the vault for the text of [name]. The native memory comes from
  /// [_allocator].
  const WindowsSecretStore({
    required this.name,
    this._calls = _windows,
    this._allocator = calloc,
  });

  /// Under what the text is kept.
  final String name;

  final CredentialCalls _calls;
  final Allocator _allocator;

  @override
  Future<String?> read() async {
    return using((arena) {
      final found = arena<Pointer<CREDENTIAL>>();
      final answer = _calls.read(_nameIn(arena), CRED_TYPE_GENERIC, found);
      if (!_isThere(answer)) {
        return null;
      }
      try {
        return _takeText(found.value.ref);
      } finally {
        _calls.free(found.value);
      }
    }, _allocator);
  }

  @override
  Future<void> write(String secret) async {
    using((arena) {
      final bytes = utf8.encode(secret);
      final start = arena<Uint8>(bytes.length);
      final memory = start.asTypedList(bytes.length);
      try {
        memory.setAll(0, bytes);
        final credential = arena<CREDENTIAL>();
        credential.ref
          ..Type = CRED_TYPE_GENERIC
          ..Persist = CRED_PERSIST_LOCAL_MACHINE
          ..TargetName = PWSTR(_nameIn(arena))
          ..CredentialBlob = start
          ..CredentialBlobSize = bytes.length;
        final Win32Result(:value, :error) = _calls.write(credential, 0);
        if (!value) {
          throw SecretStoreFailure(SecretStoreProblem.refused, code: error);
        }
      } finally {
        _wipe(memory);
      }
    }, _allocator);
  }

  @override
  Future<void> delete() async {
    using((arena) {
      _isThere(_calls.delete(_nameIn(arena), CRED_TYPE_GENERIC));
    }, _allocator);
  }

  PCWSTR _nameIn(Arena arena) => PCWSTR(name.toNativeUtf16(allocator: arena));
}

/// Whether Windows found what it was asked for. Any answer but yes and no is a
/// refusal.
bool _isThere(Win32Result<bool> answer) {
  final Win32Result(:value, :error) = answer;
  if (!value && error != ERROR_NOT_FOUND) {
    throw SecretStoreFailure(SecretStoreProblem.refused, code: error);
  }
  return value;
}

/// The text of [credential], whose memory is left without it.
String _takeText(CREDENTIAL credential) {
  final CREDENTIAL(CredentialBlob: start, CredentialBlobSize: length) =
      credential;
  if (length == 0) {
    return '';
  }
  final memory = start.asTypedList(length);
  try {
    // Another program may have written there: who reads it sees what it is.
    return utf8.decode(memory, allowMalformed: true);
  } finally {
    _wipe(memory);
  }
}

/// Leaves only zeros in [memory], which goes back to the system.
void _wipe(List<int> memory) => memory.fillRange(0, memory.length, 0);
