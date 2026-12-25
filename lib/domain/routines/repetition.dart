import 'package:terminasks/domain/routines/weekdays.dart';

/// The choices of the field `repetir`.
enum RepetitionKind {
  /// It happens once.
  none(label: 'não repete'),

  /// On the seven days.
  everyDay(label: everyDayText),

  /// From Monday to Friday.
  workdays(label: workdaysText),

  /// On the days that are marked.
  chosen(label: 'escolher dias');

  const RepetitionKind({required this.label});

  /// The name of this choice on screen.
  final String label;
}

/// What the field `repetir` says.
final class Repetition {
  const Repetition._(this.kind, this.chosen);

  /// How a routine that falls on [days] is shown: every day, the workdays, or
  /// else the chosen days.
  factory Repetition.of(Weekdays days) {
    if (days == Weekdays.everyDay) {
      return Repetition._(RepetitionKind.everyDay, _noDay);
    }
    if (days == Weekdays.workdays) {
      return Repetition._(RepetitionKind.workdays, _noDay);
    }
    return Repetition._(RepetitionKind.chosen, days);
  }

  static final Weekdays _noDay = Weekdays(const []);

  /// It does not repeat.
  static final Repetition none = Repetition._(RepetitionKind.none, _noDay);

  /// The choice.
  final RepetitionKind kind;

  /// The marked days; empty when [kind] is another than the chosen days.
  final Weekdays chosen;

  /// The days it repeats on, or null when it does not repeat.
  Weekdays? get weekdays => switch (kind) {
    RepetitionKind.none => null,
    RepetitionKind.everyDay => Weekdays.everyDay,
    RepetitionKind.workdays => Weekdays.workdays,
    RepetitionKind.chosen => chosen.isEmpty ? null : chosen,
  };

  /// Whether the days are to be chosen and none is marked.
  bool get isMissingDays => kind == RepetitionKind.chosen && chosen.isEmpty;

  /// The field after [kind] is picked. The chosen days keep the marked ones,
  /// or mark [weekday], the one of the day in the form.
  Repetition choosing(RepetitionKind kind, {required int weekday}) {
    if (kind != RepetitionKind.chosen) {
      return Repetition._(kind, _noDay);
    }
    final marked = chosen.isEmpty ? Weekdays([weekday]) : chosen;
    return Repetition._(kind, marked);
  }

  /// The chosen days with [weekday] marked or unmarked.
  Repetition toggled(int weekday) {
    return Repetition._(RepetitionKind.chosen, chosen.toggled(weekday));
  }

  @override
  bool operator ==(Object other) =>
      other is Repetition && other.kind == kind && other.chosen == chosen;

  @override
  int get hashCode => Object.hash(kind, chosen);

  @override
  String toString() => 'Repetition(${kind.name}, ${chosen.inOrder})';
}
