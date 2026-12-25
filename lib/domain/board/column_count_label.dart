/// How a screen reader says that a column has [count] tasks, as `1 tarefa`.
String columnCountLabel(int count) {
  return count == 1 ? '1 tarefa' : '$count tarefas';
}
