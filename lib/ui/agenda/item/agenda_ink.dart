import 'dart:ui';

import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

/// The color from which a block or a chip of a task of [category] is made,
/// among [colors].
Color agendaInk(Category? category, TerminalColors colors) {
  if (category == null) {
    return colors.fg3;
  }
  return categoryInk(category.color, colors);
}
