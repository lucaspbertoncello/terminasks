import 'package:terminasks/domain/version/app_version.dart';
import 'package:terminasks/domain/version/published_version.dart';

/// The most letters of a title that the message says.
const int _titleLetters = 60;

/// What the status bar says when there is a new version.
String newVersionText(PublishedVersion published) {
  final said = 'saiu a versão ${published.version}';
  return switch (published.title) {
    null => said,
    final title => '$said: ${_cut(title)}',
  };
}

/// The first letters of [title], by runes: a cut never splits one in half.
String _cut(String title) {
  if (title.runes.length <= _titleLetters) {
    return title;
  }
  final start = String.fromCharCodes(title.runes.take(_titleLetters));
  return '${start.trimRight()}…';
}

/// What is written on the button that downloads [version], before its arrow.
String newVersionName(AppVersion version) => 'versão $version';

/// What the screen reader says of that button.
String newVersionLabel(AppVersion version) => 'baixar a versão $version';

/// What the status bar says when the download did not open.
const String newVersionNotOpened = 'não deu para abrir a página da versão';
