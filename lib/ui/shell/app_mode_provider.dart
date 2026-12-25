import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';

/// The mode of the app, which follows what is open over the board. The small
/// lists, as the calendar, and the question at the foot do not change it.
final Provider<AppMode> appModeProvider = Provider((ref) {
  return switch (ref.watch(openLayerProvider)) {
    TaskFormLayer() => AppMode.insert,
    HelpLayer() => AppMode.help,
    MonthCalendarLayer() || DeleteQuestionLayer() || null => AppMode.normal,
  };
});
