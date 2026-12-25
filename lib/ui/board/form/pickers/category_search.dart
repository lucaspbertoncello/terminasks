import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/ui/shared/field_box/field_tap_area.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Where the name of a category is looked for, over the list.
class CategorySearch extends StatelessWidget {
  /// Creates the search over the text of [controller].
  const CategorySearch({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    super.key,
  });

  static const double _height = 34;
  static const double _side = 10;
  static const double _gap = 8;

  /// The text and what is selected in it.
  final TextEditingController controller;

  /// The focus of the field.
  final FocusNode focusNode;

  /// Hears each change that the person makes.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return FieldTapArea(
      focusNode: focusNode,
      child: Container(
        height: metrics.snap(_height),
        padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.line, width: metrics.hairline),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The field already has its name.
            ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.only(top: _aboveSlash(metrics)),
                child: WholeWidth(
                  key: const ValueKey('slash'),
                  child: Text(
                    '/',
                    softWrap: false,
                    style: typography.body.copyWith(color: colors.fg3),
                  ),
                ),
              ),
            ),
            SizedBox(width: metrics.snap(_gap)),
            Expanded(
              child: Container(
                key: const ValueKey('field'),
                height: metrics.snap(_height) - metrics.hairline,
                padding: EdgeInsets.only(top: _aboveField(metrics)),
                child: TerminalTextField(
                  controller: controller,
                  focusNode: focusNode,
                  semanticLabel: 'Buscar ou criar categoria',
                  style: typography.smallField.copyWith(color: colors.fg),
                  hint: 'buscar ou criar',
                  maxLength: maxCategoryNameLength,
                  onChanged: onChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _aboveSlash(TerminalMetrics metrics) {
    return metrics.snap(_above(metrics, TerminalTypography.bodyLine));
  }

  /// Down to the whole pixel, where today's app puts the letters of the field.
  double _aboveField(TerminalMetrics metrics) {
    return metrics.wholeWithin(_above(metrics, TerminalTypography.smallLine));
  }

  /// What puts a [line] in the middle of the room over the border, before it
  /// is put on a whole pixel.
  double _above(TerminalMetrics metrics, double line) {
    final room = metrics.snap(_height) - metrics.hairline;
    return (room - metrics.snap(line)) / 2;
  }
}
