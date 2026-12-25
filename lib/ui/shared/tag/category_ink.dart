import 'dart:ui';

import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

/// What the tag of a category of [color] is written in, among [colors].
Color categoryInk(CategoryColor color, TerminalColors colors) {
  return switch (color) {
    CategoryColor.blue => colors.blue,
    CategoryColor.cyan => colors.cyan,
    CategoryColor.green => colors.green,
    CategoryColor.yellow => colors.yellow,
    CategoryColor.orange => colors.orange,
    CategoryColor.red => colors.red,
    CategoryColor.violet => colors.violet,
    CategoryColor.pink => colors.pink,
  };
}
