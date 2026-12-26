import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_task_form.dart';

/// The part of the body that shows, between the lines of the head and the foot.
Rect formBodyRect(WidgetTester tester) {
  return tester.getRect(
    find
        .ancestor(
          of: formPart('descriptionField'),
          matching: find.byType(SingleChildScrollView),
        )
        .last,
  );
}
