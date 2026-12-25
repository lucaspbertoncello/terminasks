import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

/// What is on screen now: the board or the agenda.
final NotifierProvider<ViewNotifier, AppView> viewProvider = NotifierProvider(
  ViewNotifier.new,
);

/// Changes what is on screen.
class ViewNotifier extends Notifier<AppView> {
  @override
  AppView build() => ref.watch(initialViewProvider);

  /// Puts [view] on screen.
  void show(AppView view) => state = view;

  /// Puts on screen the view after the one that is there, or the one before
  /// when it is not [isForward], going around them.
  void step({required bool isForward}) {
    const views = AppView.values;
    show(views[(state.index + (isForward ? 1 : -1)) % views.length]);
  }
}
