/// The moment of its life in which a toast is.
enum AnimatedToastPhase {
  /// Waits in the queue for a free place on screen.
  waiting,

  /// Is on screen, and has not expanded yet.
  collapsed,

  /// Is on screen, expanded.
  expanded,

  /// Is leaving the screen.
  closing,

  /// Has left the screen.
  closed,
}
