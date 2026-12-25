@Tags(['portrait'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/pixels/capture_pixels.dart';
import '../support/pump/pump_shell.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('draws the portrait of the app in ${tone.code}', (
      tester,
    ) async {
      await pumpShell(tester, tone: tone);

      final portrait = await capturePng(tester);

      final file = File('build/portraits/shell_${tone.code}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(portrait);
      expect(file.lengthSync(), greaterThan(0));
    });
  }
}
