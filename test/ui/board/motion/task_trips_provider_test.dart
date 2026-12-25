import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

import '../../../support/tasks/sample_task.dart';

void main() {
  final toDoing = sampleTask().copyWith(status: TaskStatus.doing);
  final toDone = sampleTask().copyWith(status: TaskStatus.done);
  late ProviderContainer container;
  late TaskTripsNotifier trips;

  setUp(() {
    container = ProviderContainer.test();
    trips = container.read(taskTripsProvider.notifier);
  });

  Map<String, TaskTrip> underWay() => container.read(taskTripsProvider);

  test('a trip says how the task will be, until it ends', () {
    expect(underWay(), isEmpty);

    final number = trips.start(toDone);
    expect(underWay(), {'t1': (number: number, after: toDone)});

    trips.end('t1', number);
    expect(underWay(), isEmpty);
  });

  test('another trip of the task takes the place of the first, whose end is '
      'not its end', () {
    final first = trips.start(toDone);
    final second = trips.start(toDoing);
    expect(second, isNot(first));

    trips.end('t1', first);
    expect(underWay(), {'t1': (number: second, after: toDoing)});

    trips.end('t1', second);
    expect(underWay(), isEmpty);
  });

  test('the trips of two tasks do not mix', () {
    final other = sampleTask(id: 't2').copyWith(status: TaskStatus.done);
    final first = trips.start(toDone);
    final second = trips.start(other);

    trips.end('t1', first);

    expect(underWay(), {'t2': (number: second, after: other)});
  });

  test('the end of a trip that is already over tells nobody', () {
    final number = trips.start(toDone);
    trips.end('t1', number);
    var told = 0;
    container.listen(taskTripsProvider, (_, _) => told++);

    trips.end('t1', number);

    expect(told, 0);
  });
}
