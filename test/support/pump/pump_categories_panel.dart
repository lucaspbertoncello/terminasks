import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/categories/panel/categories_panel.dart';

import 'pump_panel.dart';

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
  await pumpPanel(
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
