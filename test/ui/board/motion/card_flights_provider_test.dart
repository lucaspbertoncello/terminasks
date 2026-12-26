import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';

import '../../../support/tasks/sample_task.dart';

const Rect _from = Rect.fromLTWH(505, 402, 434, 127);

void main() {
  late ProviderContainer container;
  late CardFlightsNotifier flights;
  late Map<String, bool> ended;

  setUp(() {
    container = ProviderContainer.test();
    flights = container.read(cardFlightsProvider.notifier);
    ended = {};
  });

  List<CardFlight> inAir() => container.read(cardFlightsProvider);

  /// Takes [task] off, and writes down in [ended], as [name], how it ends.
  void fly(String name, Task task) {
    flights
        .fly(task: task, isNarrow: true, from: _from, kind: FlightKind.toColumn)
        .then((hasLanded) => ended[name] = hasLanded);
  }

  test('a flight has what its copy shows, until it lands', () async {
    fly('t1', sampleTask());

    final flight = inAir().single;
    expect(flight.task, sampleTask());
    expect(flight.isNarrow, isTrue);
    expect(flight.from, _from);
    expect(flight.kind, FlightKind.toColumn);
    expect(flight.delay, Duration.zero);
    await pumpEventQueue();
    expect(ended, isEmpty);

    flights.land(flight.id);
    expect(inAir(), isEmpty);
    await pumpEventQueue();
    expect(ended, {'t1': true});
  });

  test('another flight of the task takes the place of the first, which does '
      'not land anymore', () async {
    fly('first', sampleTask());
    final first = inAir().single;
    final done = sampleTask().copyWith(status: TaskStatus.done);

    fly('second', done);
    expect(inAir().single.task, done);
    await pumpEventQueue();
    expect(ended, {'first': false});

    flights.land(first.id);
    expect(inAir(), hasLength(1));
    flights.land(inAir().single.id);
    await pumpEventQueue();
    expect(ended, {'first': false, 'second': true});
  });

  test('drop takes only the copy of its task away, and dropAll all of '
      'them', () async {
    for (final id in ['t1', 't2', 't3']) {
      fly(id, sampleTask(id: id));
    }

    flights.drop('t2');
    expect([for (final flight in inAir()) flight.task.id], ['t1', 't3']);
    await pumpEventQueue();
    expect(ended, {'t2': false});

    flights.dropAll();
    expect(inAir(), isEmpty);
    await pumpEventQueue();
    expect(ended, {'t1': false, 't2': false, 't3': false});
  });

  test('with nothing in the air, to drop tells nobody', () {
    var told = 0;
    container.listen(cardFlightsProvider, (_, _) => told++);

    flights
      ..drop('t1')
      ..dropAll()
      ..land(7);

    expect(told, 0);
  });
}
