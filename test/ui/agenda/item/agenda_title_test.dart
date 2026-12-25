import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';

import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

void main() {
  for (final (name, item, height, lines) in [
    ('a block has the lines that it takes', sampleBlock(), 40.0, 2),
    ('a short block fills its one line', sampleBlock(), 19.0, null),
    ('a chip fills its one line', sampleChip(), 28.0, null),
  ]) {
    testWidgets('the title of $name', (tester) async {
      await pumpAgendaItem(tester, item, size: Size(300, height));

      final title = tester.widget<TitleText>(find.byType(TitleText));

      expect(title.maxLines, lines);
      expect(title.fillsLine, lines == null);
      expect(title.splitsWords, isFalse);
    });
  }
}
