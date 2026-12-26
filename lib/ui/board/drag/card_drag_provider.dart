import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/drag/card_drag.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// The card that is being dragged, or null when none is.
final NotifierProvider<CardDragNotifier, CardDrag?> cardDragProvider =
    NotifierProvider(CardDragNotifier.new);

/// Follows a card from when it is taken from the board until it is back.
///
/// A drag ends when the copy got to its place and, if it was dropped, there is
/// an answer about what it changed: until then the board holds what it shows.
class CardDragNotifier extends Notifier<CardDrag?> {
  final ValueNotifier<Offset> _pointer = ValueNotifier(Offset.zero);

  int _origin = 0;
  bool _hasLanded = false;
  bool _isAnswered = false;
  bool _isRefused = false;
  Task? _saved;

  @override
  CardDrag? build() {
    ref.onDispose(_pointer.dispose);
    return null;
  }

  // ignore: riverpod_lint/avoid_public_notifier_properties
  /// Where the mouse is, in the window. Only what follows it hears it: the
  /// state changes when the card has another place to go to.
  ValueListenable<Offset> get pointer => _pointer;

  /// Whether the card would go back to the very place it came from.
  bool isAtOrigin() {
    final drag = state;
    return drag != null &&
        drag.over == drag.task.status &&
        drag.place == _origin;
  }

  /// How the last card that was dropped was saved; null when it was not, or
  /// when nothing changed.
  Task? lastSaved() => _saved;

  /// Whether what the last card that was dropped asked for was refused.
  bool wasRefused() => _isRefused;

  /// Takes the card of [task] from [from], where it is seen in the window, by
  /// the point under [pointer]. It was at [place] in its column.
  void start(
    Task task, {
    required Rect from,
    required Offset pointer,
    required bool isNarrow,
    required int place,
  }) {
    if (state != null) {
      return;
    }
    _pointer.value = pointer;
    _origin = place;
    _hasLanded = false;
    _isAnswered = false;
    _isRefused = false;
    _saved = null;
    state = (
      task: task,
      from: from,
      grab: pointer - from.topLeft,
      isNarrow: isNarrow,
      over: task.status,
      place: place,
      isFalling: false,
    );
    ref.read(playSoundProvider)(AppSound.pickUp);
  }

  /// The mouse is at [pointer].
  void moveTo(Offset pointer) {
    if (_isInHand) {
      _pointer.value = pointer;
    }
  }

  /// The card would go to [place] in [column].
  void aimAt(TaskStatus column, int place) {
    if (_isInHand) {
      _change(over: column, place: place);
    }
  }

  /// The card at [place] of [column], among the ones that are not dragged, is
  /// not there anymore: the ones below it go up.
  void closeRoom(TaskStatus column, int place) {
    final drag = state;
    if (drag == null) {
      return;
    }
    if (drag.task.status == column && place < _origin) {
      _origin--;
    }
    if (drag.over == column && place < drag.place) {
      _change(place: drag.place - 1);
    }
  }

  /// The card was dropped where it is: who saves it calls [answer].
  void drop() {
    if (_isInHand) {
      _change(isFalling: true);
    }
  }

  /// The card goes back to where it came from.
  void cancel() {
    final drag = state;
    if (drag != null && !drag.isFalling) {
      _isAnswered = true;
      _change(over: drag.task.status, place: _origin, isFalling: true);
    }
  }

  /// The board shows the task as it was [saved]. With null nothing was: what the
  /// drop asked for [isRefused], or it changed nothing.
  void answer(Task? saved, {required bool isRefused}) {
    _isAnswered = true;
    _isRefused = isRefused;
    _saved = saved;
    _endWhenDone();
  }

  /// The copy got to its place, which may be told more than once. In the column
  /// it came from it is heard at once; in another one the stage of the board
  /// plays what came of it, when that is known.
  void end() {
    final drag = state;
    if (drag == null || !drag.isFalling) {
      return;
    }
    if (!_hasLanded && drag.over == drag.task.status) {
      ref.read(playSoundProvider)(AppSound.drop);
    }
    _hasLanded = true;
    _endWhenDone();
  }

  /// The board leaves the screen, and the drag with it. It does nothing when
  /// the app is gone.
  void forget() {
    if (ref.mounted && state != null) {
      state = null;
    }
  }

  bool get _isInHand => state?.isFalling == false;

  void _endWhenDone() {
    if (state?.isFalling == true && _hasLanded && _isAnswered) {
      state = null;
    }
  }

  void _change({TaskStatus? over, int? place, bool? isFalling}) {
    final drag = state;
    if (drag == null) {
      return;
    }
    final next = (
      task: drag.task,
      from: drag.from,
      grab: drag.grab,
      isNarrow: drag.isNarrow,
      over: over ?? drag.over,
      place: place ?? drag.place,
      isFalling: isFalling ?? drag.isFalling,
    );
    if (next != drag) {
      state = next;
    }
  }
}
