import 'package:terminasks/domain/command/command_name.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/scheme_name.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';
import 'package:terminasks/domain/shared/words/words_of.dart';

/// A line of the box of suggestions: what may be typed, what it does, and
/// whether it is the one that stands out.
typedef CommandHint = ({String name, String note, bool isChosen});

// What may come after the name of a command.
typedef _Option = ({String code, String note});

// The first word and what comes after the spaces that follow it.
final RegExp _wordAndRest = RegExp(r'^\s*(\S+)\s+(.*)$');

const String _default = ' · padrão';
const String _inUse = ' · em uso';

/// The suggestions for [text], none when there is nothing to suggest.
///
/// After the name of a command that has options and a space, they are the
/// options, with the [tone] and the [font] in use marked; before that, the
/// commands that the first word starts.
List<CommandHint> commandHints(
  String text, {
  required Tone tone,
  required AppFont font,
}) {
  return _optionHints(text, tone: tone, font: font) ?? _nameHints(text);
}

/// What Tab leaves in the line: the name of the first command that [text]
/// starts and a space, or [text] as it is when no command starts so or when
/// there is a space between two words.
String completedCommand(String text) {
  final words = wordsOf(text);
  if (words.length > 1) {
    return text;
  }
  final command = commandsStartingWith(words.firstOrNull ?? '').firstOrNull;
  return command == null ? text : '${command.code} ';
}

List<CommandHint> _nameHints(String text) {
  final word = wordsOf(text).firstOrNull ?? '';
  return [
    for (final (index, command) in commandsStartingWith(word).indexed)
      (
        name: command.usage,
        note: command.note,
        isChosen: word.isNotEmpty && index == 0,
      ),
  ];
}

// Null when the text is not yet at the options of a command.
List<CommandHint>? _optionHints(
  String text, {
  required Tone tone,
  required AppFont font,
}) {
  final parts = _wordAndRest.firstMatch(text)?.groups([1, 2]);
  if (parts case [final word?, final rest?]) {
    final command = commandNamed(word);
    final options = switch (command) {
      CommandName.font => _fontOptions(font),
      CommandName.scheme => const [_schemeOption],
      CommandName.tone => _toneOptions(tone),
      _ => null,
    };
    if (command != null && options != null) {
      return _matching(rest, command: command, options: options);
    }
  }
  return null;
}

List<CommandHint> _matching(
  String rest, {
  required CommandName command,
  required List<_Option> options,
}) {
  // No option has a space: one that was typed after a name leaves none, and the
  // plain text would drop it.
  if (rest.trimRight() != rest) {
    return const [];
  }
  final start = plainText(rest);
  final found = options.where((option) => option.code.startsWith(start));
  return [
    for (final (index, option) in found.indexed)
      (
        name: '${command.code} ${option.code}',
        note: option.note,
        isChosen: start.isNotEmpty && index == 0,
      ),
  ];
}

List<_Option> _fontOptions(AppFont inUse) {
  return [
    for (final font in AppFont.values)
      (
        code: font.code,
        note:
            '${font.label}${font == standardFont ? _default : ''}'
            '${font == inUse ? _inUse : ''}',
      ),
  ];
}

const _Option _schemeOption = (
  code: schemeName,
  note: 'paleta do Claude$_default$_inUse',
);

List<_Option> _toneOptions(Tone inUse) {
  return [
    for (final tone in Tone.values)
      (
        code: tone.label,
        note:
            '${tone == standardTone ? 'padrão' : 'papel'}'
            '${tone == inUse ? _inUse : ''}',
      ),
  ];
}
