import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/shell/app_mode_provider.dart';
import 'package:terminasks/ui/shell/status_line_provider.dart';
import 'package:terminasks/ui/status_bar/status_bar.dart';

/// The status bar of the app, which follows the mode and what there is to say.
class StatusBarView extends ConsumerWidget {
  /// Creates the bar.
  const StatusBarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StatusBar(
      mode: ref.watch(appModeProvider),
      message: ref.watch(statusLineProvider),
    );
  }
}
