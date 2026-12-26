import 'dart:convert';
import 'dart:ffi';

import 'package:terminasks/app/secrets/windows_secret_store.dart';
import 'package:win32/win32.dart';

import 'counting_allocator.dart';

/// What Windows keeps of a credential.
typedef SavedCredential = ({
  CRED_TYPE type,
  CRED_PERSIST persist,
  List<int> bytes,
});

/// The vault of Windows in memory. It runs in any system.
final class FakeCredentials {
  /// What is in the vault, by name.
  final Map<String, SavedCredential> saved = {};

  /// While it is there, every call is refused with it.
  WIN32_ERROR? refusal;

  /// The memory that Windows lends to who reads.
  final CountingAllocator lent = CountingAllocator();

  /// The functions, in the place of the ones of Windows.
  CredentialCalls get calls =>
      (write: _write, read: _read, free: _free, delete: _delete);

  Win32Result<bool> _write(Pointer<CREDENTIAL> credential, int flags) {
    return _answer(() {
      final CREDENTIAL(:TargetName, :Type, :Persist) = credential.ref;
      final CREDENTIAL(:CredentialBlob, :CredentialBlobSize) = credential.ref;
      saved[TargetName.toDartString()] = (
        type: Type,
        persist: Persist,
        bytes: [...CredentialBlob.asTypedList(CredentialBlobSize)],
      );
      return ERROR_SUCCESS;
    });
  }

  Win32Result<bool> _read(
    PCWSTR name,
    CRED_TYPE type,
    Pointer<Pointer<CREDENTIAL>> credential,
  ) {
    return _answer(() {
      final found = saved[name.toDartString()];
      if (found == null || found.type != type) {
        return ERROR_NOT_FOUND;
      }
      credential.value = lent<CREDENTIAL>();
      if (found.bytes.isNotEmpty) {
        final blob = lent<Uint8>(found.bytes.length);
        blob.asTypedList(found.bytes.length).setAll(0, found.bytes);
        credential.value.ref
          ..CredentialBlob = blob
          ..CredentialBlobSize = found.bytes.length;
      }
      return ERROR_SUCCESS;
    });
  }

  void _free(Pointer credential) {
    final blob = credential.cast<CREDENTIAL>().ref.CredentialBlob;
    if (blob != nullptr) {
      lent.free(blob);
    }
    lent.free(credential);
  }

  Win32Result<bool> _delete(PCWSTR name, CRED_TYPE type) {
    return _answer(() {
      final key = name.toDartString();
      if (saved[key]?.type != type) {
        return ERROR_NOT_FOUND;
      }
      saved.remove(key);
      return ERROR_SUCCESS;
    });
  }

  Win32Result<bool> _answer(WIN32_ERROR Function() act) {
    final error = refusal ?? act();
    return Win32Result(value: error.isOk, error: error);
  }
}

/// A credential with [text] as the app writes it.
SavedCredential savedText(String text) => savedBytes(utf8.encode(text));

/// A credential with [bytes], of the kind that the app writes.
SavedCredential savedBytes(List<int> bytes) {
  return (
    type: CRED_TYPE_GENERIC,
    persist: CRED_PERSIST_LOCAL_MACHINE,
    bytes: bytes,
  );
}
