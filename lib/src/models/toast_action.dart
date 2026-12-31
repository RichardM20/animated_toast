import 'package:flutter/foundation.dart';

/// A button inside a toast, such as "Undo" or "Retry".
class AnimatedToastAction {
  /// Creates a button that shows [label] and calls [onPressed].
  const AnimatedToastAction({
    required this.label,
    required this.onPressed,
    this.dismissOnPressed = true,
  });

  /// The text of the button.
  final String label;

  /// Called when the user presses the button.
  final VoidCallback onPressed;

  /// Whether pressing the button also closes the toast.
  final bool dismissOnPressed;
}
