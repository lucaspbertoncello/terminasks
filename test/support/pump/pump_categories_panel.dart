import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/categories/panel/categories_panel.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The panel of [categories], which writes in [log] what it asks for.
///
/// A category to be deleted is used when [ask] says so, or always without it.
/// What is created, renamed or deleted is [isAccepted] or not, and a deletion
/// is answered by [delete] when there is one.
Widget loggedCategoriesPanel(
  List<Category> categories, {
  List<String>? log,
  Future<bool> Function(String id)? ask,
  Future<bool> Function(String id)? delete,
  bool isAccepted = true,
}) {
  Future<bool> answer(String asked) async {
    log?.add(asked);
    return isAccepted;
  }

  return CategoriesPanel(
    categories: categories,
    onCreate: (name) => answer('create $name'),
    onRename: (id, name) => answer('rename $id $name'),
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

/// The part of the panel with the key [name].
Finder panelPart(String name) => find.byKey(ValueKey(name));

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

EditableText _editable(WidgetTester tester, Finder part) {
  final field = find.descendant(of: part, matching: find.byType(EditableText));
  return tester.widget<EditableText>(field);
}

/// Gives the focus to the field in [part], as the panel does when it opens.
Future<void> focusField(WidgetTester tester, Finder part) async {
  _editable(tester, part).focusNode.requestFocus();
  await tester.pumpAndSettle();
}
