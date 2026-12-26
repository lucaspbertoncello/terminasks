import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/small_text/tall_small_text.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The foot of the open note: the marks that its text understands, in as many
/// lines as they need.
class NoteFoot extends StatelessWidget {
  /// Creates the foot, as wide as its room.
  const NoteFoot({super.key});

  static const double _minHeight = 40;
  static const double _above = 8;
  static const double _side = 16;
  static const double _gap = 14;
  static const double _lineGap = 6;

  static const List<({String mark, String meaning})> _legends = [
    (mark: r'$', meaning: 'tópico'),
    (mark: '-', meaning: 'item'),
    (mark: '[ ]', meaning: 'caixa'),
    (mark: '#', meaning: 'comentário'),
    (mark: '[palavra](link)', meaning: 'link, ou cole o link sobre a palavra'),
  ];

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return Container(
      key: const ValueKey('foot'),
      constraints: BoxConstraints(minHeight: metrics.snap(_minHeight)),
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_side),
        vertical: metrics.snap(_above),
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.line, width: metrics.hairline),
        ),
      ),
      child: Wrap(
        spacing: metrics.snap(_gap),
        runSpacing: metrics.snap(_lineGap),
        children: [
          for (final (index, (:mark, :meaning)) in _legends.indexed)
            _Legend(mark, meaning: meaning, key: ValueKey('legend:$index')),
        ],
      ),
    );
  }
}

/// A mark, as a key of the keyboard, and what it makes.
class _Legend extends StatelessWidget {
  const _Legend(this.mark, {required this.meaning, super.key});

  static const double _gap = 6;

  final String mark;
  final String meaning;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final above =
        metrics.snap(TallSmallText.height) - metrics.snap(KeyCap.size);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: metrics.snap(above / 2)),
          child: KeyCap(mark, key: const ValueKey('key')),
        ),
        SizedBox(width: metrics.snap(_gap)),
        Flexible(
          child: TallSmallText(
            child: WholeWidth(
              child: Text(
                meaning,
                style: theme.typography.small.copyWith(color: theme.colors.fg3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
