import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/change_sounds.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../support/tasks/sample_task.dart';

const TaskPriority _high = TaskPriority.high;
const TaskPriority _extreme = TaskPriority.extreme;

void main() {
  for (final (name, from, to, priority, heard) in [
    (
      'done, it is complete',
      TaskStatus.todo,
      TaskStatus.done,
      _high,
      [AppSound.complete],
    ),
    (
      'done, an extreme one also blows out',
      TaskStatus.late,
      TaskStatus.done,
      _extreme,
      [AppSound.complete, AppSound.blowOut],
    ),
    (
      'open again, it is reopened',
      TaskStatus.done,
      TaskStatus.doing,
      _high,
      [AppSound.reopen],
    ),
    (
      'open again, an extreme one is only reopened',
      TaskStatus.done,
      TaskStatus.todo,
      _extreme,
      [AppSound.reopen],
    ),
    (
      'from an open column to another, it is what was asked for',
      TaskStatus.doing,
      TaskStatus.todo,
      _extreme,
      [AppSound.drop],
    ),
    (
      'done before and after, it is what was asked for',
      TaskStatus.done,
      TaskStatus.done,
      _extreme,
      [AppSound.drop],
    ),
  ]) {
    test(name, () {
      final task = sampleTask().copyWith(priority: priority);

      expect(
        changeSounds(
          before: task.copyWith(status: from),
          after: task.copyWith(status: to),
          otherwise: AppSound.drop,
        ),
        heard,
      );
    });
  }

  for (final (name, before, after, isLit) in [
    ('created as extreme', null, _extreme, true),
    ('created as high', null, _high, false),
    ('raised from high to extreme', _high, _extreme, true),
    ('extreme and still so', _extreme, _extreme, false),
    ('extreme and now high', _extreme, _high, false),
  ]) {
    test('a task $name ${isLit ? 'lights up' : 'does not light up'}', () {
      expect(lightsUp(before: before, after: after), isLit);
    });
  }

  for (final (name, before, after, heard) in [
    ('new', null, _high, [AppSound.create]),
    ('new and extreme', null, _extreme, [AppSound.create, AppSound.ignite]),
    ('edited', _high, _high, [AppSound.save]),
    ('raised to extreme', _high, _extreme, [AppSound.save, AppSound.ignite]),
  ]) {
    test('what is saved, $name, is heard as ${heard.map((s) => s.name)}', () {
      expect(savedSounds(before: before, after: after), heard);
    });
  }
}
