import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/categories/panel/category_row_focus.dart';
import 'package:terminasks/ui/board/cursor/reveal_card.dart';

/// The focus of each thing of the panel of the categories, and where it goes
/// when the panel moves it.
final class CategoriesFocus {
  // The rest of the box of a field around its text, with the ring.
  static const EdgeInsets _roomAround = EdgeInsets.all(8);

  /// The focus of the field of the new category.
  final FocusNode newName = FocusNode();

  final Map<String, CategoryRowFocus> _rows = {};

  /// The focus of the line of the category [id].
  CategoryRowFocus of(String id) => _rows.putIfAbsent(id, CategoryRowFocus.new);

  /// Whether the focus is in the line of the category [id].
  bool isIn(String id) => _rows[id]?.line.hasFocus ?? false;

  /// Whether nothing that is seen has the focus, as after a click on a button
  /// that takes none.
  bool get isNowhere => FocusManager.instance.primaryFocus is FocusScopeNode;

  /// Gives the focus to [node], on the screen now or in the next frame, and
  /// brings it into sight.
  void give(FocusNode node) {
    node.requestFocus();
    keepInSight(node);
  }

  /// Scrolls the panel until [node] is seen whole, once it has its place.
  void keepInSight(FocusNode node) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (node.context case final place? when place.mounted) {
        unawaited(
          revealCard(place, duration: Duration.zero, margin: _roomAround),
        );
      }
    });
  }

  /// Who gets the focus when the line of the category [id], one of [before],
  /// goes and [left] are the ones that stay: `excluir` of the next line, or of
  /// the one before when it was the last, or the new category without any.
  FocusNode heirOf(
    String id, {
    required List<Category> before,
    required List<Category> left,
  }) {
    final staying = {for (final category in left) category.id}..remove(id);
    final ids = [for (final category in before) category.id];
    final place = ids.indexOf(id);
    final heir =
        ids.skip(place + 1).where(staying.contains).firstOrNull ??
        ids.take(place).where(staying.contains).lastOrNull;
    return heir == null ? newName : of(heir).delete;
  }

  /// Lets go of the line of the category [id], which is on the screen until
  /// this frame ends.
  void forget(String id) {
    final gone = _rows.remove(id);
    WidgetsBinding.instance.addPostFrameCallback((_) => gone?.dispose());
  }

  /// Lets everything go.
  void dispose() {
    for (final row in _rows.values) {
      row.dispose();
    }
    newName.dispose();
  }
}
