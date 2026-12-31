/// How long a toast takes to enter and how long it stays.
class AnimatedToastDuration {
  /// How long the toast stays on screen before it closes by itself.
  ///
  /// When null, the toast stays until the user taps it or
  /// `AnimatedToastHandle.dismiss` is called.
  final Duration? displayDuration;

  /// How long the entry animation takes. The exit animation takes the same.
  final Duration begin;

  /// Creates the timing of a toast.
  const AnimatedToastDuration({required this.begin, this.displayDuration});
}
