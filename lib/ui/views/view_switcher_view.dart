import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';
import 'package:terminasks/ui/views/view_switcher.dart';

/// The switch of the views of the app, on the one that is on screen.
class ViewSwitcherView extends ConsumerWidget {
  /// Creates the switch.
  const ViewSwitcherView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ViewSwitcher(
      shown: ref.watch(viewProvider),
      onShow: (view) => ref.read(viewActionsProvider).show(view),
    );
  }
}
