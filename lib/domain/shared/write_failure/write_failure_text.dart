import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

/// Why a change was not saved.
String writeFailureText(WriteFailure failure) {
  return failure.isDiskFull
      ? 'sem espaço no disco; a mudança foi desfeita'
      : 'o banco recusou a gravação; a mudança foi desfeita';
}
