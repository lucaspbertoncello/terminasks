import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/text_field/show_text.dart';

TextEditingController _fieldWith(String text, TextSelection selection) {
  final controller = TextEditingController.fromValue(
    TextEditingValue(text: text, selection: selection),
  );
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  test('another text comes with the cursor at its end', () {
    final field = _fieldWith('14:00', const TextSelection.collapsed(offset: 2));

    field.showInPlace('9:00');

    expect(field.text, '9:00');
    expect(field.selection, const TextSelection.collapsed(offset: 4));
  });

  test('in the place of a text that was all selected, all of it is', () {
    final field = _fieldWith(
      '14:00',
      const TextSelection(baseOffset: 0, extentOffset: 5),
    );

    field.showInPlace('9:00');

    expect(
      field.selection,
      const TextSelection(baseOffset: 0, extentOffset: 4),
    );
  });

  test('the same text leaves the cursor where it is', () {
    const middle = TextSelection.collapsed(offset: 2);
    final field = _fieldWith('14:00', middle);

    field.show('14:00');

    expect(field.selection, middle);
  });
}
