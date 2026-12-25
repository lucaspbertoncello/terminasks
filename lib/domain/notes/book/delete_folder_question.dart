/// What is asked before a folder with [noteCount] notes is deleted.
String deleteFolderQuestion(int noteCount) {
  const question = 'excluir a pasta?';
  return switch (noteCount) {
    0 => question,
    1 => '$question a nota vai para a raiz.',
    _ => '$question as $noteCount notas vão para a raiz.',
  };
}
