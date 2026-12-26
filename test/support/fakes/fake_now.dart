import 'package:terminasks/ui/clock/now_provider.dart';

/// A clock of the screen that is only where the test takes it.
final class FakeNow extends NowNotifier {
  /// Creates the clock, which begins at [_first].
  FakeNow(this._first);

  final DateTime _first;

  @override
  DateTime build() => _first;

  /// Goes to [moment].
  void reach(DateTime moment) => state = moment;
}
