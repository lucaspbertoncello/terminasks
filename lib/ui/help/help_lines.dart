/// One line of the help: the keys, each one in its cap, and what they do.
typedef HelpLine = ({List<String> keys, String text});

/// The keys of the app, in the order in which the help shows them.
const List<HelpLine> helpLines = [
  (keys: ['↑', '↓', 'k', 'j'], text: 'tarefa acima ou abaixo'),
  (keys: ['←', '→', 'h', 'l'], text: 'coluna ao lado'),
  (keys: ['shift', '←', '→'], text: 'mover a tarefa de coluna'),
  (keys: ['H', 'L'], text: 'mover a tarefa, sem as setas'),
  (keys: ['x', 'espaço'], text: 'concluir ou reabrir'),
  (keys: ['enter', 'e'], text: 'editar a tarefa (ou dois cliques)'),
  (keys: ['n', 'a'], text: 'nova tarefa'),
  (keys: ['d', 'delete'], text: 'excluir a tarefa (a fixa, só naquele dia)'),
  (keys: ['[', ']'], text: 'dia anterior ou seguinte'),
  (keys: ['{', '}'], text: 'semana anterior ou seguinte'),
  (keys: ['1 a 7'], text: 'dia da semana'),
  (keys: ['t'], text: 'voltar para hoje'),
  (keys: ['g', 'G'], text: 'primeira ou última da coluna'),
  (keys: ['v', 'V'], text: 'visualização seguinte ou anterior'),
  (keys: ['/'], text: 'buscar nas tarefas do dia'),
  (keys: ['f'], text: 'filtrar por categoria'),
  (keys: ['F'], text: 'tirar todos os filtros'),
  (keys: ['+', '-'], text: 'agenda: altura das horas'),
  (keys: ['0'], text: 'agenda: restaurar o tamanho'),
  (keys: ['c'], text: 'modo claro ou escuro'),
  (keys: ['ctrl', 'enter'], text: 'salvar o formulário'),
  (keys: ['b'], text: 'abrir as notas'),
  (keys: ['m'], text: 'ligar ou desligar o som'),
  (keys: ['esc'], text: 'fechar ou cancelar'),
  (keys: ['?'], text: 'esta ajuda'),
];
