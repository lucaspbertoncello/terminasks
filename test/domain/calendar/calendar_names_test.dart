import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';

void main() {
  final weekdays = [for (var day = 1; day <= 7; day++) day];
  final months = [for (var month = 1; month <= 12; month++) month];

  test('names the seven days from Monday', () {
    expect(weekdays.map(weekdayShort), [
      'seg',
      'ter',
      'qua',
      'qui',
      'sex',
      'sáb',
      'dom',
    ]);
    expect(weekdays.map(weekdayLong), [
      'segunda-feira',
      'terça-feira',
      'quarta-feira',
      'quinta-feira',
      'sexta-feira',
      'sábado',
      'domingo',
    ]);
  });

  test('names the twelve months from January', () {
    expect(
      months.map(monthShort).join(' '),
      'jan fev mar abr mai jun jul ago set out nov dez',
    );
    expect(
      months.map(monthLong).join(' '),
      'janeiro fevereiro março abril maio junho julho agosto setembro '
      'outubro novembro dezembro',
    );
  });

  test('refuses a day or a month that does not exist', () {
    expect(() => weekdayShort(0), throwsRangeError);
    expect(() => weekdayLong(8), throwsRangeError);
    expect(() => monthShort(0), throwsRangeError);
    expect(() => monthLong(13), throwsRangeError);
  });
}
