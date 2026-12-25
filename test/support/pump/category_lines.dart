import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../input/has_focus.dart';
import '../input/press_tab.dart';
import '../pixels/ground_of.dart';
import 'pump_task_form.dart';

/// Enough categories for their list to scroll.
final List<Category> twelveCategories = [
  for (var index = 0; index < 12; index++)
    Category(id: '$index', name: 'c$index', color: CategoryColor.cyan),
];

/// The line that is lit in the list of categories; fails when there is not
/// exactly one.
String markedLine(WidgetTester tester) {
  final lit = clayPalette(Tone.dark).bg3;
  return [
    for (var index = 0; formPart('row:$index').evaluate().isNotEmpty; index++)
      if (groundOf(tester, formPart('row:$index')) == lit) 'row:$index',
  ].single;
}

/// Goes to the category of the form and opens its list with [key].
Future<void> openCategories(WidgetTester tester, LogicalKeyboardKey key) async {
  while (!hasFocus(tester, formPart('categoryField'))) {
    await pressTab(tester);
  }
  await pressInForm(tester, key);
}
