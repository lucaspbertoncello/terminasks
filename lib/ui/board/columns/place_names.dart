import 'package:terminasks/domain/tasks/task_status.dart';

/// What the place of the card of the task [id] is called.
String placeOfCard(String id) => 'card:$id';

/// What the place of the copy of that card is called, while it flies.
String placeOfFlight(String id) => 'flight:$id';

/// What the place of the copy of that card is called, while it is dragged. It
/// is not the one of a flight: a card that goes on to another day would take
/// off from the copy, and not from the frame.
String placeOfDragged(String id) => 'dragged:$id';

/// What the place of the column of [status] is called.
String placeOfColumn(TaskStatus status) => 'column:${status.code}';

/// What the place of what is seen of the cards of [status] is called.
String placeOfList(TaskStatus status) => 'list:${status.code}';
