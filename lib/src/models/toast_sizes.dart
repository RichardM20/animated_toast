/// Where a toast rests on the screen.
class AnimatedToastPosition {
  /// Whether the toast rests at the top of the screen instead of the bottom.
  final bool top;

  /// The distance from the edge of the safe area.
  final double spacing;

  /// Creates a position at the top or at the bottom of the screen.
  const AnimatedToastPosition({required this.top, this.spacing = 30});
}

/// The dimensions of a toast.
class AnimatedToastSize {
  /// The height of the toast.
  final double height;

  /// The width of the toast before it expands.
  final double minWidth;

  /// The width of the toast once expanded.
  final double maxWidth;

  /// Creates the dimensions of a toast.
  ///
  /// All of them must be greater than 0, and [maxWidth] must be greater than
  /// [minWidth].
  const AnimatedToastSize({
    required this.height,
    required this.minWidth,
    required this.maxWidth,
  }) : assert(height > 0, 'Height must be greater than 0'),
       assert(minWidth > 0, 'MinWidth must be greater than 0'),
       assert(maxWidth > minWidth, 'MaxWidth must be greater than MinWidth');
}
