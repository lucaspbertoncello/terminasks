import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/backup/panel/panel_columns.dart';
import 'package:terminasks/ui/shared/field_box/line_field_box.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The name of one of the texts of the key and its field. The secret shows as
/// dots.
class BucketKeyFieldLine extends StatelessWidget {
  /// Creates the line of [field].
  const BucketKeyFieldLine({
    required this.field,
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    super.key,
  });

  /// Which of the texts of the key it is.
  final BucketKeyField field;

  /// What is typed.
  final TextEditingController controller;

  /// The focus of the field.
  final FocusNode focusNode;

  /// Hears Enter.
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final (:labelKey, :name, :spoken, :fieldKey) = _textsOf(field);
    // The name stands where the letters of the field do.
    const above = (LineFieldBox.panelHeight - TerminalTypography.bodyLine) / 2;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: metrics.snap(panelNameColumn * metrics.bodyCharacter),
          child: Padding(
            padding: EdgeInsets.only(top: metrics.snap(above)),
            // The field says its own name.
            child: ExcludeSemantics(
              child: Text(
                name,
                key: ValueKey(labelKey),
                style: typography.body.copyWith(color: colors.fg2),
              ),
            ),
          ),
        ),
        SizedBox(width: metrics.snap(panelColumnGap * metrics.bodyCharacter)),
        Expanded(
          child: LineFieldBox.panel(
            key: ValueKey(fieldKey),
            focusNode: focusNode,
            child: TerminalTextField(
              controller: controller,
              focusNode: focusNode,
              semanticLabel: spoken,
              style: typography.field.copyWith(color: colors.fg),
              isObscured: field == BucketKeyField.secret,
              onSubmitted: (_) => onSubmitted(),
            ),
          ),
        ),
      ],
    );
  }
}

/// What the line of [field] writes and says, and the keys of its two parts.
({String labelKey, String name, String spoken, String fieldKey}) _textsOf(
  BucketKeyField field,
) {
  return switch (field) {
    BucketKeyField.bucket => (
      labelKey: 'bucketLabel',
      name: 'bucket',
      spoken: 'Bucket',
      fieldKey: 'bucketField',
    ),
    BucketKeyField.id => (
      labelKey: 'keyIdLabel',
      name: 'id da chave',
      spoken: 'Id da chave',
      fieldKey: 'keyIdField',
    ),
    BucketKeyField.secret => (
      labelKey: 'secretLabel',
      name: 'chave secreta',
      spoken: 'Chave secreta',
      fieldKey: 'secretField',
    ),
  };
}
