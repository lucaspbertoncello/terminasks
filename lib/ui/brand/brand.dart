import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/brand/brand_mark.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The mark and the name of the app, side by side.
class Brand extends StatelessWidget {
  /// Creates the brand.
  const Brand({super.key});

  /// The height of the brand: one line of the body text.
  static const double height = TerminalTypography.bodyLine;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Row(
      key: const ValueKey('brand'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: metrics.snap((height - BrandMark.size.height) / 2),
          ),
          child: const BrandMark(key: ValueKey('brandMark')),
        ),
        SizedBox(width: metrics.bodyCharacter),
        Text(
          'terminasks',
          key: const ValueKey('brandName'),
          softWrap: false,
          style: theme.typography.body.copyWith(
            color: theme.colors.fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
