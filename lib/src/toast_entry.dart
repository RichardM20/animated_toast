import 'package:animated_toast/src/animated_toast_handle.dart';
import 'package:flutter/widgets.dart';

/// Owns the overlay entry of one toast and makes sure it is removed once.
class ToastEntry implements AnimatedToastHandle {
  ToastEntry({required WidgetBuilder builder, this.onDismiss})
    : overlayEntry = OverlayEntry(builder: builder);

  final OverlayEntry overlayEntry;
  final VoidCallback? onDismiss;

  /// Set by the toast widget while it is mounted, to run the exit animation.
  VoidCallback? animateOut;

  bool _isVisible = true;

  @override
  bool get isVisible => _isVisible;

  @override
  void dismiss() {
    if (!_isVisible) return;
    final animateOut = this.animateOut;
    if (animateOut != null) {
      animateOut();
    } else {
      // The toast was not built yet, so there is nothing to animate.
      remove();
    }
  }

  /// Takes the toast off the screen and notifies [onDismiss].
  void remove() {
    if (!_isVisible) return;
    _isVisible = false;
    overlayEntry.remove();
    overlayEntry.dispose();
    onDismiss?.call();
  }

  /// Records that the overlay itself went away together with the toast.
  void detach() {
    animateOut = null;
    _isVisible = false;
  }
}
