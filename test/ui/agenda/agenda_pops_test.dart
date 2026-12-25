import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/agenda/agenda_pops.dart';

const Duration _time = Duration(milliseconds: 300);
const Duration _almost = Duration(milliseconds: 290);
const Duration _rest = Duration(milliseconds: 10);

void main() {
  testWidgets('each pop lasts its own time, and tells its end', (tester) async {
    var ended = 0;
    final pops = AgendaPops(onEnd: () => ended++)..start(['a'], time: _time);
    await tester.pump(_almost);
    pops.start(['b'], time: _time);
    expect((pops.has('a'), pops.has('b'), ended), (true, true, 0));

    await tester.pump(_rest);
    expect((pops.has('a'), pops.has('b'), ended), (false, true, 1));

    await tester.pump(_almost);
    expect((pops.has('b'), ended), (false, 2));
  });

  testWidgets('cleared, it has none, and tells nothing', (tester) async {
    var ended = 0;
    final pops = AgendaPops(onEnd: () => ended++)..start(['a'], time: _time);

    pops.clear();

    expect(pops.has('a'), isFalse);
    await tester.pump(_time);
    expect(ended, 0);
  });

  testWidgets('without time to take, nothing pops', (tester) async {
    final pops = AgendaPops(onEnd: () => fail('No pop had begun'))
      ..start(['a'], time: Duration.zero);

    expect(pops.has('a'), isFalse);
  });
}
