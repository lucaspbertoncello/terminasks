import 'package:terminasks/domain/settings/scheme_name.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';

/// The marks that may go with the title of a new task.
const String addMarks = '+categoria !alta ou !extreme @14-15:30 ou @expediente';

/// The commands, in the order that decides who wins when the name is cut short.
enum CommandName {
  /// Creates a task in the open day.
  add(
    code: 'nova',
    usage: 'nova <título>',
    note: 'cria no dia aberto · $addMarks · sem @ fica para qualquer momento',
  ),

  /// Opens today.
  today(code: 'hoje', usage: 'hoje', note: 'volta para hoje'),

  /// Opens the day that is typed.
  day(
    code: 'dia',
    usage: 'dia <dd/mm>',
    note: 'abre um dia · também amanhã e ontem',
  ),

  /// Chooses the palette of colors.
  scheme(
    code: 'tema',
    usage: 'tema <nome>',
    note: 'troca a paleta de cores · por enquanto só $schemeName',
  ),

  /// Turns the sounds on or off.
  sound(code: 'som', usage: 'som <on|off>', note: 'liga ou desliga os sons'),

  /// Opens the panel of the categories.
  categories(
    code: 'categorias',
    usage: 'categorias',
    note: 'cria, renomeia, colore e apaga categorias',
  ),

  /// Opens or closes the notes.
  notes(code: 'notas', usage: 'notas', note: 'abre ou fecha as notas'),

  /// Opens the list of the fixed tasks.
  routines(
    code: 'fixas',
    usage: 'fixas',
    note: 'lista as tarefas fixas, para editar ou parar',
  ),

  /// Changes what the app shows of the tasks.
  view(
    code: 'ver',
    usage: 'ver <quadro|agenda|heatmap>',
    note: 'troca a visualização',
  ),

  /// Changes the font.
  font(
    code: 'fonte',
    usage: 'fonte <nome>',
    note: 'troca a fonte · digite fonte e um espaço para ver a lista',
  ),

  /// Makes the app dark or light.
  tone(
    code: 'modo',
    usage: 'modo <claro|escuro>',
    note: 'troca entre o modo claro e o escuro',
  ),

  /// Opens the panel of the copies of the data.
  backup(
    code: 'copia',
    usage: 'copia',
    note: 'lista as cópias de segurança, para restaurar',
  ),

  /// Opens the help.
  help(code: 'ajuda', usage: 'ajuda', note: 'mostra os atalhos');

  const CommandName({
    required this.code,
    required this.usage,
    required this.note,
  });

  /// What is typed for this command.
  final String code;

  /// How the command is written, with what it takes.
  final String usage;

  /// What the command does.
  final String note;
}

/// The commands whose name starts with [word], whatever its capitals and
/// accents, in their order. All of them when the word is empty.
List<CommandName> commandsStartingWith(String word) {
  final start = plainText(word);
  return CommandName.values
      .where((command) => command.code.startsWith(start))
      .toList();
}

/// The command that [word] names, or null when it names none: the one with that
/// name, or else, with two letters or more, the first that starts with it.
CommandName? commandNamed(String word) {
  final typed = plainText(word);
  final whole = CommandName.values
      .where((command) => command.code == typed)
      .firstOrNull;
  if (whole != null || typed.length < 2) {
    return whole;
  }
  return commandsStartingWith(typed).firstOrNull;
}
