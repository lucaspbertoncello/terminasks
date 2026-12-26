import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/agenda/agenda_dragging_provider.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_provider.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/shell/window_cursor_provider.dart';

/// What the hand of the person does with the size of the agenda: takes the
/// hours or the border of a day, drags it and lets it go.
///
/// It may still be told of the end once the agenda left the screen.
class AgendaResizeHand {
  /// Creates it over the providers of the app.
  AgendaResizeHand(this._ref)
    : _size = _ref.read(agendaSizeProvider.notifier),
      _resize = _ref.read(agendaResizeProvider.notifier),
      _cursor = _ref.read(windowCursorProvider.notifier);

  final WidgetRef _ref;
  final AgendaSizeNotifier _size;
  final AgendaResizeNotifier _resize;
  final WindowCursorNotifier _cursor;

  /// Takes it, with [cursor] over the whole window from now on. Gives whether
  /// it may be taken: nothing else of the agenda is dragged, nor opened over it
  /// since the press, and the day does not turn.
  bool take(MouseCursor cursor) {
    final layer = _ref.read(openLayerProvider);
    if (_ref.read(agendaDraggingProvider) ||
        _ref.read(dayTurningProvider) ||
        (layer != null && layer.coversWindow)) {
      return false;
    }
    _cursor.hold(cursor);
    _resize.start();
    return true;
  }

  /// Drags the hours until each one has [height] pixels.
  void dragHours(double height) => _size.setHourHeight(height);

  /// Drags the days until they are as wide as [pixels].
  void dragDays(List<double> pixels) => _size.setDayWidths(pixels);

  /// Lets it go, and saves the size if it [hasChanged].
  void letGo({required bool hasChanged}) {
    _cursor.release();
    _resize.end(hasChanged: hasChanged);
  }
}
