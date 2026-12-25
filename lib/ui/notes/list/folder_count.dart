import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// How many notes a folder has, in a small pill.
class FolderCount extends StatelessWidget {
  /// Writes [count].
  const FolderCount(this.count, {super.key});

  /// How high the pill is, which is also the least it is wide.
  static const double height = 20;

  static const double _side = 6;
  static const double _radius = 10;

  /// The number of notes.
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Container(
      key: const ValueKey('side'),
      height: metrics.snap(height),
      constraints: BoxConstraints(minWidth: metrics.snap(height)),
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
      decoration: BoxDecoration(
        color: theme.colors.bg3,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        widthFactor: 1,
        child: WholeWidth(
          child: Text(
            '$count',
            softWrap: false,
            style: theme.typography.small.copyWith(color: theme.colors.fg3),
          ),
        ),
      ),
    );
  }
}
