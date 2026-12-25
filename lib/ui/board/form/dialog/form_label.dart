import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A field with its name above it.
///
/// The screen reader hears the name from the field, not from here.
class FormLabel extends StatelessWidget {
  /// Creates [child] under [text].
  const FormLabel(
    this.text, {
    required this.child,
    this.labelKey,
    this.height = _height,
    this.alignment = CrossAxisAlignment.stretch,
    super.key,
  });

  static const double _height = 24;
  static const double _top = 2;
  static const double _gap = 7;

  /// The name, as it is written.
  final String text;

  /// The field.
  final Widget child;

  /// The key of the name alone.
  final Key? labelKey;

  /// How high the line of the name is.
  final double height;

  /// Whether the name and the field take the whole width or only their own.
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            key: labelKey,
            height: metrics.snap(height),
            child: Padding(
              padding: EdgeInsets.only(top: metrics.snap(_top)),
              child: Text(
                text,
                softWrap: false,
                style: typography.small.copyWith(color: colors.fg3),
              ),
            ),
          ),
        ),
        SizedBox(height: metrics.snap(_gap)),
        child,
      ],
    );
  }
}
