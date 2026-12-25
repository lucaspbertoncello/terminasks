/// What asks to close a popover.
enum PopoverClose {
  /// The key Esc. Only it gives the focus back to the owner of the list.
  escape,

  /// A press outside of the list and of its owner.
  outside,

  /// Another size of the window.
  resize,
}
