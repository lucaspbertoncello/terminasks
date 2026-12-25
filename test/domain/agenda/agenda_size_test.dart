import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/calendar/day.dart';

const List<double> _dragged = [
  231.48,
  231.58,
  231.59,
  453.58,
  171.58,
  231.59,
  231.59,
];

const String _savedDragged = '[0.909,0.909,0.909,1.781,0.674,0.909,0.909]';

void main() {
  final thursday = Day(2026, 12, 24);

  test('the standard hour has 44 pixels and nobody dragged the days', () {
    expect(AgendaSize.standard.hourHeight, 44);
    expect(AgendaSize.standard.dayWidths, isNull);
    expect(AgendaSize.standard.savedHourHeight, '44');
    expect(AgendaSize.standard.savedDayWidths, '');
  });

  for (final (saved, height) in const [
    ('62', 62),
    ('200', 96),
    ('10', 32),
    ('abc', 44),
    ('', 44),
    (null, 44),
    ('0', 44),
    ('NaN', 44),
  ]) {
    test('the saved hour height $saved is $height', () {
      expect(AgendaSize.fromSaved(hourHeight: saved).hourHeight, height);
    });
  }

  test('seven saved widths above zero count', () {
    final size = AgendaSize.fromSaved(dayWidths: '[1,2,1,1,0.5,1,1]');

    expect(size.dayWidths, [1.0, 2.0, 1.0, 1.0, 0.5, 1.0, 1.0]);
  });

  for (final saved in const [
    '[1,1,1,1,1,1]',
    '[1,1,1,0,1,1,1]',
    '[1,1,1,-1,1,1,1]',
    '[1,1,1,"1",1,1,1]',
    '[1,1,1,1e999,1,1,1]',
    '{"a":1}',
    'seven',
    '',
  ]) {
    test('the saved widths $saved are not read', () {
      expect(AgendaSize.fromSaved(dayWidths: saved).dayWidths, isNull);
    });
  }

  test('the hour height is rounded and stays from 32 to 96', () {
    int heightOf(double height) =>
        AgendaSize.standard.withHourHeight(height).hourHeight;

    expect(heightOf(50.5), 51);
    expect(heightOf(20), 32);
    expect(heightOf(120), 96);
  });

  test('each dragged width is saved over the average', () {
    final size = AgendaSize.standard.withDayWidths(_dragged);

    expect(size.savedDayWidths, _savedDragged);
    expect(size.hourHeight, 44);
  });

  test('a new hour height keeps the widths, and new widths the height', () {
    final taller = AgendaSize.standard
        .withDayWidths(_dragged)
        .withHourHeight(60);
    final wider = AgendaSize.standard
        .withHourHeight(60)
        .withDayWidths(_dragged);

    expect(taller.savedDayWidths, _savedDragged);
    expect(wider.hourHeight, 60);
    expect(wider, taller);
  });

  test('without dragged widths the open day is 1.7 times the others', () {
    expect(AgendaSize.standard.weightsFor(thursday), [1, 1, 1, 1.7, 1, 1, 1]);
  });

  test('the dragged widths count whichever day is open', () {
    final size = AgendaSize.standard.withDayWidths(_dragged);

    expect(size.weightsFor(thursday), size.dayWidths);
  });

  test('two sizes with the same height and widths are equal', () {
    final saved = AgendaSize.fromSaved(
      hourHeight: '44',
      dayWidths: _savedDragged,
    );
    final dragged = AgendaSize.standard.withDayWidths(_dragged);

    expect(saved, dragged);
    expect(saved.hashCode, dragged.hashCode);
    expect(saved, isNot(AgendaSize.standard));
    expect(AgendaSize.standard.withHourHeight(50), isNot(AgendaSize.standard));
  });

  test('the widths cannot be changed from outside', () {
    final size = AgendaSize.standard.withDayWidths(_dragged);

    expect(() => size.dayWidths!.add(1), throwsUnsupportedError);
  });
}
