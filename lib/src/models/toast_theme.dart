import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_type.dart';

/// The look of every toast of an app.
///
/// A property is taken from the first of these that sets it: the `style` of the
/// toast, the style of its type in [types], and [style].
class AnimatedToastTheme {
  /// Creates a theme.
  const AnimatedToastTheme({
    this.style = const AnimatedToastStyle(),
    this.types = const {},
  });

  /// The style of every toast.
  final AnimatedToastStyle style;

  /// The styles that apply only to toasts of a type.
  final Map<AnimatedToastType, AnimatedToastStyle> types;

  /// Returns the style of a toast of the given [type] and [style].
  AnimatedToastStyle resolve({
    AnimatedToastType? type,
    AnimatedToastStyle? style,
  }) {
    return this.style.merge(types[type]).merge(style);
  }
}
