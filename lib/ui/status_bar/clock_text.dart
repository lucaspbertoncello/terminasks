import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/clock_label.dart';
import 'package:terminasks/ui/clock/now_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The day and the time on the status bar.
class ClockText extends ConsumerWidget {
  /// Creates the clock.
  const ClockText({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = TerminalTheme.of(context);
    return Text(
      clockLabel(ref.watch(nowProvider)),
      key: const ValueKey('clock'),
      softWrap: false,
      style: theme.typography.small.copyWith(color: theme.colors.fg3),
    );
  }
}
