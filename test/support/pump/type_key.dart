import 'package:flutter_test/flutter_test.dart';

import '../backup/example_key.dart';
import '../input/field_gestures.dart';
import 'pump_backups_panel.dart';

/// What is written in each of the three fields of the key.
List<String> fieldsOfKey(WidgetTester tester) {
  return [
    for (final name in ['bucketField', 'keyIdField', 'secretField'])
      textIn(tester, backupsPart(name)),
  ];
}

/// Writes [exampleKey] in the three fields.
Future<void> typeKey(WidgetTester tester) async {
  await writeInField(tester, 'bucketField', exampleKey.bucket);
  await writeInField(tester, 'keyIdField', exampleKey.id);
  await writeInField(tester, 'secretField', exampleKey.secret);
}

/// The texts of [exampleKey], in the order of the fields.
List<String> get exampleTexts => [
  exampleKey.bucket,
  exampleKey.id,
  exampleKey.secret,
];
