import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/app_version.dart';
import 'package:terminasks/domain/version/new_version_text.dart';

import '../../support/version/sample_published.dart';

String _messageOf(String? name) =>
    newVersionText(publishedSample(tag: 'v1.1.0', name: name));

void main() {
  test('tells the number and what it brings', () {
    expect(
      _messageOf('o mapa de calor do ano'),
      'saiu a versão 1.1.0: o mapa de calor do ano',
    );
  });

  test('without a title it tells only the number', () {
    expect(_messageOf(null), 'saiu a versão 1.1.0');
  });

  test('a title of 60 letters is not cut', () {
    final title = 'a' * 60;

    expect(_messageOf(title), 'saiu a versão 1.1.0: $title');
  });

  test('a longer one is cut at 60 letters, with an ellipsis', () {
    expect(_messageOf('a' * 61), 'saiu a versão 1.1.0: ${'a' * 60}…');
  });

  test('the cut leaves no space before the ellipsis', () {
    final title = '${'a' * 59} mapa';

    expect(_messageOf(title), 'saiu a versão 1.1.0: ${'a' * 59}…');
  });

  test('an emoji is one letter, and is never cut in half', () {
    final title = '${'a' * 59}🔥🔥';

    expect(_messageOf(title), 'saiu a versão 1.1.0: ${'a' * 59}🔥…');
  });

  test('names the button and tells the screen reader what it does', () {
    const version = AppVersion(1, 1, 0);

    expect(newVersionName(version), 'versão 1.1.0');
    expect(newVersionLabel(version), 'baixar a versão 1.1.0');
  });
}
