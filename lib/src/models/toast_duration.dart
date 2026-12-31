/// How long a toast takes to enter and how long it stays.
class AnimatedToastDuration {
  /// How long the toast stays on screen before it closes by itself.
  ///
  /// When null, the toast stays until the user taps it or
  /// `AnimatedToastHandle.dismiss` is called.
  final Duration? displayDuration;

  /// How long the entry animation takes. The exit animation takes the same.
  final Duration begin;

  /// Represents the duration of the toast animation.
  ///
  /// This class defines the duration for which the toast animation will be displayed.
  /// - [begin]: The duration for which the toast animation will start.
  /// - [displayDuration]: The duration for which the toast animation will be displayed.
  const AnimatedToastDuration({required this.begin, this.displayDuration});
}
