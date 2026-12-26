import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

/// What is on screen now: the board, the agenda or the heatmap.
final NotifierProvider<ViewNotifier, AppView> viewProvider = NotifierProvider(
  ViewNotifier.new,
);

/// Holds the view that is on screen.
class ViewNotifier extends Notifier<AppView> {
  @override
  AppView build() => ref.watch(initialViewProvider);

  /// Puts [view] on screen, and does nothing else. The person asks for another
  /// view through `ViewActions`, which may hold the one that is there.
  void put(AppView view) => state = view;
}
