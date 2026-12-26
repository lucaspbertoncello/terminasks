import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure_text.dart';

void main() {
  test('writeFailureText tells a full disk from any other refusal', () {
    String textWith({required bool isDiskFull}) => writeFailureText(
      WriteFailure(isDiskFull: isDiskFull, cause: 'refused'),
    );

    expect(
      textWith(isDiskFull: true),
      'sem espaço no disco; a mudança foi desfeita',
    );
    expect(
      textWith(isDiskFull: false),
      'o banco recusou a gravação; a mudança foi desfeita',
    );
  });
}
