import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_address.dart';

void main() {
  test('the address has the bucket and the region', () {
    expect(
      '${s3Address(bucket: 'copias-de-casa', region: 'sa-east-1')}',
      'https://copias-de-casa.s3.sa-east-1.amazonaws.com',
    );
  });
}
