/// How a toast reacts to the user.
class AnimatedToastBehavior {
  /// Creates a behavior.
  const AnimatedToastBehavior({
    this.tapToDismiss = true,
    this.swipeToDismiss = true,
    this.pauseOnInteraction = false,
  });

  /// Whether a tap on the toast closes it.
  final bool tapToDismiss;

  /// Whether the user can swipe the toast away, to either side or towards the
  /// edge where it rests.
  final bool swipeToDismiss;

  /// Whether the toast stays while the user holds it or points at it.
  ///
  /// The whole display duration starts again when the user lets go.
  final bool pauseOnInteraction;
}
