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
}
