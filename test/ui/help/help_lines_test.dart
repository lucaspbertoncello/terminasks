import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/help/help_lines.dart';

import '../../support/look/today_look.dart';

void main() {
  test("the 21 lines are those of today's app, in its order", () {
    final parts = TodayLook.read('help').parts;
    final today = [
      for (var line = 0; parts.containsKey('help/line:$line'); line++)
        (
          keys: [
            for (var key = 0; parts['help/line:$line/key:$key'] != null; key++)
              parts['help/line:$line/key:$key']?.text,
          ],
          text: parts['help/line:$line/text']?.text,
        ),
    ];

    expect(today, hasLength(21));
    expect(
      [for (final line in helpLines) '${line.keys} ${line.text}'],
      [for (final line in today) '${line.keys} ${line.text}'],
    );
  });
}
