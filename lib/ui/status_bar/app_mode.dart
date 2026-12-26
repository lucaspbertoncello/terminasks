/// What the keys are doing, as the block of the status bar names it.
enum AppMode {
  /// The keys act on the board.
  normal('NORMAL'),

  /// A form is open, and the keys write in it.
  insert('INSERIR'),

  /// The help is open.
  help('AJUDA'),

  /// A card is being dragged.
  move('MOVER'),

  /// A command is being written.
  command('COMANDO');

  const AppMode(this.label);

  /// The name of the mode on the screen.
  final String label;
}
