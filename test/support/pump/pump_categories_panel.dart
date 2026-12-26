import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/categories/panel/categories_panel.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../input/click_on.dart';
import '../pixels/capture_pixels.dart';
import 'pump_layers.dart';
import 'pump_themed.dart';

/// A blue category called [name].
Category blueCategory(String id, String name) {
  return Category(id: id, name: name, color: CategoryColor.blue);
}

/// The two that most tests of the panel have: `Casa`, with the id `a`, and
/// `Horta`, with the id `b`.
final List<Category> twoCategories = [
  blueCategory('a', 'Casa'),
  blueCategory('b', 'Horta'),
];

/// The panel of [categories], which writes in [log] what it asks for.
///
/// A category to be deleted is used when [ask] says so, or always without it.
/// What is created, renamed or deleted is [isAccepted] or not, unless [create],
/// [rename] or [delete] is there to answer it.
Widget loggedCategoriesPanel(
  List<Category> categories, {
  List<String>? log,
  Future<bool> Function(String id)? ask,
  Future<bool> Function(String name)? create,
  Future<bool> Function(String name)? rename,
  Future<bool> Function(String id)? delete,
  bool isAccepted = true,
}) {
  Future<bool> answer(String asked) async {
    log?.add(asked);
    return isAccepted;
  }

  return CategoriesPanel(
    categories: categories,
    onCreate: (name) {
      final answered = answer('create $name');
      return create?.call(name) ?? answered;
    },
    onRename: (id, name) {
      final answered = answer('rename $id $name');
      return rename?.call(name) ?? answered;
    },
    onRecolor: (id, color) => log?.add('recolor $id ${color.code}'),
    onAsk: (id) {
      log?.add('ask $id');
      return ask?.call(id) ?? Future.value(true);
    },
    onDelete: (id) {
      final answered = answer('delete $id');
      return delete?.call(id) ?? answered;
    },
  );
}

/// Shows [panel] over the ground of the app, in the whole window, ready to be
/// captured.
Future<void> pumpCategoriesPanel(
  WidgetTester tester,
  Widget panel, {
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(color: clayPalette(tone).bg, child: panel),
    ),
    tone: tone,
    physicalSize: physicalSize,
  );
}

/// Shows the panel of [categories], or of [twoCategories], as
/// [loggedCategoriesPanel] makes it. Gives back what it asks for.
Future<List<String>> pumpLoggedPanel(
  WidgetTester tester, {
  List<Category>? categories,
  Future<bool> Function(String id)? ask,
  Future<bool> Function(String name)? create,
  Future<bool> Function(String name)? rename,
  Future<bool> Function(String id)? delete,
  bool isAccepted = true,
  Tone tone = Tone.dark,
}) async {
  final log = <String>[];
  await pumpCategoriesPanel(
    tester,
    loggedCategoriesPanel(
      categories ?? twoCategories,
      log: log,
      ask: ask,
      create: create,
      rename: rename,
      delete: delete,
      isAccepted: isAccepted,
    ),
    tone: tone,
  );
  return log;
}

/// Clicks on [part] and waits for what it changes.
Future<void> clickPart(WidgetTester tester, Finder part) async {
  await clickOn(tester, part);
  await tester.pumpAndSettle();
}

/// Writes [text] in the field in [part], which takes the focus.
Future<void> writeIn(WidgetTester tester, Finder part, String text) async {
  await focusField(tester, part);
  await writeText(tester, text);
}

/// Presses Enter in the field that has the focus, as the system tells it.
Future<void> pressEnterInField(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

/// The box of the panel.
final Finder categoriesBox = find.byKey(const ValueKey('categories'));

/// The part of the panel with the key [name], the box itself among them.
Finder panelPart(String name) {
  return find.descendant(
    of: categoriesBox,
    matching: find.byKey(ValueKey(name)),
    matchRoot: true,
  );
}

/// The part [name] of the line of the category [id].
Finder rowPart(String id, String name) {
  return find.descendant(
    of: panelPart('category:$id'),
    matching: panelPart(name),
  );
}

/// What is written in the field in [part].
String textIn(WidgetTester tester, Finder part) {
  return _editable(tester, part).controller.text;
}

/// Where the cursor is in the field in [part].
TextSelection cursorIn(WidgetTester tester, Finder part) {
  return _editable(tester, part).controller.selection;
}

EditableText _editable(WidgetTester tester, Finder part) {
  final field = find.descendant(of: part, matching: find.byType(EditableText));
  return tester.widget<EditableText>(field);
}

/// Gives the focus to the field in [part], as the panel does when it opens.
Future<void> focusField(WidgetTester tester, Finder part) async {
  _editable(tester, part).focusNode.requestFocus();
  await tester.pumpAndSettle();
}
