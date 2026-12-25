/// The sounds of the app, one for each file of `assets/sounds/`.
///
/// Plain Dart, without Flutter: a tool of the checks reads it too.
enum AppSound {
  /// The cursor moves, or has nowhere to go.
  tick('tick'),

  /// Another day, view or note comes in.
  navigate('navigate'),

  /// A card is lifted.
  pickUp('pick_up'),

  /// A card is let go.
  drop('drop'),

  /// A card flies to another column.
  fly('fly'),

  /// A task is done.
  complete('complete'),

  /// A task that was done starts over.
  reopen('reopen'),

  /// Something new is created.
  create('create'),

  /// A change is saved.
  save('save'),

  /// Something is deleted.
  delete('delete'),

  /// A layer opens.
  open('open'),

  /// The person gives a layer up.
  close('close'),

  /// Something went wrong.
  error('error'),

  /// Midnight passes with the day in sight.
  dayTurn('day_turn'),

  /// A late task reaches the new day.
  lateArrival('late_arrival'),

  /// The sound is turned on.
  soundOn('sound_on'),

  /// A task becomes extreme. The silence that lets another sound go first is
  /// already in the file.
  ignite('ignite'),

  /// An extreme task is done. It waits in the file, as [ignite] does.
  blowOut('blow_out');

  const AppSound(this.fileName);

  /// The name of its file, without the folder and the `.wav`.
  final String fileName;
}
