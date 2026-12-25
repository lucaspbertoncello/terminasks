/// What a form asks of the database.
enum TaskFormRequest {
  /// Saves what it says.
  save,

  /// Saves what it says on a single day of a routine.
  saveOnlyThisDay,

  /// Deletes the task.
  delete,

  /// Stops the routine.
  stopRepeating,
}

/// Lets a form ask for a single thing: the one that is under way, or that was
/// done, turns the others down.
final class TaskFormRequests {
  ({TaskFormRequest request, Future<Object> answer})? _asked;

  /// Whether nothing is under way and nothing was done.
  bool get isFree => _asked == null;

  /// Gives the answer of [act], which does what [request] asks. Asked again, it
  /// gives the same one; after another request, it does nothing and gives
  /// [turnedDown].
  Future<T> ask<T extends Object>(
    TaskFormRequest request,
    Future<T> Function() act, {
    required T turnedDown,
  }) {
    if (_asked case (request: final before, :final answer)) {
      return before == request && answer is Future<T>
          ? answer
          : Future.value(turnedDown);
    }
    final answer = act();
    _asked = (request: request, answer: answer);
    return answer;
  }

  /// Lets the form ask again, as when nothing came of what it had asked.
  void clear() => _asked = null;
}
