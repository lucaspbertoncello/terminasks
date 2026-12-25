import 'package:terminasks/domain/tasks/task_status.dart';

/// What the place of the card of the task [id] is called.
String placeOfCard(String id) => 'card:$id';

/// What the place of the column of [status] is called.
String placeOfColumn(TaskStatus status) => 'column:${status.code}';

/// What the place of what is seen of the cards of [status] is called.
String placeOfList(TaskStatus status) => 'list:${status.code}';
